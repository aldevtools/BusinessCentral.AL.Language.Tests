// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 94750-94774
// Probe: al-runner issue 10599. Observed on BC 28.5 (Linux container).
// Facts: Error text, flag text and code of an index past the end of JsonArray.Set, Insert and RemoveAt, and of RecordRef.FieldIndex and KeyIndex. A Removed key changes the error of KeyIndex.
// BC versions: 27, 28, 29

table 94750 "LT EXR One"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Code; Code[10]) { }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 94751 "LT EXR Many"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Code; Code[10]) { }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { }
        key(K3; Qty) { Enabled = false; }
        key(K4; Code) { ObsoleteState = Pending; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
        key(K5; Amount) { }
    }
}

table 94752 "LT EXR Removed Mid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Code; Code[10]) { }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { }
        key(K3; Qty) { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
        key(K4; Amount) { }
    }
}

table 94753 "LT EXR Removed Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Code; Code[10]) { }
        field(5; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

codeunit 94770 "LT EXR Index Past End"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: Set at the count, one past it and far past it raises IndexOutOfBounds, on an empty, a one-element and a three-element array, for a text, a number and an object.
    [Test]
    procedure JsonArraySet_AtAndPastTheEnd()
    var
        N: Integer;
        I: Integer;
        Kind: Text;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach N in Sizes() do
            foreach I in Past(N, 0) do
                foreach Kind in 'text,number,object'.Split(',') do begin
                    Ok := TrySet(N, I, Kind);
                    Rec(StrSubstNo('n%1_i%2_%3', N, I, Kind), Ok, '');
                end;
        Observer.Expect('n0_i0_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i0_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i0_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i1_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i1_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i1_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i3_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i3_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i3_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: Insert one past the count, two past it and far past it raises IndexOutOfBounds, for a text, a number and an object.
    [Test]
    procedure JsonArrayInsert_PastTheEnd()
    var
        N: Integer;
        I: Integer;
        Kind: Text;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach N in Sizes() do
            foreach I in Past(N, 1) do
                foreach Kind in 'text,number,object'.Split(',') do begin
                    Ok := TryInsert(N, I, Kind);
                    Rec(StrSubstNo('n%1_i%2_%3', N, I, Kind), Ok, '');
                end;
        Observer.Expect('n0_i1_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i2_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i2_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i2_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i3_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i3_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i3_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i5_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i5_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i5_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_text', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_number', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50_object', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: RemoveAt at the count, one past it and far past it raises IndexOutOfBounds.
    [Test]
    procedure JsonArrayRemoveAt_AtAndPastTheEnd()
    var
        N: Integer;
        I: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach N in Sizes() do
            foreach I in Past(N, 0) do begin
                Ok := TryRemoveAt(N, I);
                Rec(StrSubstNo('n%1_i%2', N, I), Ok, '');
            end;
        Observer.Expect('n0_i0', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n0_i50', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i2', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n1_i50', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i3', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i4', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('n3_i50', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: FieldIndex at FieldCount + 1 to + 3 returns the system fields; at 999 and at -1 it raises IndexOutOfBounds.
    [Test]
    procedure FieldIndex_PastTheFields_One()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR One");
        foreach I in Positions(R.FieldCount() + 1, R.FieldCount() + 2, R.FieldCount() + 3, 999, -1) do begin
            Ok := TryFieldIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('i6', 'ok 2000000000 $systemId');
        Observer.Expect('i7', 'ok 2000000001 SystemCreatedAt');
        Observer.Expect('i8', 'ok 2000000002 SystemCreatedBy');
        Observer.Expect('i999', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i-1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: FieldIndex at FieldCount + 1 to + 3 returns the system fields; at 999 and at -1 it raises IndexOutOfBounds.
    [Test]
    procedure FieldIndex_PastTheFields_Many()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR Many");
        foreach I in Positions(R.FieldCount() + 1, R.FieldCount() + 2, R.FieldCount() + 3, 999, -1) do begin
            Ok := TryFieldIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('i6', 'ok 2000000000 $systemId');
        Observer.Expect('i7', 'ok 2000000001 SystemCreatedAt');
        Observer.Expect('i8', 'ok 2000000002 SystemCreatedBy');
        Observer.Expect('i999', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i-1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: KeyIndex outside the keys of a table with no Removed key raises IndexOutOfBounds: one past KeyCount, further, 0 and -1.
    [Test]
    procedure KeyIndex_One()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR One");
        Observer.Observe('keycount', Format(R.KeyCount()));
        foreach I in KeyPositions(R.KeyCount()) do begin
            Ok := TryKeyIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('keycount', '2');
        Observer.Expect('i-1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i0', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i2', 'ok $systemId');
        Observer.Expect('i3', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i4', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i5', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i99', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: A disabled key and a key with ObsoleteState Pending count as keys; outside them KeyIndex raises IndexOutOfBounds.
    [Test]
    procedure KeyIndex_Many()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR Many");
        Observer.Observe('keycount', Format(R.KeyCount()));
        foreach I in KeyPositions(R.KeyCount()) do begin
            Ok := TryKeyIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('keycount', '6');
        Observer.Expect('i-1', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i0', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i6', 'ok $systemId');
        Observer.Expect('i7', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i8', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i9', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Expect('i99', 'IndexOutOfBounds | Index out of bounds. | Index out of bounds.');
        Observer.Verify();
    end;





    // CLAIM: On a table that declares a Removed key, KeyIndex outside the keys raises AL:IndexOutOfRange, not IndexOutOfBounds (Removed key between others).
    [Test]
    procedure KeyIndex_RemovedMid()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR Removed Mid");
        Observer.Observe('keycount', Format(R.KeyCount()));
        foreach I in KeyPositions(R.KeyCount()) do begin
            Ok := TryKeyIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('keycount', '4');
        Observer.Expect('i-1', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i0', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i4', 'ok $systemId');
        Observer.Expect('i5', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i6', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i7', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i99', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Verify();
    end;





    // CLAIM: The same when the Removed key is declared last.
    [Test]
    procedure KeyIndex_RemovedLast()
    var
        R: RecordRef;
        I: Integer;
        Ok: Boolean;
        Info: Text;
    begin
        Clear(Observer);
        R.Open(Database::"LT EXR Removed Last");
        Observer.Observe('keycount', Format(R.KeyCount()));
        foreach I in KeyPositions(R.KeyCount()) do begin
            Ok := TryKeyIndex(R, I, Info);
            Rec(StrSubstNo('i%1', I), Ok, Info);
        end;
        Observer.Expect('keycount', '2');
        Observer.Expect('i-1', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i0', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i2', 'ok $systemId');
        Observer.Expect('i3', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i4', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i5', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Expect('i99', 'AL:IndexOutOfRange | Index was outside the bounds of the array. | Index was outside the bounds of the array.');
        Observer.Verify();
    end;





    [TryFunction]
    local procedure TrySet(N: Integer; I: Integer; Kind: Text)
    var
        Arr: JsonArray;
        Obj: JsonObject;
        J: Integer;
    begin
        for J := 1 to N do
            Arr.Add(J);
        case Kind of
            'text':
                Arr.Set(I, 'x');
            'number':
                Arr.Set(I, 7);
            'object':
                Arr.Set(I, Obj);
        end;
    end;
    [TryFunction]
    local procedure TryInsert(N: Integer; I: Integer; Kind: Text)
    var
        Arr: JsonArray;
        Obj: JsonObject;
        J: Integer;
    begin
        for J := 1 to N do
            Arr.Add(J);
        case Kind of
            'text':
                Arr.Insert(I, 'x');
            'number':
                Arr.Insert(I, 7);
            'object':
                Arr.Insert(I, Obj);
        end;
    end;

    [TryFunction]
    local procedure TryRemoveAt(N: Integer; I: Integer)
    var
        Arr: JsonArray;
        J: Integer;
    begin
        for J := 1 to N do
            Arr.Add(J);
        Arr.RemoveAt(I);
    end;

    [TryFunction]
    local procedure TryFieldIndex(var R: RecordRef; I: Integer; var Info: Text)
    var
        F: FieldRef;
    begin
        Info := '';
        F := R.FieldIndex(I);
        Info := Format(F.Number()) + ' ' + F.Name();
    end;

    [TryFunction]
    local procedure TryKeyIndex(var R: RecordRef; I: Integer; var Info: Text)
    var
        K: KeyRef;
    begin
        Info := '';
        K := R.KeyIndex(I);
        Info := K.FieldIndex(1).Name();
    end;

    local procedure Sizes() L: List of [Integer]
    begin
        L.Add(0);
        L.Add(1);
        L.Add(3);
    end;

    local procedure Past(N: Integer; From: Integer) L: List of [Integer]
    begin
        L.Add(N + From);
        L.Add(N + From + 1);
        L.Add(50);
    end;

    local procedure Positions(A: Integer; B: Integer; C: Integer; D: Integer; E: Integer) L: List of [Integer]
    begin
        L.Add(A);
        L.Add(B);
        L.Add(C);
        L.Add(D);
        L.Add(E);
    end;

    local procedure KeyPositions(KeyCount: Integer) L: List of [Integer]
    begin
        L.Add(-1);
        L.Add(0);
        L.Add(KeyCount);
        L.Add(KeyCount + 1);
        L.Add(KeyCount + 2);
        L.Add(KeyCount + 3);
        L.Add(99);
    end;

    local procedure Rec(N: Text; Ok: Boolean; Info: Text)
    begin
        if Ok then
            Observer.Observe(N, 'ok ' + Info)
        else
            Observer.Observe(N, GetLastErrorCode() + ' | ' + GetLastErrorText(true) + ' | ' + GetLastErrorText());
        ClearLastError();
    end;
}
