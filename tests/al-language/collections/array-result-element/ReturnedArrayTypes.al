// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-simple-statements
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own objects 85842 and up
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642 (an element of the array a procedure returns, P.GetInts()[2]). ReturnedArrayElement.al
//   measures Integer and Guid elements; this file measures the same access once per element type: Integer, BigInteger, Decimal, Boolean, Char,
//   Text[10], Text, Code[10], Date, Time, DateTime, Duration, Guid, DateFormula, Option, Enum, Variant, RecordId, Record, temporary Record, Codeunit,
//   Interface, JsonObject, JsonToken, JsonArray and JsonValue. An array of List or Dictionary does not compile (AL0408).
//   Three tests per type:
//   - _Read: the element of a one-, two- (`[i, j]` and `[i][j]`) and three-dimensional result, a literal and a variable index, a result exited from a
//     global (Live) and copied into a named result (Copied), and for a record, codeunit or Json type a member of the element (Live()[2].Name);
//   - _IndexCall: an index that calls a procedure which assigns element 2 of the global array (Chg) or changes the object element 2 holds (Mut),
//     for the live and the copied form, and the element read again afterwards;
//   - _Range: an index below 1, past the length and past the length of the second dimension.
// Result: see the assertions (measured on BC 28.5 locally; the pull request CI run confirms the other versions).
// BC versions: 27.5, 28.5, 29.0

table 85842 "COL RAT Rec"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Code) { }
    }
}

interface "COL RAT IBox"
{
    procedure Put(V: Text);
    procedure Get(): Text;
}

codeunit 85842 "COL RAT Box" implements "COL RAT IBox"
{
    var
        N: Text;

    procedure Put(V: Text)
    begin
        N := V;
    end;

    procedure Get(): Text
    begin
        exit(N);
    end;
}

enum 85842 "COL RAT Enum"
{
    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
    value(3; D) { }
}

codeunit 85843 "COL RAT BigInt Provider"
{
    var
        G: array[3] of BigInteger;
        G2: array[2, 2] of BigInteger;
        G3: array[2, 2, 2] of BigInteger;

    procedure Seed()
    begin
        G[1] := 10000000001L;
        G[2] := 20000000002L;
        G[3] := 30000000003L;
        G2[1, 1] := 10000000001L;
        G2[1, 2] := 20000000002L;
        G2[2, 1] := 30000000003L;
        G2[2, 2] := 10000000001L;
        G3[2, 2, 2] := 20000000002L;
        G3[1, 1, 1] := 10000000001L;
    end;

    procedure Live(): array[3] of BigInteger
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of BigInteger
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of BigInteger
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of BigInteger
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 99000000009L;
        exit(2);
    end;
}

