// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RABV ..." (ids 86040, 86042, 86043)
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. An array that a procedure returns with exit(A), where A is its
//   by-value array parameter, or fills with CopyArray(Result, A, 1) from that parameter, and an element of it read after the return.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5; the pull request CI run confirms the other versions.
//
// What BC did (BC 28.5):
// - Integer elements read normally through every source below.
// - Clear(E) of a Record element of such an array raises nothing.
// - An Interface array that was never filled gives the catchable error "Interface not initialized".
// Held (not a test): for elements of type Record (temporary and not), Codeunit, Interface and Variant (holding an Integer, a
// JsonObject or a Record), BC fails the whole test with "Unexpected CLR exception thrown." and neither asserterror nor a
// TryFunction catches it, so such a case cannot be a test. G is a global array, Echo(A) is exit(A), ByValue() is exit(Echo(G)).
// - System.NullReferenceException: a use of P.ByValue()[2] (a field read, a method, passing it by value, a field write), of
//   Echo(G)[2] inside the codeunit, and of the element of a result that CopyArray(Result, A, 1) filled from a by-value parameter.
//   For Record elements also P.Echo(Local)[2] with a public Echo.
// - System.ArgumentNullException (Parameter 'fromRecord'), Record elements only: assigning P.ByValue()[2] to a variable,
//   RecordRef.GetTable of it, CopyArray(Result, Echo(G), 1) and CopyArray(Local, P.ByValue(), 1).
// - System.NullReferenceException, Codeunit, Interface and Variant elements: assigning P.ByValue()[2] to a variable,
//   CopyArray(Result, Echo(G), 1) and CopyArray(Local, P.ByValue(), 1).

table 86040 "COL RABV Rec"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    procedure SetName(V: Text)
    begin
        Name := CopyStr(V, 1, 30);
    end;
}

interface "COL RABV IBox"
{
    procedure GetVal(): Text;
}

codeunit 86040 "COL RABV Box" implements "COL RABV IBox"
{
    var
        Val: Text;

    procedure SetVal(V: Text)
    begin
        Val := V;
    end;

    procedure GetVal(): Text
    begin
        exit(Val);
    end;
}

codeunit 86042 "COL RABV Provider"
{
    var
        Ints: array[3] of Integer;
        TempRecs: array[3] of Record "COL RABV Rec" temporary;
        Recs: array[3] of Record "COL RABV Rec";
        Boxes: array[3] of Interface "COL RABV IBox";

    procedure Seed()
    var
        Table: Record "COL RABV Rec";
        Box: Codeunit "COL RABV Box";
        I: Integer;
    begin
        Table.DeleteAll();
        for I := 1 to 3 do begin
            Ints[I] := I;

            TempRecs[I].Init();
            TempRecs[I].Code := 'G' + Format(I);
            TempRecs[I].Name := CopyStr('abc', I, 1);
            TempRecs[I].Insert();

            Recs[I].Init();
            Recs[I].Code := 'G' + Format(I);
            Recs[I].Name := CopyStr('abc', I, 1);
            Recs[I].Insert();

            Clear(Box);
            Box.SetVal(CopyStr('abc', I, 1));
            Boxes[I] := Box;
        end;
    end;

    procedure ByValueInts(): array[3] of Integer
    begin
        exit(EchoInts(Ints));
    end;

    procedure EchoInts(A: array[3] of Integer): array[3] of Integer
    begin
        exit(A);
    end;

    procedure ByValueNamedInts(): array[3] of Integer
    begin
        exit(EchoNamedInts(Ints));
    end;

    local procedure EchoNamedInts(A: array[3] of Integer) Result: array[3] of Integer
    begin
        CopyArray(Result, A, 1);
    end;

    procedure CopyOfEchoInts() Result: array[3] of Integer
    begin
        CopyArray(Result, EchoInts(Ints), 1);
    end;

    procedure DirectEchoInt(): Integer
    begin
        exit(EchoInts(Ints)[2]);
    end;

    procedure ByValueTempRecs(): array[3] of Record "COL RABV Rec" temporary
    begin
        exit(EchoTempRecs(TempRecs));
    end;

    local procedure EchoTempRecs(A: array[3] of Record "COL RABV Rec" temporary): array[3] of Record "COL RABV Rec" temporary
    begin
        exit(A);
    end;

    procedure CopiedTempRecs() Result: array[3] of Record "COL RABV Rec" temporary
    begin
        CopyArray(Result, TempRecs, 1);
    end;

    procedure StateTempRecs(): Text
    begin
        exit(TempRecs[2].Code + '|' + TempRecs[2].Name);
    end;

    procedure ByValueRecs(): array[3] of Record "COL RABV Rec"
    begin
        exit(EchoRecs(Recs));
    end;

    local procedure EchoRecs(A: array[3] of Record "COL RABV Rec"): array[3] of Record "COL RABV Rec"
    begin
        exit(A);
    end;

    procedure CopiedRecs() Result: array[3] of Record "COL RABV Rec"
    begin
        CopyArray(Result, Recs, 1);
    end;

    procedure StateRecs(): Text
    begin
        exit(Recs[2].Code + '|' + Recs[2].Name);
    end;

    procedure EchoBoxes(A: array[3] of Interface "COL RABV IBox"): array[3] of Interface "COL RABV IBox"
    begin
        exit(A);
    end;

    procedure StateBoxes(): Text
    begin
        exit(Boxes[2].GetVal());
    end;
}