codeunit 85844 "COL RAT BigInt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure BigInt_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT BigInt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('BigInt_Read', R);
        Observer.Expect('BigInt_Read', 'lit=20000000002 var=30000000003 copy=20000000002 d2=20000000002/30000000003 d3=20000000002 fmt=10000000001');
        Observer.Verify();
    end;

    [Test]
    procedure BigInt_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT BigInt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('BigInt_IndexCall', R);
        Observer.Expect('BigInt_IndexCall', ' Live.chg=99000000009 after=99000000009 Copied.chg=20000000002 after=99000000009');
        Observer.Verify();
    end;

    [Test]
    procedure BigInt_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT BigInt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('BigInt_Range', R);
        Observer.Expect('BigInt_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: BigInteger): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85845 "COL RAT Bool Provider"
{
    var
        G: array[3] of Boolean;
        G2: array[2, 2] of Boolean;
        G3: array[2, 2, 2] of Boolean;

    procedure Seed()
    begin
        G[1] := true;
        G[2] := true;
        G[3] := false;
        G2[1, 1] := true;
        G2[1, 2] := true;
        G2[2, 1] := false;
        G2[2, 2] := true;
        G3[2, 2, 2] := true;
        G3[1, 1, 1] := true;
    end;

    procedure Live(): array[3] of Boolean
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Boolean
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Boolean
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Boolean
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := false;
        exit(2);
    end;
}

codeunit 85846 "COL RAT Bool Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Bool_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Bool Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Bool_Read', R);
        Observer.Expect('Bool_Read', 'lit=true var=false copy=true d2=true/false d3=true fmt=true');
        Observer.Verify();
    end;

    [Test]
    procedure Bool_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Bool Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Bool_IndexCall', R);
        Observer.Expect('Bool_IndexCall', ' Live.chg=false after=false Copied.chg=true after=false');
        Observer.Verify();
    end;

    [Test]
    procedure Bool_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Bool Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Bool_Range', R);
        Observer.Expect('Bool_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Boolean): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85847 "COL RAT Char Provider"
{
    var
        G: array[3] of Char;
        G2: array[2, 2] of Char;
        G3: array[2, 2, 2] of Char;

    procedure Seed()
    begin
        G[1] := 'a';
        G[2] := 'b';
        G[3] := 'c';
        G2[1, 1] := 'a';
        G2[1, 2] := 'b';
        G2[2, 1] := 'c';
        G2[2, 2] := 'a';
        G3[2, 2, 2] := 'b';
        G3[1, 1, 1] := 'a';
    end;

    procedure Live(): array[3] of Char
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Char
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Char
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Char
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 'z';
        exit(2);
    end;
}

codeunit 85848 "COL RAT Char Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Char_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Char Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Char_Read', R);
        Observer.Expect('Char_Read', 'lit=b var=c copy=b d2=b/c d3=b fmt=a');
        Observer.Verify();
    end;

    [Test]
    procedure Char_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Char Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Char_IndexCall', R);
        Observer.Expect('Char_IndexCall', ' Live.chg=z after=z Copied.chg=b after=z');
        Observer.Verify();
    end;

    [Test]
    procedure Char_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Char Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Char_Range', R);
        Observer.Expect('Char_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Char): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85849 "COL RAT Code Provider"
{
    var
        G: array[3] of Code[10];
        G2: array[2, 2] of Code[10];
        G3: array[2, 2, 2] of Code[10];

    procedure Seed()
    begin
        G[1] := 'a';
        G[2] := 'bb';
        G[3] := 'ccc';
        G2[1, 1] := 'a';
        G2[1, 2] := 'bb';
        G2[2, 1] := 'ccc';
        G2[2, 2] := 'a';
        G3[2, 2, 2] := 'bb';
        G3[1, 1, 1] := 'a';
    end;

    procedure Live(): array[3] of Code[10]
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Code[10]
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Code[10]
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Code[10]
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 'zz';
        exit(2);
    end;
}

codeunit 85850 "COL RAT Code Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Code_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Code Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Code_Read', R);
        Observer.Expect('Code_Read', 'lit=BB var=CCC copy=BB d2=BB/CCC d3=BB fmt=A');
        Observer.Verify();
    end;

    [Test]
    procedure Code_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Code Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Code_IndexCall', R);
        Observer.Expect('Code_IndexCall', ' Live.chg=ZZ after=ZZ Copied.chg=BB after=ZZ');
        Observer.Verify();
    end;

    [Test]
    procedure Code_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Code Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Code_Range', R);
        Observer.Expect('Code_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Code[10]): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85851 "COL RAT Cu Provider"
{
    var
        G: array[3] of Codeunit "COL RAT Box";
        G2: array[2, 2] of Codeunit "COL RAT Box";
        G3: array[2, 2, 2] of Codeunit "COL RAT Box";

    procedure Seed()
    begin
        G[1] := MkBox('c1');
        G[2] := MkBox('c2');
        G[3] := MkBox('c3');
        G2[1, 1] := MkBox('c1');
        G2[1, 2] := MkBox('c2');
        G2[2, 1] := MkBox('c3');
        G2[2, 2] := MkBox('c1');
        G3[2, 2, 2] := MkBox('c2');
        G3[1, 1, 1] := MkBox('c1');
    end;

    procedure Live(): array[3] of Codeunit "COL RAT Box"
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Codeunit "COL RAT Box"
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Codeunit "COL RAT Box"
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Codeunit "COL RAT Box"
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkBox('c9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Put('mut');
        exit(2);
    end;

    local procedure MkBox(N: Text): Codeunit "COL RAT Box"
    var
        NewBox: Codeunit "COL RAT Box";
    begin
        NewBox.Put(N);
        exit(NewBox);
    end;
}

codeunit 85852 "COL RAT Cu Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Cu_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Cu Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Get());
        Observer.Observe('Cu_Read', R);
        Observer.Expect('Cu_Read', 'lit=c2 var=c3 copy=c2 d2=c2/c3 d3=c2 chain=c2');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Cu Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Cu_IndexCall', R);
        Observer.Expect('Cu_IndexCall', ' Live.chg=c9 after=c9 Live.mut=mut after=mut Copied.chg=c2 after=c9 Copied.mut=mut after=mut');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Cu Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Cu_Range', R);
        Observer.Expect('Cu_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Codeunit "COL RAT Box"): Text
    var
        T: Text;
    begin
        exit(V.Get());
    end;
}

codeunit 85853 "COL RAT DForm Provider"
{
    var
        G: array[3] of DateFormula;
        G2: array[2, 2] of DateFormula;
        G3: array[2, 2, 2] of DateFormula;

    procedure Seed()
    begin
        G[1] := MkDf('<1D>');
        G[2] := MkDf('<2D>');
        G[3] := MkDf('<3D>');
        G2[1, 1] := MkDf('<1D>');
        G2[1, 2] := MkDf('<2D>');
        G2[2, 1] := MkDf('<3D>');
        G2[2, 2] := MkDf('<1D>');
        G3[2, 2, 2] := MkDf('<2D>');
        G3[1, 1, 1] := MkDf('<1D>');
    end;

    procedure Live(): array[3] of DateFormula
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of DateFormula
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of DateFormula
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of DateFormula
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkDf('<9D>');
        exit(2);
    end;

    local procedure MkDf(C: Text) R: DateFormula
    begin
        Evaluate(R, C);
    end;
}

codeunit 85854 "COL RAT DForm Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DForm_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DForm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('DForm_Read', R);
        Observer.Expect('DForm_Read', 'lit=2D var=3D copy=2D d2=2D/3D d3=2D fmt=1D');
        Observer.Verify();
    end;

    [Test]
    procedure DForm_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DForm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('DForm_IndexCall', R);
        Observer.Expect('DForm_IndexCall', ' Live.chg=9D after=9D Copied.chg=2D after=9D');
        Observer.Verify();
    end;

    [Test]
    procedure DForm_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DForm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('DForm_Range', R);
        Observer.Expect('DForm_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: DateFormula): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85855 "COL RAT DT Provider"
{
    var
        G: array[3] of DateTime;
        G2: array[2, 2] of DateTime;
        G3: array[2, 2, 2] of DateTime;

    procedure Seed()
    begin
        G[1] := CreateDateTime(DMY2Date(1, 1, 2001), 010000T);
        G[2] := CreateDateTime(DMY2Date(2, 2, 2002), 020000T);
        G[3] := CreateDateTime(DMY2Date(3, 3, 2003), 030000T);
        G2[1, 1] := CreateDateTime(DMY2Date(1, 1, 2001), 010000T);
        G2[1, 2] := CreateDateTime(DMY2Date(2, 2, 2002), 020000T);
        G2[2, 1] := CreateDateTime(DMY2Date(3, 3, 2003), 030000T);
        G2[2, 2] := CreateDateTime(DMY2Date(1, 1, 2001), 010000T);
        G3[2, 2, 2] := CreateDateTime(DMY2Date(2, 2, 2002), 020000T);
        G3[1, 1, 1] := CreateDateTime(DMY2Date(1, 1, 2001), 010000T);
    end;

    procedure Live(): array[3] of DateTime
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of DateTime
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of DateTime
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of DateTime
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := CreateDateTime(DMY2Date(9, 9, 2009), 090000T);
        exit(2);
    end;
}

codeunit 85856 "COL RAT DT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DT_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('DT_Read', R);
        Observer.Expect('DT_Read', 'lit=2002-02-02T02:00:00Z var=2003-03-03T03:00:00Z copy=2002-02-02T02:00:00Z d2=2002-02-02T02:00:00Z/2003-03-03T03:00:00Z d3=2002-02-02T02:00:00Z fmt=2001-01-01T01:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure DT_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('DT_IndexCall', R);
        Observer.Expect('DT_IndexCall', ' Live.chg=2009-09-09T09:00:00Z after=2009-09-09T09:00:00Z Copied.chg=2002-02-02T02:00:00Z after=2009-09-09T09:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure DT_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT DT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('DT_Range', R);
        Observer.Expect('DT_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: DateTime): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85857 "COL RAT Date Provider"
{
    var
        G: array[3] of Date;
        G2: array[2, 2] of Date;
        G3: array[2, 2, 2] of Date;

    procedure Seed()
    begin
        G[1] := DMY2Date(1, 1, 2001);
        G[2] := DMY2Date(2, 2, 2002);
        G[3] := DMY2Date(3, 3, 2003);
        G2[1, 1] := DMY2Date(1, 1, 2001);
        G2[1, 2] := DMY2Date(2, 2, 2002);
        G2[2, 1] := DMY2Date(3, 3, 2003);
        G2[2, 2] := DMY2Date(1, 1, 2001);
        G3[2, 2, 2] := DMY2Date(2, 2, 2002);
        G3[1, 1, 1] := DMY2Date(1, 1, 2001);
    end;

    procedure Live(): array[3] of Date
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Date
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Date
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Date
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := DMY2Date(9, 9, 2009);
        exit(2);
    end;
}

codeunit 85858 "COL RAT Date Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Date_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Date Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Date_Read', R);
        Observer.Expect('Date_Read', 'lit=2002-02-02 var=2003-03-03 copy=2002-02-02 d2=2002-02-02/2003-03-03 d3=2002-02-02 fmt=2001-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure Date_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Date Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Date_IndexCall', R);
        Observer.Expect('Date_IndexCall', ' Live.chg=2009-09-09 after=2009-09-09 Copied.chg=2002-02-02 after=2009-09-09');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Date Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Date_Range', R);
        Observer.Expect('Date_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Date): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85859 "COL RAT Dec Provider"
{
    var
        G: array[3] of Decimal;
        G2: array[2, 2] of Decimal;
        G3: array[2, 2, 2] of Decimal;

    procedure Seed()
    begin
        G[1] := 1.5;
        G[2] := 2.25;
        G[3] := 3.75;
        G2[1, 1] := 1.5;
        G2[1, 2] := 2.25;
        G2[2, 1] := 3.75;
        G2[2, 2] := 1.5;
        G3[2, 2, 2] := 2.25;
        G3[1, 1, 1] := 1.5;
    end;

    procedure Live(): array[3] of Decimal
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Decimal
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Decimal
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Decimal
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 9.125;
        exit(2);
    end;
}

codeunit 85860 "COL RAT Dec Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dec_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Dec_Read', R);
        Observer.Expect('Dec_Read', 'lit=2.25 var=3.75 copy=2.25 d2=2.25/3.75 d3=2.25 fmt=1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Dec_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Dec_IndexCall', R);
        Observer.Expect('Dec_IndexCall', ' Live.chg=9.125 after=9.125 Copied.chg=2.25 after=9.125');
        Observer.Verify();
    end;

    [Test]
    procedure Dec_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Dec_Range', R);
        Observer.Expect('Dec_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Decimal): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85861 "COL RAT Dur Provider"
{
    var
        G: array[3] of Duration;
        G2: array[2, 2] of Duration;
        G3: array[2, 2, 2] of Duration;

    procedure Seed()
    begin
        G[1] := 1000;
        G[2] := 2000;
        G[3] := 3000;
        G2[1, 1] := 1000;
        G2[1, 2] := 2000;
        G2[2, 1] := 3000;
        G2[2, 2] := 1000;
        G3[2, 2, 2] := 2000;
        G3[1, 1, 1] := 1000;
    end;

    procedure Live(): array[3] of Duration
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Duration
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Duration
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Duration
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 9000;
        exit(2);
    end;
}

codeunit 85862 "COL RAT Dur Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dur_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dur Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Dur_Read', R);
        Observer.Expect('Dur_Read', 'lit=P0DT0H0M2.0S var=P0DT0H0M3.0S copy=P0DT0H0M2.0S d2=P0DT0H0M2.0S/P0DT0H0M3.0S d3=P0DT0H0M2.0S fmt=P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure Dur_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dur Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Dur_IndexCall', R);
        Observer.Expect('Dur_IndexCall', ' Live.chg=P0DT0H0M9.0S after=P0DT0H0M9.0S Copied.chg=P0DT0H0M2.0S after=P0DT0H0M9.0S');
        Observer.Verify();
    end;

    [Test]
    procedure Dur_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Dur Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Dur_Range', R);
        Observer.Expect('Dur_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Duration): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85863 "COL RAT Enm Provider"
{
    var
        G: array[3] of Enum "COL RAT Enum";
        G2: array[2, 2] of Enum "COL RAT Enum";
        G3: array[2, 2, 2] of Enum "COL RAT Enum";

    procedure Seed()
    begin
        G[1] := "COL RAT Enum"::A;
        G[2] := "COL RAT Enum"::B;
        G[3] := "COL RAT Enum"::C;
        G2[1, 1] := "COL RAT Enum"::A;
        G2[1, 2] := "COL RAT Enum"::B;
        G2[2, 1] := "COL RAT Enum"::C;
        G2[2, 2] := "COL RAT Enum"::A;
        G3[2, 2, 2] := "COL RAT Enum"::B;
        G3[1, 1, 1] := "COL RAT Enum"::A;
    end;

    procedure Live(): array[3] of Enum "COL RAT Enum"
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Enum "COL RAT Enum"
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Enum "COL RAT Enum"
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Enum "COL RAT Enum"
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := "COL RAT Enum"::D;
        exit(2);
    end;
}

codeunit 85864 "COL RAT Enm Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Enm_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Enm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Enm_Read', R);
        Observer.Expect('Enm_Read', 'lit=1 var=2 copy=1 d2=1/2 d3=1 fmt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Enm_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Enm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Enm_IndexCall', R);
        Observer.Expect('Enm_IndexCall', ' Live.chg=3 after=3 Copied.chg=1 after=3');
        Observer.Verify();
    end;

    [Test]
    procedure Enm_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Enm Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Enm_Range', R);
        Observer.Expect('Enm_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Enum "COL RAT Enum"): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85865 "COL RAT Guid Provider"
{
    var
        G: array[3] of Guid;
        G2: array[2, 2] of Guid;
        G3: array[2, 2, 2] of Guid;

    procedure Seed()
    begin
        G[1] := MkGuid('1');
        G[2] := MkGuid('2');
        G[3] := MkGuid('3');
        G2[1, 1] := MkGuid('1');
        G2[1, 2] := MkGuid('2');
        G2[2, 1] := MkGuid('3');
        G2[2, 2] := MkGuid('1');
        G3[2, 2, 2] := MkGuid('2');
        G3[1, 1, 1] := MkGuid('1');
    end;

    procedure Live(): array[3] of Guid
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Guid
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Guid
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Guid
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkGuid('9');
        exit(2);
    end;

    local procedure MkGuid(C: Text) R: Guid
    begin
        Evaluate(R, '{' + PadStr('', 8, C) + '-' + PadStr('', 4, C) + '-' + PadStr('', 4, C) + '-' + PadStr('', 4, C) + '-' + PadStr('', 12, C) + '}');
    end;
}

codeunit 85866 "COL RAT Guid Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Guid_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Guid Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Guid_Read', R);
        Observer.Expect('Guid_Read', 'lit={22222222-2222-2222-2222-222222222222} var={33333333-3333-3333-3333-333333333333} copy={22222222-2222-2222-2222-222222222222} d2={22222222-2222-2222-2222-222222222222}/{33333333-3333-3333-3333-333333333333} d3={22222222-2222-2222-2222-222222222222} fmt={11111111-1111-1111-1111-111111111111}');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Guid Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Guid_IndexCall', R);
        Observer.Expect('Guid_IndexCall', ' Live.chg={99999999-9999-9999-9999-999999999999} after={99999999-9999-9999-9999-999999999999} Copied.chg={22222222-2222-2222-2222-222222222222} after={99999999-9999-9999-9999-999999999999}');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Guid Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Guid_Range', R);
        Observer.Expect('Guid_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Guid): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85867 "COL RAT Ifc Provider"
{
    var
        G: array[3] of Interface "COL RAT IBox";
        G2: array[2, 2] of Interface "COL RAT IBox";
        G3: array[2, 2, 2] of Interface "COL RAT IBox";

    procedure Seed()
    begin
        G[1] := MkIfc('i1');
        G[2] := MkIfc('i2');
        G[3] := MkIfc('i3');
        G2[1, 1] := MkIfc('i1');
        G2[1, 2] := MkIfc('i2');
        G2[2, 1] := MkIfc('i3');
        G2[2, 2] := MkIfc('i1');
        G3[2, 2, 2] := MkIfc('i2');
        G3[1, 1, 1] := MkIfc('i1');
    end;

    procedure Live(): array[3] of Interface "COL RAT IBox"
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Interface "COL RAT IBox"
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Interface "COL RAT IBox"
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Interface "COL RAT IBox"
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkIfc('i9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Put('mut');
        exit(2);
    end;

    local procedure MkIfc(N: Text): Interface "COL RAT IBox"
    var
        NewBox: Codeunit "COL RAT Box";
    begin
        NewBox.Put(N);
        exit(NewBox);
    end;
}

codeunit 85868 "COL RAT Ifc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Ifc_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Ifc Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Get());
        Observer.Observe('Ifc_Read', R);
        Observer.Expect('Ifc_Read', 'lit=i2 var=i3 copy=i2 d2=i2/i3 d3=i2 chain=i2');
        Observer.Verify();
    end;

    [Test]
    procedure Ifc_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Ifc Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Ifc_IndexCall', R);
        Observer.Expect('Ifc_IndexCall', ' Live.chg=i9 after=i9 Live.mut=mut after=mut Copied.chg=i2 after=i9 Copied.mut=mut after=mut');
        Observer.Verify();
    end;

    [Test]
    procedure Ifc_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Ifc Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Ifc_Range', R);
        Observer.Expect('Ifc_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Interface "COL RAT IBox"): Text
    var
        T: Text;
    begin
        exit(V.Get());
    end;
}

codeunit 85869 "COL RAT Int Provider"
{
    var
        G: array[3] of Integer;
        G2: array[2, 2] of Integer;
        G3: array[2, 2, 2] of Integer;

    procedure Seed()
    begin
        G[1] := 10;
        G[2] := 20;
        G[3] := 30;
        G2[1, 1] := 10;
        G2[1, 2] := 20;
        G2[2, 1] := 30;
        G2[2, 2] := 10;
        G3[2, 2, 2] := 20;
        G3[1, 1, 1] := 10;
    end;

    procedure Live(): array[3] of Integer
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Integer
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Integer
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Integer
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 99;
        exit(2);
    end;
}

codeunit 85870 "COL RAT Int Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Int_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Int Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Int_Read', R);
        Observer.Expect('Int_Read', 'lit=20 var=30 copy=20 d2=20/30 d3=20 fmt=10');
        Observer.Verify();
    end;

    [Test]
    procedure Int_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Int Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Int_IndexCall', R);
        Observer.Expect('Int_IndexCall', ' Live.chg=99 after=99 Copied.chg=20 after=99');
        Observer.Verify();
    end;

    [Test]
    procedure Int_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Int Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Int_Range', R);
        Observer.Expect('Int_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Integer): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85871 "COL RAT JArr Provider"
{
    var
        G: array[3] of JsonArray;
        G2: array[2, 2] of JsonArray;
        G3: array[2, 2, 2] of JsonArray;

    procedure Seed()
    begin
        G[1] := MkArr(1);
        G[2] := MkArr(2);
        G[3] := MkArr(3);
        G2[1, 1] := MkArr(1);
        G2[1, 2] := MkArr(2);
        G2[2, 1] := MkArr(3);
        G2[2, 2] := MkArr(1);
        G3[2, 2, 2] := MkArr(2);
        G3[1, 1, 1] := MkArr(1);
    end;

    procedure Live(): array[3] of JsonArray
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of JsonArray
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of JsonArray
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of JsonArray
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkArr(9);
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Add(77);
        exit(2);
    end;

    local procedure MkArr(I: Integer) A: JsonArray
    begin
        A.Add(I);
    end;
}

codeunit 85872 "COL RAT JArr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure JArr_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JArr Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Count());
        Observer.Observe('JArr_Read', R);
        Observer.Expect('JArr_Read', 'lit=[2] var=[3] copy=[2] d2=[2]/[3] d3=[2] chain=1');
        Observer.Verify();
    end;

    [Test]
    procedure JArr_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JArr Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('JArr_IndexCall', R);
        Observer.Expect('JArr_IndexCall', ' Live.chg=[9] after=[9] Live.mut=[2,77] after=[2,77] Copied.chg=[2] after=[9] Copied.mut=[2,77] after=[2,77]');
        Observer.Verify();
    end;

    [Test]
    procedure JArr_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JArr Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('JArr_Range', R);
        Observer.Expect('JArr_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: JsonArray): Text
    var
        T: Text;
    begin
        V.WriteTo(T); exit(T);
    end;
}

codeunit 85873 "COL RAT JObj Provider"
{
    var
        G: array[3] of JsonObject;
        G2: array[2, 2] of JsonObject;
        G3: array[2, 2, 2] of JsonObject;

    procedure Seed()
    begin
        G[1] := MkJson('j1');
        G[2] := MkJson('j2');
        G[3] := MkJson('j3');
        G2[1, 1] := MkJson('j1');
        G2[1, 2] := MkJson('j2');
        G2[2, 1] := MkJson('j3');
        G2[2, 2] := MkJson('j1');
        G3[2, 2, 2] := MkJson('j2');
        G3[1, 1, 1] := MkJson('j1');
    end;

    procedure Live(): array[3] of JsonObject
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of JsonObject
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of JsonObject
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of JsonObject
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkJson('j9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Add('m', 1);
        exit(2);
    end;

    local procedure MkJson(N: Text) J: JsonObject
    begin
        J.Add('n', N);
    end;
}

codeunit 85874 "COL RAT JObj Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure JObj_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JObj Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Contains('m'));
        Observer.Observe('JObj_Read', R);
        Observer.Expect('JObj_Read', 'lit={"n":"j2"} var={"n":"j3"} copy={"n":"j2"} d2={"n":"j2"}/{"n":"j3"} d3={"n":"j2"} chain=No');
        Observer.Verify();
    end;

    [Test]
    procedure JObj_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JObj Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('JObj_IndexCall', R);
        Observer.Expect('JObj_IndexCall', ' Live.chg={"n":"j9"} after={"n":"j9"} Live.mut={"n":"j2","m":1} after={"n":"j2","m":1} Copied.chg={"n":"j2"} after={"n":"j9"} Copied.mut={"n":"j2","m":1} after={"n":"j2","m":1}');
        Observer.Verify();
    end;

    [Test]
    procedure JObj_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JObj Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('JObj_Range', R);
        Observer.Expect('JObj_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: JsonObject): Text
    var
        T: Text;
    begin
        V.WriteTo(T); exit(T);
    end;
}

codeunit 85875 "COL RAT JTok Provider"
{
    var
        G: array[3] of JsonToken;
        G2: array[2, 2] of JsonToken;
        G3: array[2, 2, 2] of JsonToken;

    procedure Seed()
    begin
        G[1] := MkTok('k1');
        G[2] := MkTok('k2');
        G[3] := MkTok('k3');
        G2[1, 1] := MkTok('k1');
        G2[1, 2] := MkTok('k2');
        G2[2, 1] := MkTok('k3');
        G2[2, 2] := MkTok('k1');
        G3[2, 2, 2] := MkTok('k2');
        G3[1, 1, 1] := MkTok('k1');
    end;

    procedure Live(): array[3] of JsonToken
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of JsonToken
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of JsonToken
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of JsonToken
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkTok('k9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].AsObject().Add('m', 1);
        exit(2);
    end;

    local procedure MkTok(N: Text): JsonToken
    var
        J: JsonObject;
    begin
        J.Add('n', N);
        exit(J.AsToken());
    end;
}

codeunit 85876 "COL RAT JTok Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure JTok_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JTok Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].IsObject());
        Observer.Observe('JTok_Read', R);
        Observer.Expect('JTok_Read', 'lit={"n":"k2"} var={"n":"k3"} copy={"n":"k2"} d2={"n":"k2"}/{"n":"k3"} d3={"n":"k2"} chain=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure JTok_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JTok Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('JTok_IndexCall', R);
        Observer.Expect('JTok_IndexCall', ' Live.chg={"n":"k9"} after={"n":"k9"} Live.mut={"n":"k2","m":1} after={"n":"k2","m":1} Copied.chg={"n":"k2"} after={"n":"k9"} Copied.mut={"n":"k2","m":1} after={"n":"k2","m":1}');
        Observer.Verify();
    end;

    [Test]
    procedure JTok_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JTok Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('JTok_Range', R);
        Observer.Expect('JTok_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: JsonToken): Text
    var
        T: Text;
    begin
        V.WriteTo(T); exit(T);
    end;
}

codeunit 85877 "COL RAT JVal Provider"
{
    var
        G: array[3] of JsonValue;
        G2: array[2, 2] of JsonValue;
        G3: array[2, 2, 2] of JsonValue;

    procedure Seed()
    begin
        G[1] := MkVal('v1');
        G[2] := MkVal('v2');
        G[3] := MkVal('v3');
        G2[1, 1] := MkVal('v1');
        G2[1, 2] := MkVal('v2');
        G2[2, 1] := MkVal('v3');
        G2[2, 2] := MkVal('v1');
        G3[2, 2, 2] := MkVal('v2');
        G3[1, 1, 1] := MkVal('v1');
    end;

    procedure Live(): array[3] of JsonValue
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of JsonValue
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of JsonValue
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of JsonValue
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkVal('v9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].SetValue('mut');
        exit(2);
    end;

    local procedure MkVal(N: Text) J: JsonValue
    begin
        J.SetValue(N);
    end;
}

codeunit 85878 "COL RAT JVal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure JVal_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JVal Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].AsText());
        Observer.Observe('JVal_Read', R);
        Observer.Expect('JVal_Read', 'lit=v2 var=v3 copy=v2 d2=v2/v3 d3=v2 chain=v2');
        Observer.Verify();
    end;

    [Test]
    procedure JVal_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JVal Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('JVal_IndexCall', R);
        Observer.Expect('JVal_IndexCall', ' Live.chg=v9 after=v9 Live.mut=mut after=mut Copied.chg=v2 after=v9 Copied.mut=mut after=mut');
        Observer.Verify();
    end;

    [Test]
    procedure JVal_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT JVal Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('JVal_Range', R);
        Observer.Expect('JVal_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: JsonValue): Text
    var
        T: Text;
    begin
        exit(V.AsText());
    end;
}

codeunit 85879 "COL RAT Opt Provider"
{
    var
        G: array[3] of Option A,B,C,D;
        G2: array[2, 2] of Option A,B,C,D;
        G3: array[2, 2, 2] of Option A,B,C,D;

    procedure Seed()
    begin
        G[1] := 0;
        G[2] := 1;
        G[3] := 2;
        G2[1, 1] := 0;
        G2[1, 2] := 1;
        G2[2, 1] := 2;
        G2[2, 2] := 0;
        G3[2, 2, 2] := 1;
        G3[1, 1, 1] := 0;
    end;

    procedure Live(): array[3] of Option A,B,C,D
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Option A,B,C,D
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Option A,B,C,D
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Option A,B,C,D
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 3;
        exit(2);
    end;
}

codeunit 85880 "COL RAT Opt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Opt_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Opt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Opt_Read', R);
        Observer.Expect('Opt_Read', 'lit=1 var=2 copy=1 d2=1/2 d3=1 fmt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Opt_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Opt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Opt_IndexCall', R);
        Observer.Expect('Opt_IndexCall', ' Live.chg=3 after=3 Copied.chg=1 after=3');
        Observer.Verify();
    end;

    [Test]
    procedure Opt_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Opt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Opt_Range', R);
        Observer.Expect('Opt_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Option A,B,C,D): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85881 "COL RAT Rec Provider"
{
    var
        G: array[3] of Record "COL RAT Rec";
        G2: array[2, 2] of Record "COL RAT Rec";
        G3: array[2, 2, 2] of Record "COL RAT Rec";

    procedure Seed()
    begin
        G[1] := MkRec('r1');
        G[2] := MkRec('r2');
        G[3] := MkRec('r3');
        G2[1, 1] := MkRec('r1');
        G2[1, 2] := MkRec('r2');
        G2[2, 1] := MkRec('r3');
        G2[2, 2] := MkRec('r1');
        G3[2, 2, 2] := MkRec('r2');
        G3[1, 1, 1] := MkRec('r1');
    end;

    procedure Live(): array[3] of Record "COL RAT Rec"
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Record "COL RAT Rec"
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Record "COL RAT Rec"
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Record "COL RAT Rec"
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkRec('r9');
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Name := 'mut';
        exit(2);
    end;

    local procedure MkRec(N: Text) R: Record "COL RAT Rec"
    begin
        R.Code := CopyStr(N, 1, 10);
        R.Name := CopyStr(N, 1, 20);
    end;
}

codeunit 85882 "COL RAT Rec Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rec_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Rec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Name);
        Observer.Observe('Rec_Read', R);
        Observer.Expect('Rec_Read', 'lit=r2 var=r3 copy=r2 d2=r2/r3 d3=r2 chain=r2');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Rec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Rec_IndexCall', R);
        Observer.Expect('Rec_IndexCall', ' Live.chg=r9 after=r9 Live.mut=mut after=mut Copied.chg=r2 after=r9 Copied.mut=r2 after=mut');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Rec Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Rec_Range', R);
        Observer.Expect('Rec_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Record "COL RAT Rec"): Text
    var
        T: Text;
    begin
        exit(V.Name);
    end;
}

codeunit 85883 "COL RAT RecId Provider"
{
    var
        G: array[3] of RecordId;
        G2: array[2, 2] of RecordId;
        G3: array[2, 2, 2] of RecordId;

    procedure Seed()
    begin
        G[1] := MkRid('1');
        G[2] := MkRid('2');
        G[3] := MkRid('3');
        G2[1, 1] := MkRid('1');
        G2[1, 2] := MkRid('2');
        G2[2, 1] := MkRid('3');
        G2[2, 2] := MkRid('1');
        G3[2, 2, 2] := MkRid('2');
        G3[1, 1, 1] := MkRid('1');
    end;

    procedure Live(): array[3] of RecordId
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of RecordId
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of RecordId
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of RecordId
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := MkRid('9');
        exit(2);
    end;

    local procedure MkRid(C: Text): RecordId
    var
        T: Record "COL RAT Rec";
    begin
        T.Code := C;
        exit(T.RecordId());
    end;
}

codeunit 85884 "COL RAT RecId Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecId_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecId Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('RecId_Read', R);
        Observer.Expect('RecId_Read', 'lit=COL RAT Rec: 2 var=COL RAT Rec: 3 copy=COL RAT Rec: 2 d2=COL RAT Rec: 2/COL RAT Rec: 3 d3=COL RAT Rec: 2 fmt=COL RAT Rec: 1');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecId Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('RecId_IndexCall', R);
        Observer.Expect('RecId_IndexCall', ' Live.chg=COL RAT Rec: 9 after=COL RAT Rec: 9 Copied.chg=COL RAT Rec: 2 after=COL RAT Rec: 9');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecId Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('RecId_Range', R);
        Observer.Expect('RecId_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: RecordId): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85885 "COL RAT RecT Provider"
{
    var
        G: array[3] of Record "COL RAT Rec" temporary;
        G2: array[2, 2] of Record "COL RAT Rec" temporary;
        G3: array[2, 2, 2] of Record "COL RAT Rec" temporary;

    procedure Seed()
    begin
        G[1].DeleteAll();
        G[2].DeleteAll();
        G[3].DeleteAll();
        G2[1, 1].DeleteAll();
        G2[1, 2].DeleteAll();
        G2[2, 1].DeleteAll();
        G2[2, 2].DeleteAll();
        G3[2, 2, 2].DeleteAll();
        G3[1, 1, 1].DeleteAll();
        G[1].Code := 'G1';
        G[1].Name := 't0';
        G[1].Insert();
        G[2].Code := 'G2';
        G[2].Name := 't1';
        G[2].Insert();
        G[3].Code := 'G3';
        G[3].Name := 't2';
        G[3].Insert();
        G2[1, 1].Code := 'G211';
        G2[1, 1].Name := 't0';
        G2[1, 1].Insert();
        G2[1, 2].Code := 'G212';
        G2[1, 2].Name := 't1';
        G2[1, 2].Insert();
        G2[2, 1].Code := 'G221';
        G2[2, 1].Name := 't2';
        G2[2, 1].Insert();
        G2[2, 2].Code := 'G222';
        G2[2, 2].Name := 't0';
        G2[2, 2].Insert();
        G3[2, 2, 2].Code := 'G3222';
        G3[2, 2, 2].Name := 't1';
        G3[2, 2, 2].Insert();
        G3[1, 1, 1].Code := 'G3111';
        G3[1, 1, 1].Name := 't0';
        G3[1, 1, 1].Insert();
    end;

    procedure Live(): array[3] of Record "COL RAT Rec" temporary
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Record "COL RAT Rec" temporary
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Record "COL RAT Rec" temporary
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Record "COL RAT Rec" temporary
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2].Name := 'chg';
        G[2].Modify();
        exit(2);
    end;

    procedure Mut(): Integer
    begin
        G[2].Name := 'mut';
        exit(2);
    end;
}

codeunit 85886 "COL RAT RecT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecT_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' chain=' + Format(P.Live()[2].Name);
        Observer.Observe('RecT_Read', R);
        Observer.Expect('RecT_Read', 'lit=t1:0 var=t2:0 copy=t1:0 d2=t1:0/t2:0 d3=t1:0 chain=t1');
        Observer.Verify();
    end;

    [Test]
    procedure RecT_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Live.mut=' + Show(P.Live()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.mut=' + Show(P.Copied()[P.Mut()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('RecT_IndexCall', R);
        Observer.Expect('RecT_IndexCall', ' Live.chg=chg:0 after=chg:0 Live.mut=mut:0 after=mut:0 Copied.chg=t1:0 after=chg:0 Copied.mut=t1:0 after=mut:0');
        Observer.Verify();
    end;

    [Test]
    procedure RecT_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT RecT Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('RecT_Range', R);
        Observer.Expect('RecT_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Record "COL RAT Rec" temporary): Text
    var
        T: Text;
    begin
        exit(V.Name + ':' + Format(V.Count()));
    end;
}

codeunit 85887 "COL RAT Time Provider"
{
    var
        G: array[3] of Time;
        G2: array[2, 2] of Time;
        G3: array[2, 2, 2] of Time;

    procedure Seed()
    begin
        G[1] := 010000T;
        G[2] := 020000T;
        G[3] := 030000T;
        G2[1, 1] := 010000T;
        G2[1, 2] := 020000T;
        G2[2, 1] := 030000T;
        G2[2, 2] := 010000T;
        G3[2, 2, 2] := 020000T;
        G3[1, 1, 1] := 010000T;
    end;

    procedure Live(): array[3] of Time
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Time
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Time
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Time
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 090000T;
        exit(2);
    end;
}

codeunit 85888 "COL RAT Time Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Time_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Time Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Time_Read', R);
        Observer.Expect('Time_Read', 'lit=02:00:00 var=03:00:00 copy=02:00:00 d2=02:00:00/03:00:00 d3=02:00:00 fmt=01:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Time_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Time Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Time_IndexCall', R);
        Observer.Expect('Time_IndexCall', ' Live.chg=09:00:00 after=09:00:00 Copied.chg=02:00:00 after=09:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Time Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Time_Range', R);
        Observer.Expect('Time_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Time): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85889 "COL RAT Txt Provider"
{
    var
        G: array[3] of Text[10];
        G2: array[2, 2] of Text[10];
        G3: array[2, 2, 2] of Text[10];

    procedure Seed()
    begin
        G[1] := 'a';
        G[2] := 'bb';
        G[3] := 'ccc';
        G2[1, 1] := 'a';
        G2[1, 2] := 'bb';
        G2[2, 1] := 'ccc';
        G2[2, 2] := 'a';
        G3[2, 2, 2] := 'bb';
        G3[1, 1, 1] := 'a';
    end;

    procedure Live(): array[3] of Text[10]
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Text[10]
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Text[10]
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Text[10]
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 'zz';
        exit(2);
    end;
}

codeunit 85890 "COL RAT Txt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Txt_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Txt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Txt_Read', R);
        Observer.Expect('Txt_Read', 'lit=bb var=ccc copy=bb d2=bb/ccc d3=bb fmt=a');
        Observer.Verify();
    end;

    [Test]
    procedure Txt_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Txt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Txt_IndexCall', R);
        Observer.Expect('Txt_IndexCall', ' Live.chg=zz after=zz Copied.chg=bb after=zz');
        Observer.Verify();
    end;

    [Test]
    procedure Txt_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Txt Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Txt_Range', R);
        Observer.Expect('Txt_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Text[10]): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85891 "COL RAT TxtU Provider"
{
    var
        G: array[3] of Text;
        G2: array[2, 2] of Text;
        G3: array[2, 2, 2] of Text;

    procedure Seed()
    begin
        G[1] := 'a';
        G[2] := 'bb';
        G[3] := 'ccc';
        G2[1, 1] := 'a';
        G2[1, 2] := 'bb';
        G2[2, 1] := 'ccc';
        G2[2, 2] := 'a';
        G3[2, 2, 2] := 'bb';
        G3[1, 1, 1] := 'a';
    end;

    procedure Live(): array[3] of Text
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Text
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Text
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Text
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 'zz';
        exit(2);
    end;
}

codeunit 85892 "COL RAT TxtU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TxtU_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT TxtU Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('TxtU_Read', R);
        Observer.Expect('TxtU_Read', 'lit=bb var=ccc copy=bb d2=bb/ccc d3=bb fmt=a');
        Observer.Verify();
    end;

    [Test]
    procedure TxtU_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT TxtU Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('TxtU_IndexCall', R);
        Observer.Expect('TxtU_IndexCall', ' Live.chg=zz after=zz Copied.chg=bb after=zz');
        Observer.Verify();
    end;

    [Test]
    procedure TxtU_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT TxtU Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('TxtU_Range', R);
        Observer.Expect('TxtU_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Text): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}

codeunit 85893 "COL RAT Var Provider"
{
    var
        G: array[3] of Variant;
        G2: array[2, 2] of Variant;
        G3: array[2, 2, 2] of Variant;

    procedure Seed()
    begin
        G[1] := 10;
        G[2] := 'bb';
        G[3] := true;
        G2[1, 1] := 10;
        G2[1, 2] := 'bb';
        G2[2, 1] := true;
        G2[2, 2] := 10;
        G3[2, 2, 2] := 'bb';
        G3[1, 1, 1] := 10;
    end;

    procedure Live(): array[3] of Variant
    begin
        exit(G);
    end;

    procedure Live2(): array[2, 2] of Variant
    begin
        exit(G2);
    end;

    procedure Live3(): array[2, 2, 2] of Variant
    begin
        exit(G3);
    end;

    procedure Copied() R: array[3] of Variant
    var
        I: Integer;
    begin
        for I := 1 to 3 do
            R[I] := G[I];
    end;

    procedure Chg(): Integer
    begin
        G[2] := 99;
        exit(2);
    end;
}

codeunit 85894 "COL RAT Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Var_Read()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Var Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += 'lit=' + Show(P.Live()[2]);
        I := 3;
        R += ' var=' + Show(P.Live()[I]);
        R += ' copy=' + Show(P.Copied()[2]);
        R += ' d2=' + Show(P.Live2()[1, 2]) + '/' + Show(P.Live2()[2][1]);
        R += ' d3=' + Show(P.Live3()[2, 2, 2]);
        R += ' fmt=' + Format(P.Live()[1], 0, 9);
        Observer.Observe('Var_Read', R);
        Observer.Expect('Var_Read', 'lit=bb var=true copy=bb d2=bb/true d3=bb fmt=10');
        Observer.Verify();
    end;

    [Test]
    procedure Var_IndexCall()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Var Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        R += ' Live.chg=' + Show(P.Live()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        P.Seed();
        R += ' Copied.chg=' + Show(P.Copied()[P.Chg()]);
        R += ' after=' + Show(P.Live()[2]);
        Observer.Observe('Var_IndexCall', R);
        Observer.Expect('Var_IndexCall', ' Live.chg=99 after=99 Copied.chg=bb after=99');
        Observer.Verify();
    end;

    [Test]
    procedure Var_Range()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RAT Var Provider";
        R: Text;
        I: Integer;
    begin
        P.Seed();
        I := 0;
        asserterror Error(Show(P.Live()[I]));
        R := 'low=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 4;
        asserterror Error(Show(P.Live()[I]));
        R += ' high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        I := 3;
        asserterror Error(Show(P.Live2()[1, I]));
        R += ' d2high=' + GetLastErrorCode() + ':' + GetLastErrorText();
        Observer.Observe('Var_Range', R);
        Observer.Expect('Var_Range', 'low=IndexOutOfBounds:Index out of bounds. high=IndexOutOfBounds:Index out of bounds. d2high=IndexOutOfBounds:Index out of bounds.');
        Observer.Verify();
    end;

    local procedure Show(V: Variant): Text
    var
        T: Text;
    begin
        exit(Format(V, 0, 9));
    end;
}