codeunit 86043 "COL RABV Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    // Expect: 2, the element of the returned by-value parameter.
    [Test]
    procedure Integer_ByValueResult()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Assert.AreEqual(2, P.ByValueInts()[2], 'element');
    end;

    // Expect: 2, from a result that CopyArray filled from the by-value parameter.
    [Test]
    procedure Integer_NamedResultFromByValue()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Assert.AreEqual(2, P.ByValueNamedInts()[2], 'element');
    end;

    // Expect: 2, from a result that CopyArray filled from another call result.
    [Test]
    procedure Integer_CopyArrayOfEchoInResult()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Assert.AreEqual(2, P.CopyOfEchoInts()[2], 'element');
    end;

    // Expect: 2, the element of Echo(Global) read inside the codeunit.
    [Test]
    procedure Integer_EchoInsideTheCodeunit()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Assert.AreEqual(2, P.DirectEchoInt(), 'element');
    end;

    // Expect: 0, the element of the echo of a local array that was never filled.
    [Test]
    procedure Integer_PublicEchoOfAnEmptyLocal()
    var
        P: Codeunit "COL RABV Provider";
        L: array[3] of Integer;
    begin
        P.Seed();
        Assert.AreEqual(0, P.EchoInts(L)[2], 'element');
    end;

    // Expect: 2, CopyArray from the returned array into a local array.
    [Test]
    procedure Integer_CopyArrayFromByValueResult()
    var
        P: Codeunit "COL RABV Provider";
        L: array[3] of Integer;
    begin
        P.Seed();
        CopyArray(L, P.ByValueInts(), 1);
        Assert.AreEqual(2, L[2], 'element');
    end;

    // Expect: no error, and the global element stays G2|b.
    [Test]
    procedure TemporaryRecord_ClearOfByValueElement()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Clear(P.ByValueTempRecs()[2]);
        Assert.AreEqual('G2|b', P.StateTempRecs(), 'global element');
    end;

    // Expect: no error, and the global element stays G2|b.
    [Test]
    procedure Record_ClearOfByValueElement()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        Clear(P.ByValueRecs()[2]);
        Assert.AreEqual('G2|b', P.StateRecs(), 'global element');
    end;

    // Expect: the global element stays G2|b, because CopyArray copied the record.
    [Test]
    procedure TemporaryRecord_SetNameOnCopyArrayResultElement()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        P.CopiedTempRecs()[2].SetName('proc');
        Assert.AreEqual('G2|b', P.StateTempRecs(), 'global element');
    end;

    // Expect: the global element stays G2|b, because CopyArray copied the record.
    [Test]
    procedure Record_SetNameOnCopyArrayResultElement()
    var
        P: Codeunit "COL RABV Provider";
    begin
        P.Seed();
        P.CopiedRecs()[2].SetName('proc');
        Assert.AreEqual('G2|b', P.StateRecs(), 'global element');
    end;

    // Expect: InvalidOperation "Interface not initialized", and the global element stays b.
    [Test]
    procedure Interface_UnseededByValueElement()
    var
        P: Codeunit "COL RABV Provider";
        L: array[3] of Interface "COL RABV IBox";
        R: Text;
    begin
        P.Seed();
        asserterror R := P.EchoBoxes(L)[2].GetVal();
        Assert.AreEqual('InvalidOperation', GetLastErrorCode(), 'error code');
        Assert.AreEqual('Interface not initialized', GetLastErrorText(), 'error text');
        Assert.AreEqual('b', P.StateBoxes(), 'global element');
    end;
}
