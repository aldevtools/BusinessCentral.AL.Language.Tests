// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-indexof-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own codeunits 87295 "List Json Search", 87296 "List Json Search Neighbors"
// Probe: runner issue 9783. Measured on BC 27.5, 28.5 and 29.0; every literal asserted below is what BC produced.
// Facts: List.IndexOf, Contains, LastIndexOf and Remove on a List of [JsonObject]: the same object, an object with equal content built
//   separately, an assignment copy, a Clone, the object changed or cleared after Add, two empty objects, keys in another order, the
//   same object added twice, and an object read back through a JsonArray or a JsonToken; the reported loop that adds an object only
//   when IndexOf returns 0; objects whose content differs a little from the item (a value, a type, 1 against 1.0, a key, an extra key,
//   null, nested objects and arrays). For the differing objects, JsonObject_ContentDiffers_IndexOf reads IndexOf only;
//   JsonObject_ContentDiffers_Search (codeunit 87296) reads Contains, LastIndexOf and Remove for two of them (1 against 1.0, null
//   against a missing key). Neighbors: the same object and equal content on a List of [JsonArray], [JsonValue] and
//   [JsonToken], and JsonArray element order and JsonValue type.
//   Round 2 neighbors (codeunit 87296): a List of [JsonToken] holding value tokens (number, text, boolean, null; built with
//   JsonValue.AsToken and read with JsonToken.ReadFrom) and array tokens (equal, other element order, empty, arrays of objects,
//   null elements, nested arrays), tokens of different kinds (object, array, value), and an object token read from text against
//   one built with Add; a List of [JsonArray] with empty arrays (read and never filled), arrays of objects, null elements, nested
//   arrays and number form; a List of [JsonValue] with null (SetValueToNull, read from text, never set), text, empty text and
//   booleans. Each family also reads Contains, LastIndexOf, Remove and Count for an equal and a differing pair.
//   Every pair (codeunit 87296, al-runner issue 8173; Fixtures used: also codeunit 60019 ALTFixtureCleanup): 50 contents read from text (23
//   scalars, 11 arrays, 16 objects), each stored and searched against every other one, as a token, a value, an array, an object, a member of
//   an object and an element of an array; the variable searched by itself; values that SetValue wrote from each AL type; tokens never
//   assigned, used first by IsValue, AsValue or a failed ReadFrom, and read afterwards. Each pair reads IndexOf, Contains, LastIndexOf,
//   Remove and Count. The result is one rule: a value is found when it has the same JSON type and content. An integer number is not equal to
//   a number with a point (1 and 1.0), 1.5 equals 1.50, texts are compared as written (also dates), keys in any order, the last of a
//   repeated key counts. A Date equals its text, a DateTime, a Time, a Char and undefined equal only themselves in these cells. A token
//   that was never assigned equals null, and what used it first makes no difference.
//   Lengths and look-alikes (codeunit 87296, al-runner issue 8173): arrays of 0, 1, 2, 3 and 10 numbers, with and without null, in a List of
//   [JsonToken] and of [JsonArray]; booleans against texts, numbers and null in all four lists; a number that AL set against null; a value set
//   from an Option. The same rule holds. In the cells of the 50 contents, 1e2 is not found by 100.
// Results: see the Expect lines of each test.
// BC versions: 27.5, 28.5, 29.0

codeunit 87295 "List Json Search"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GotInt: Integer;
        GotBool: Boolean;

    local procedure Show(Ok: Boolean; Value: Text): Text
    var
        Result: Text;
    begin
        if Ok then
            exit(Value);
        Result := 'ERR ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryIndexOf(var L: List of [JsonObject]; O: JsonObject)
    begin
        GotInt := L.IndexOf(O);
    end;

    [TryFunction]
    local procedure TryLastIndexOf(var L: List of [JsonObject]; O: JsonObject)
    begin
        GotInt := L.LastIndexOf(O);
    end;

    [TryFunction]
    local procedure TryContains(var L: List of [JsonObject]; O: JsonObject)
    begin
        GotBool := L.Contains(O);
    end;

    [TryFunction]
    local procedure TryRemove(var L: List of [JsonObject]; O: JsonObject)
    begin
        GotBool := L.Remove(O);
    end;

    local procedure IndexOf(var L: List of [JsonObject]; O: JsonObject): Text
    begin
        exit(Show(TryIndexOf(L, O), Format(GotInt)));
    end;

    local procedure LastIndexOf(var L: List of [JsonObject]; O: JsonObject): Text
    begin
        exit(Show(TryLastIndexOf(L, O), Format(GotInt)));
    end;

    local procedure Contains(var L: List of [JsonObject]; O: JsonObject): Text
    begin
        exit(Show(TryContains(L, O), Format(GotBool)));
    end;

    local procedure Remove(var L: List of [JsonObject]; O: JsonObject): Text
    begin
        exit(Show(TryRemove(L, O), Format(GotBool)));
    end;

    local procedure Text(O: JsonObject): Text
    var
        Result: Text;
    begin
        O.WriteTo(Result);
        exit(Result);
    end;

    local procedure Search(var Observer: Codeunit "Probe Observer"; var L: List of [JsonObject]; O: JsonObject)
    begin
        Observer.Observe('IndexOf', IndexOf(L, O));
        Observer.Observe('Contains', Contains(L, O));
        Observer.Observe('LastIndexOf', LastIndexOf(L, O));
        Observer.Observe('Remove', Remove(L, O));
        Observer.Observe('Count after Remove', Format(L.Count()));
    end;

    // C1: the same object (one handle) that was added.
    [Test]
    procedure JsonObject_SameHandle_Found()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        Search(Observer, L, O);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C2: the reported loop. Each round clears O, adds two keys and adds O to the list only when IndexOf returns 0.
    [Test]
    procedure JsonObject_AddIfMissingLoop_Count()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        Round: Integer;
        Idx: Integer;
    begin
        for Round := 1 to 3 do begin
            Clear(O);
            if Round = 3 then
                O.Add('a', 'y')
            else
                O.Add('a', 'x');
            O.Add('b', '1');
            Idx := L.IndexOf(O);
            Observer.Observe('round ' + Format(Round) + ' IndexOf', Format(Idx));
            if Idx = 0 then
                L.Add(O);
            Observer.Observe('round ' + Format(Round) + ' Count', Format(L.Count()));
        end;
        Observer.Observe('item 1', Text(L.Get(1)));
        Observer.Observe('item last', Text(L.Get(L.Count())));
        Observer.Expect('round 1 IndexOf', '0');
        Observer.Expect('round 1 Count', '1');
        Observer.Expect('round 2 IndexOf', '1');
        Observer.Expect('round 2 Count', '1');
        Observer.Expect('round 3 IndexOf', '0');
        Observer.Expect('round 3 Count', '2');
        Observer.Expect('item 1', '{"a":"x","b":"1"}');
        Observer.Expect('item last', '{"a":"y","b":"1"}');
        Observer.Verify();
    end;

    // C3: a separate object with the same content.
    [Test]
    procedure JsonObject_EqualContentOtherObject_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        O2.Add('a', 1);
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C4: an assignment copy of the added object.
    [Test]
    procedure JsonObject_AssignedCopy_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        O2 := O;
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C5: a Clone of the added object.
    [Test]
    procedure JsonObject_Clone_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        O2 := O.Clone().AsObject();
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C6: the object gets another key after Add.
    [Test]
    procedure JsonObject_ChangedAfterAdd_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        O.Add('z', 2);
        Observer.Observe('item has z', Format(L.Get(1).Contains('z')));
        Observer.Observe('item', Text(L.Get(1)));
        Search(Observer, L, O);
        Observer.Expect('item has z', 'Yes');
        Observer.Expect('item', '{"a":1,"z":2}');
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C7: Clear of the variable after Add.
    [Test]
    procedure JsonObject_ClearedAfterAdd_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        Clear(O);
        Observer.Observe('item has a', Format(L.Get(1).Contains('a')));
        Observer.Observe('item', Text(L.Get(1)));
        Observer.Observe('O', Text(O));
        Search(Observer, L, O);
        Observer.Expect('item has a', 'Yes');
        Observer.Expect('item', '{"a":1}');
        Observer.Expect('O', '{}');
        Observer.Expect('IndexOf', '0');
        Observer.Expect('Contains', 'No');
        Observer.Expect('LastIndexOf', '0');
        Observer.Expect('Remove', 'No');
        Observer.Expect('Count after Remove', '1');
        Observer.Verify();
    end;

    // C8: two objects that were never filled.
    [Test]
    procedure JsonObject_TwoEmpty_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        L.Add(O);
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C8 twin: the same object that was never filled.
    [Test]
    procedure JsonObject_EmptySameHandle_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
    begin
        L.Add(O);
        Search(Observer, L, O);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C9: the same keys and values, added in another order.
    [Test]
    procedure JsonObject_KeysOtherOrder_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        O.Add('b', 2);
        L.Add(O);
        O2.Add('b', 2);
        O2.Add('a', 1);
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C9 twin: the same keys and values in the same order.
    [Test]
    procedure JsonObject_KeysSameOrder_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        O.Add('b', 2);
        L.Add(O);
        O2.Add('a', 1);
        O2.Add('b', 2);
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // C10: the same object added twice.
    [Test]
    procedure JsonObject_AddedTwice_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        L.Add(O);
        Observer.Observe('IndexOf', IndexOf(L, O));
        Observer.Observe('LastIndexOf', LastIndexOf(L, O));
        Observer.Observe('Remove', Remove(L, O));
        Observer.Observe('Count after Remove', Format(L.Count()));
        Observer.Observe('IndexOf after Remove', IndexOf(L, O));
        Observer.Expect('IndexOf', '1');
        Observer.Expect('LastIndexOf', '2');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '1');
        Observer.Expect('IndexOf after Remove', '1');
        Observer.Verify();
    end;

    // C11: the object read back from a JsonArray and through its JsonToken.
    [Test]
    procedure JsonObject_ReadBackFromArrayAndToken_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        A: JsonArray;
        T: JsonToken;
        T2: JsonToken;
    begin
        O.Add('a', 1);
        L.Add(O);
        A.Add(O);
        A.Get(0, T);
        Observer.Observe('from array IndexOf', IndexOf(L, T.AsObject()));
        Observer.Observe('from array Contains', Contains(L, T.AsObject()));
        T2 := O.AsToken();
        Observer.Observe('from token IndexOf', IndexOf(L, T2.AsObject()));
        Observer.Observe('from token Contains', Contains(L, T2.AsObject()));
        Observer.Observe('Count', Format(L.Count()));
        Observer.Expect('from array IndexOf', '1');
        Observer.Expect('from array Contains', 'Yes');
        Observer.Expect('from token IndexOf', '1');
        Observer.Expect('from token Contains', 'Yes');
        Observer.Expect('Count', '1');
        Observer.Verify();
    end;

    // C11 twin: the item read back from the list itself (Get).
    [Test]
    procedure JsonObject_ReadBackFromList_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonObject];
        O: JsonObject;
        O2: JsonObject;
    begin
        O.Add('a', 1);
        L.Add(O);
        O2 := L.Get(1);
        Search(Observer, L, O2);
        Observer.Expect('IndexOf', '1');
        Observer.Expect('Contains', 'Yes');
        Observer.Expect('LastIndexOf', '1');
        Observer.Expect('Remove', 'Yes');
        Observer.Expect('Count after Remove', '0');
        Observer.Verify();
    end;

    // One search per pair: the list holds the first object, IndexOf searches the second (content close to, but not equal to, the first;
    // or equal nested content).
    local procedure Pair(A: JsonObject; B: JsonObject): Text
    var
        L: List of [JsonObject];
    begin
        L.Add(A);
        exit(IndexOf(L, B));
    end;

    local procedure Obj(Json: Text): JsonObject
    var
        O: JsonObject;
    begin
        O.ReadFrom(Json);
        exit(O);
    end;

    // content that differs in a value, a type, a key, a key case, or by an extra key.
    [Test]
    procedure JsonObject_ContentDiffers_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        A: JsonObject;
        B: JsonObject;
        V: JsonValue;
    begin
        Observer.Observe('1 vs 2', Pair(Obj('{"a":1}'), Obj('{"a":2}')));
        Observer.Observe('1 vs "1"', Pair(Obj('{"a":1}'), Obj('{"a":"1"}')));
        Observer.Observe('1 vs 1.0', Pair(Obj('{"a":1}'), Obj('{"a":1.0}')));
        Observer.Observe('true vs "true"', Pair(Obj('{"a":true}'), Obj('{"a":"true"}')));
        Observer.Observe('"x" vs "X"', Pair(Obj('{"a":"x"}'), Obj('{"a":"X"}')));
        Observer.Observe('key a vs A', Pair(Obj('{"a":1}'), Obj('{"A":1}')));
        Observer.Observe('subset in list', Pair(Obj('{"a":1}'), Obj('{"a":1,"b":2}')));
        Observer.Observe('superset in list', Pair(Obj('{"a":1,"b":2}'), Obj('{"a":1}')));
        Observer.Observe('null vs null', Pair(Obj('{"a":null}'), Obj('{"a":null}')));
        Observer.Observe('null vs missing', Pair(Obj('{"a":null}'), Obj('{}')));
        Observer.Observe('nested equal', Pair(Obj('{"n":{"x":1,"y":[1,2]}}'), Obj('{"n":{"y":[1,2],"x":1}}')));
        Observer.Observe('nested array order', Pair(Obj('{"n":[1,2]}'), Obj('{"n":[2,1]}')));
        Observer.Observe('read vs built', Pair(Obj('{"a":1,"b":"x"}'), BuiltAB()));
        A.Add('a', 1);
        V.SetValue(1.0);
        B.Add('a', V);
        Observer.Observe('Add 1 vs Add 1.0', Pair(A, B));
        Clear(A);
        Clear(B);
        A.Add('a', 'x');
        B.Add('a', 'x ');
        Observer.Observe('"x" vs "x "', Pair(A, B));
        Observer.Expect('1 vs 2', '0');
        Observer.Expect('1 vs "1"', '0');
        Observer.Expect('1 vs 1.0', '0');
        Observer.Expect('true vs "true"', '0');
        Observer.Expect('"x" vs "X"', '0');
        Observer.Expect('key a vs A', '0');
        Observer.Expect('subset in list', '0');
        Observer.Expect('superset in list', '0');
        Observer.Expect('null vs null', '1');
        Observer.Expect('null vs missing', '0');
        Observer.Expect('nested equal', '1');
        Observer.Expect('nested array order', '0');
        Observer.Expect('read vs built', '1');
        Observer.Expect('Add 1 vs Add 1.0', '0');
        Observer.Expect('"x" vs "x "', '0');
        Observer.Verify();
    end;

    local procedure BuiltAB(): JsonObject
    var
        O: JsonObject;
    begin
        O.Add('a', 1);
        O.Add('b', 'x');
        exit(O);
    end;
}

codeunit 87296 "List Json Search Neighbors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // the same JsonArray and a separate JsonArray with the same content.
    [Test]
    procedure JsonArray_SameAndEqual_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonArray];
        A: JsonArray;
        A2: JsonArray;
    begin
        A.Add(1);
        L.Add(A);
        A2.Add(1);
        Observer.Observe('same IndexOf', Format(L.IndexOf(A)));
        Observer.Observe('same Contains', Format(L.Contains(A)));
        Observer.Observe('same LastIndexOf', Format(L.LastIndexOf(A)));
        Observer.Observe('equal IndexOf', Format(L.IndexOf(A2)));
        Observer.Observe('equal Contains', Format(L.Contains(A2)));
        Observer.Observe('equal LastIndexOf', Format(L.LastIndexOf(A2)));
        Observer.Observe('equal Remove', Format(L.Remove(A2)));
        Observer.Observe('Count after equal Remove', Format(L.Count()));
        Observer.Observe('same Remove', Format(L.Remove(A)));
        Observer.Observe('Count after same Remove', Format(L.Count()));
        Observer.Expect('same IndexOf', '1');
        Observer.Expect('same Contains', 'Yes');
        Observer.Expect('same LastIndexOf', '1');
        Observer.Expect('equal IndexOf', '1');
        Observer.Expect('equal Contains', 'Yes');
        Observer.Expect('equal LastIndexOf', '1');
        Observer.Expect('equal Remove', 'Yes');
        Observer.Expect('Count after equal Remove', '0');
        Observer.Expect('same Remove', 'No');
        Observer.Expect('Count after same Remove', '0');
        Observer.Verify();
    end;

    // the same JsonValue and a separate JsonValue with the same value.
    [Test]
    procedure JsonValue_SameAndEqual_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonValue];
        V: JsonValue;
        V2: JsonValue;
    begin
        V.SetValue(1);
        L.Add(V);
        V2.SetValue(1);
        Observer.Observe('same IndexOf', Format(L.IndexOf(V)));
        Observer.Observe('same Contains', Format(L.Contains(V)));
        Observer.Observe('same LastIndexOf', Format(L.LastIndexOf(V)));
        Observer.Observe('equal IndexOf', Format(L.IndexOf(V2)));
        Observer.Observe('equal Contains', Format(L.Contains(V2)));
        Observer.Observe('equal LastIndexOf', Format(L.LastIndexOf(V2)));
        Observer.Observe('equal Remove', Format(L.Remove(V2)));
        Observer.Observe('Count after equal Remove', Format(L.Count()));
        Observer.Observe('same Remove', Format(L.Remove(V)));
        Observer.Observe('Count after same Remove', Format(L.Count()));
        Observer.Expect('same IndexOf', '1');
        Observer.Expect('same Contains', 'Yes');
        Observer.Expect('same LastIndexOf', '1');
        Observer.Expect('equal IndexOf', '1');
        Observer.Expect('equal Contains', 'Yes');
        Observer.Expect('equal LastIndexOf', '1');
        Observer.Expect('equal Remove', 'Yes');
        Observer.Expect('Count after equal Remove', '0');
        Observer.Expect('same Remove', 'No');
        Observer.Expect('Count after same Remove', '0');
        Observer.Verify();
    end;

    // the same JsonToken and a separate JsonToken of an object with the same content.
    [Test]
    procedure JsonToken_SameAndEqual_Search()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [JsonToken];
        O: JsonObject;
        O2: JsonObject;
        T: JsonToken;
        T2: JsonToken;
    begin
        O.Add('a', 1);
        T := O.AsToken();
        L.Add(T);
        O2.Add('a', 1);
        T2 := O2.AsToken();
        Observer.Observe('same IndexOf', Format(L.IndexOf(T)));
        Observer.Observe('same Contains', Format(L.Contains(T)));
        Observer.Observe('same LastIndexOf', Format(L.LastIndexOf(T)));
        Observer.Observe('object token IndexOf', Format(L.IndexOf(O.AsToken())));
        Observer.Observe('equal IndexOf', Format(L.IndexOf(T2)));
        Observer.Observe('equal Contains', Format(L.Contains(T2)));
        Observer.Observe('equal LastIndexOf', Format(L.LastIndexOf(T2)));
        Observer.Observe('equal Remove', Format(L.Remove(T2)));
        Observer.Observe('Count after equal Remove', Format(L.Count()));
        Observer.Observe('same Remove', Format(L.Remove(T)));
        Observer.Observe('Count after same Remove', Format(L.Count()));
        Observer.Expect('same IndexOf', '1');
        Observer.Expect('same Contains', 'Yes');
        Observer.Expect('same LastIndexOf', '1');
        Observer.Expect('object token IndexOf', '1');
        Observer.Expect('equal IndexOf', '1');
        Observer.Expect('equal Contains', 'Yes');
        Observer.Expect('equal LastIndexOf', '1');
        Observer.Expect('equal Remove', 'Yes');
        Observer.Expect('Count after equal Remove', '0');
        Observer.Expect('same Remove', 'No');
        Observer.Expect('Count after same Remove', '0');
        Observer.Verify();
    end;

    // content close to, but not equal to, the item: JsonArray element order, JsonValue type and number form.
    [Test]
    procedure JsonArrayValue_ContentDiffers_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        LA: List of [JsonArray];
        LV: List of [JsonValue];
        A: JsonArray;
        A2: JsonArray;
        V: JsonValue;
        V2: JsonValue;
    begin
        A.Add(1);
        A.Add(2);
        LA.Add(A);
        A2.Add(2);
        A2.Add(1);
        Observer.Observe('array [1,2] vs [2,1]', Format(LA.IndexOf(A2)));
        V.SetValue(1);
        LV.Add(V);
        V2.SetValue('1');
        Observer.Observe('value 1 vs "1"', Format(LV.IndexOf(V2)));
        V2.SetValue(1.0);
        Observer.Observe('value 1 vs 1.0', Format(LV.IndexOf(V2)));
        V2.SetValue(2);
        Observer.Observe('value 1 vs 2', Format(LV.IndexOf(V2)));
        V2.SetValueToNull();
        Observer.Observe('value 1 vs null', Format(LV.IndexOf(V2)));
        Observer.Expect('array [1,2] vs [2,1]', '0');
        Observer.Expect('value 1 vs "1"', '0');
        Observer.Expect('value 1 vs 1.0', '0');
        Observer.Expect('value 1 vs 2', '0');
        Observer.Expect('value 1 vs null', '0');
        Observer.Verify();
    end;

    local procedure Tok(Json: Text): JsonToken
    var
        T: JsonToken;
    begin
        T.ReadFrom(Json);
        exit(T);
    end;

    local procedure Arr(Json: Text): JsonArray
    var
        A: JsonArray;
    begin
        A.ReadFrom(Json);
        exit(A);
    end;

    local procedure TokPair(A: JsonToken; B: JsonToken): Text
    var
        L: List of [JsonToken];
    begin
        L.Add(A);
        exit(Format(L.IndexOf(B)));
    end;

    local procedure ArrPair(A: JsonArray; B: JsonArray): Text
    var
        L: List of [JsonArray];
    begin
        L.Add(A);
        exit(Format(L.IndexOf(B)));
    end;

    local procedure ValPair(A: JsonValue; B: JsonValue): Text
    var
        L: List of [JsonValue];
    begin
        L.Add(A);
        exit(Format(L.IndexOf(B)));
    end;

    local procedure TokSearch(var Observer: Codeunit "Probe Observer"; Name: Text; A: JsonToken; B: JsonToken)
    var
        L: List of [JsonToken];
    begin
        L.Add(A);
        Observer.Observe(Name + ' IndexOf', Format(L.IndexOf(B)));
        Observer.Observe(Name + ' Contains', Format(L.Contains(B)));
        Observer.Observe(Name + ' LastIndexOf', Format(L.LastIndexOf(B)));
        Observer.Observe(Name + ' Remove', Format(L.Remove(B)));
        Observer.Observe(Name + ' Count after Remove', Format(L.Count()));
    end;

    local procedure ArrSearch(var Observer: Codeunit "Probe Observer"; Name: Text; A: JsonArray; B: JsonArray)
    var
        L: List of [JsonArray];
    begin
        L.Add(A);
        Observer.Observe(Name + ' IndexOf', Format(L.IndexOf(B)));
        Observer.Observe(Name + ' Contains', Format(L.Contains(B)));
        Observer.Observe(Name + ' LastIndexOf', Format(L.LastIndexOf(B)));
        Observer.Observe(Name + ' Remove', Format(L.Remove(B)));
        Observer.Observe(Name + ' Count after Remove', Format(L.Count()));
    end;

    local procedure ValSearch(var Observer: Codeunit "Probe Observer"; Name: Text; A: JsonValue; B: JsonValue)
    var
        L: List of [JsonValue];
    begin
        L.Add(A);
        Observer.Observe(Name + ' IndexOf', Format(L.IndexOf(B)));
        Observer.Observe(Name + ' Contains', Format(L.Contains(B)));
        Observer.Observe(Name + ' LastIndexOf', Format(L.LastIndexOf(B)));
        Observer.Observe(Name + ' Remove', Format(L.Remove(B)));
        Observer.Observe(Name + ' Count after Remove', Format(L.Count()));
    end;

    local procedure Val(Json: Text): JsonValue
    begin
        exit(Tok(Json).AsValue());
    end;

    local procedure ObjSearch(var Observer: Codeunit "Probe Observer"; Name: Text; A: JsonObject; B: JsonObject)
    var
        L: List of [JsonObject];
    begin
        L.Add(A);
        Observer.Observe(Name + ' IndexOf', Format(L.IndexOf(B)));
        Observer.Observe(Name + ' Contains', Format(L.Contains(B)));
        Observer.Observe(Name + ' LastIndexOf', Format(L.LastIndexOf(B)));
        Observer.Observe(Name + ' Remove', Format(L.Remove(B)));
        Observer.Observe(Name + ' Count after Remove', Format(L.Count()));
    end;

    // value tokens: built with JsonValue.AsToken and read with JsonToken.ReadFrom.
    [Test]
    procedure JsonToken_ValueToken_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        V: JsonValue;
        V2: JsonValue;
    begin
        V.SetValue(1);
        V2.SetValue(1);
        Observer.Observe('built 1 vs 1', TokPair(V.AsToken(), V2.AsToken()));
        Observer.Observe('same value token', TokPair(V.AsToken(), V.AsToken()));
        V2.SetValue('1');
        Observer.Observe('built 1 vs "1"', TokPair(V.AsToken(), V2.AsToken()));
        V2.SetValue(1.0);
        Observer.Observe('built 1 vs 1.0', TokPair(V.AsToken(), V2.AsToken()));
        V.SetValueToNull();
        V2.SetValueToNull();
        Observer.Observe('built null vs null', TokPair(V.AsToken(), V2.AsToken()));
        Observer.Observe('read 1 vs 1', TokPair(Tok('1'), Tok('1')));
        Observer.Observe('read 1 vs "1"', TokPair(Tok('1'), Tok('"1"')));
        Observer.Observe('read 1 vs 1.0', TokPair(Tok('1'), Tok('1.0')));
        Observer.Observe('read 1 vs 2', TokPair(Tok('1'), Tok('2')));
        Observer.Observe('read "x" vs "x"', TokPair(Tok('"x"'), Tok('"x"')));
        Observer.Observe('read "x" vs "X"', TokPair(Tok('"x"'), Tok('"X"')));
        Observer.Observe('read true vs true', TokPair(Tok('true'), Tok('true')));
        Observer.Observe('read true vs "true"', TokPair(Tok('true'), Tok('"true"')));
        Observer.Observe('read null vs null', TokPair(Tok('null'), Tok('null')));
        Observer.Observe('read "" vs null', TokPair(Tok('""'), Tok('null')));
        V.SetValue(1);
        Observer.Observe('read 1 vs built 1', TokPair(Tok('1'), V.AsToken()));
        Observer.Expect('built 1 vs 1', '1');
        Observer.Expect('same value token', '1');
        Observer.Expect('built 1 vs "1"', '0');
        Observer.Expect('built 1 vs 1.0', '0');
        Observer.Expect('built null vs null', '1');
        Observer.Expect('read 1 vs 1', '1');
        Observer.Expect('read 1 vs "1"', '0');
        Observer.Expect('read 1 vs 1.0', '0');
        Observer.Expect('read 1 vs 2', '0');
        Observer.Expect('read "x" vs "x"', '1');
        Observer.Expect('read "x" vs "X"', '0');
        Observer.Expect('read true vs true', '1');
        Observer.Expect('read true vs "true"', '0');
        Observer.Expect('read null vs null', '1');
        Observer.Expect('read "" vs null', '0');
        Observer.Expect('read 1 vs built 1', '1');
        Observer.Verify();
    end;

    // value tokens: all four searches and Remove for an equal pair, a null pair and a differing pair.
    [Test]
    procedure JsonToken_ValueToken_Search()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TokSearch(Observer, '1 vs 1', Tok('1'), Tok('1'));
        TokSearch(Observer, 'null vs null', Tok('null'), Tok('null'));
        TokSearch(Observer, '1 vs "1"', Tok('1'), Tok('"1"'));
        Observer.Expect('1 vs 1 IndexOf', '1');
        Observer.Expect('1 vs 1 Contains', 'Yes');
        Observer.Expect('1 vs 1 LastIndexOf', '1');
        Observer.Expect('1 vs 1 Remove', 'Yes');
        Observer.Expect('1 vs 1 Count after Remove', '0');
        Observer.Expect('null vs null IndexOf', '1');
        Observer.Expect('null vs null Contains', 'Yes');
        Observer.Expect('null vs null LastIndexOf', '1');
        Observer.Expect('null vs null Remove', 'Yes');
        Observer.Expect('null vs null Count after Remove', '0');
        Observer.Expect('1 vs "1" IndexOf', '0');
        Observer.Expect('1 vs "1" Contains', 'No');
        Observer.Expect('1 vs "1" LastIndexOf', '0');
        Observer.Expect('1 vs "1" Remove', 'No');
        Observer.Expect('1 vs "1" Count after Remove', '1');
        Observer.Verify();
    end;

    // array tokens: equal content, element order, empty arrays, arrays of objects, null elements and nested arrays.
    [Test]
    procedure JsonToken_ArrayToken_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        A: JsonArray;
        A2: JsonArray;
    begin
        A.Add(1);
        A.Add(2);
        A2.Add(1);
        A2.Add(2);
        Observer.Observe('built [1,2] vs [1,2]', TokPair(A.AsToken(), A2.AsToken()));
        Observer.Observe('same array token', TokPair(A.AsToken(), A.AsToken()));
        Observer.Observe('read [1,2] vs [1,2]', TokPair(Tok('[1,2]'), Tok('[1,2]')));
        Observer.Observe('read [1,2] vs [2,1]', TokPair(Tok('[1,2]'), Tok('[2,1]')));
        Observer.Observe('read [1,2] vs built [1,2]', TokPair(Tok('[1,2]'), A2.AsToken()));
        Observer.Observe('[] vs []', TokPair(Tok('[]'), Tok('[]')));
        Observer.Observe('[{"a":1}] vs [{"a":1}]', TokPair(Tok('[{"a":1}]'), Tok('[{"a":1}]')));
        Observer.Observe('[{"a":1}] vs [{"a":2}]', TokPair(Tok('[{"a":1}]'), Tok('[{"a":2}]')));
        Observer.Observe('[{"a":1,"b":2}] vs [{"b":2,"a":1}]', TokPair(Tok('[{"a":1,"b":2}]'), Tok('[{"b":2,"a":1}]')));
        Observer.Observe('[null] vs [null]', TokPair(Tok('[null]'), Tok('[null]')));
        Observer.Observe('[[1]] vs [[1]]', TokPair(Tok('[[1]]'), Tok('[[1]]')));
        Observer.Observe('[1] vs [1,1]', TokPair(Tok('[1]'), Tok('[1,1]')));
        Observer.Expect('built [1,2] vs [1,2]', '1');
        Observer.Expect('same array token', '1');
        Observer.Expect('read [1,2] vs [1,2]', '1');
        Observer.Expect('read [1,2] vs [2,1]', '0');
        Observer.Expect('read [1,2] vs built [1,2]', '1');
        Observer.Expect('[] vs []', '1');
        Observer.Expect('[{"a":1}] vs [{"a":1}]', '1');
        Observer.Expect('[{"a":1}] vs [{"a":2}]', '0');
        Observer.Expect('[{"a":1,"b":2}] vs [{"b":2,"a":1}]', '1');
        Observer.Expect('[null] vs [null]', '1');
        Observer.Expect('[[1]] vs [[1]]', '1');
        Observer.Expect('[1] vs [1,1]', '0');
        Observer.Verify();
    end;

    // array tokens: all four searches and Remove for an equal pair, two empty arrays and another element order.
    [Test]
    procedure JsonToken_ArrayToken_Search()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TokSearch(Observer, '[1,2] vs [1,2]', Tok('[1,2]'), Tok('[1,2]'));
        TokSearch(Observer, '[] vs []', Tok('[]'), Tok('[]'));
        TokSearch(Observer, '[1,2] vs [2,1]', Tok('[1,2]'), Tok('[2,1]'));
        Observer.Expect('[1,2] vs [1,2] IndexOf', '1');
        Observer.Expect('[1,2] vs [1,2] Contains', 'Yes');
        Observer.Expect('[1,2] vs [1,2] LastIndexOf', '1');
        Observer.Expect('[1,2] vs [1,2] Remove', 'Yes');
        Observer.Expect('[1,2] vs [1,2] Count after Remove', '0');
        Observer.Expect('[] vs [] IndexOf', '1');
        Observer.Expect('[] vs [] Contains', 'Yes');
        Observer.Expect('[] vs [] LastIndexOf', '1');
        Observer.Expect('[] vs [] Remove', 'Yes');
        Observer.Expect('[] vs [] Count after Remove', '0');
        Observer.Expect('[1,2] vs [2,1] IndexOf', '0');
        Observer.Expect('[1,2] vs [2,1] Contains', 'No');
        Observer.Expect('[1,2] vs [2,1] LastIndexOf', '0');
        Observer.Expect('[1,2] vs [2,1] Remove', 'No');
        Observer.Expect('[1,2] vs [2,1] Count after Remove', '1');
        Observer.Verify();
    end;

    // tokens of different kinds, and an object token read from text against one built with Add.
    [Test]
    procedure JsonToken_KindsAndObject_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        O: JsonObject;
    begin
        O.Add('a', 1);
        Observer.Observe('read {"a":1} vs built {"a":1}', TokPair(Tok('{"a":1}'), O.AsToken()));
        Observer.Observe('read {"a":1} vs read {"a":1}', TokPair(Tok('{"a":1}'), Tok('{"a":1}')));
        Observer.Observe('{} vs {}', TokPair(Tok('{}'), Tok('{}')));
        Observer.Observe('{} vs []', TokPair(Tok('{}'), Tok('[]')));
        Observer.Observe('[] vs null', TokPair(Tok('[]'), Tok('null')));
        Observer.Observe('{} vs null', TokPair(Tok('{}'), Tok('null')));
        Observer.Observe('1 vs [1]', TokPair(Tok('1'), Tok('[1]')));
        Observer.Observe('[1] vs 1', TokPair(Tok('[1]'), Tok('1')));
        Observer.Observe('{"a":1} vs [{"a":1}]', TokPair(Tok('{"a":1}'), Tok('[{"a":1}]')));
        Observer.Expect('read {"a":1} vs built {"a":1}', '1');
        Observer.Expect('read {"a":1} vs read {"a":1}', '1');
        Observer.Expect('{} vs {}', '1');
        Observer.Expect('{} vs []', '0');
        Observer.Expect('[] vs null', '0');
        Observer.Expect('{} vs null', '0');
        Observer.Expect('1 vs [1]', '0');
        Observer.Expect('[1] vs 1', '0');
        Observer.Expect('{"a":1} vs [{"a":1}]', '0');
        Observer.Verify();
    end;

    // List of [JsonArray]: empty arrays, arrays of objects, null elements, nested arrays and number form.
    [Test]
    procedure JsonArray_MoreContent_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        A: JsonArray;
        A2: JsonArray;
    begin
        Observer.Observe('read [] vs []', ArrPair(Arr('[]'), Arr('[]')));
        Observer.Observe('never filled vs never filled', ArrPair(A, A2));
        Observer.Observe('never filled vs read []', ArrPair(A, Arr('[]')));
        Observer.Observe('[{"a":1}] vs [{"a":1}]', ArrPair(Arr('[{"a":1}]'), Arr('[{"a":1}]')));
        Observer.Observe('[{"a":1}] vs [{"a":2}]', ArrPair(Arr('[{"a":1}]'), Arr('[{"a":2}]')));
        Observer.Observe('[{"a":1,"b":2}] vs [{"b":2,"a":1}]', ArrPair(Arr('[{"a":1,"b":2}]'), Arr('[{"b":2,"a":1}]')));
        Observer.Observe('[null] vs [null]', ArrPair(Arr('[null]'), Arr('[null]')));
        Observer.Observe('[[1]] vs [[1]]', ArrPair(Arr('[[1]]'), Arr('[[1]]')));
        Observer.Observe('[1] vs [1.0]', ArrPair(Arr('[1]'), Arr('[1.0]')));
        Observer.Observe('[1] vs ["1"]', ArrPair(Arr('[1]'), Arr('["1"]')));
        Observer.Observe('[] vs [null]', ArrPair(Arr('[]'), Arr('[null]')));
        Observer.Expect('read [] vs []', '1');
        Observer.Expect('never filled vs never filled', '1');
        Observer.Expect('never filled vs read []', '1');
        Observer.Expect('[{"a":1}] vs [{"a":1}]', '1');
        Observer.Expect('[{"a":1}] vs [{"a":2}]', '0');
        Observer.Expect('[{"a":1,"b":2}] vs [{"b":2,"a":1}]', '1');
        Observer.Expect('[null] vs [null]', '1');
        Observer.Expect('[[1]] vs [[1]]', '1');
        Observer.Expect('[1] vs [1.0]', '0');
        Observer.Expect('[1] vs ["1"]', '0');
        Observer.Expect('[] vs [null]', '0');
        Observer.Verify();
    end;

    // List of [JsonArray]: all four searches and Remove for two empty arrays and a differing pair.
    [Test]
    procedure JsonArray_MoreContent_Search()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ArrSearch(Observer, '[] vs []', Arr('[]'), Arr('[]'));
        ArrSearch(Observer, '[{"a":1}] vs [{"a":1}]', Arr('[{"a":1}]'), Arr('[{"a":1}]'));
        ArrSearch(Observer, '[1,2] vs [2,1]', Arr('[1,2]'), Arr('[2,1]'));
        Observer.Expect('[] vs [] IndexOf', '1');
        Observer.Expect('[] vs [] Contains', 'Yes');
        Observer.Expect('[] vs [] LastIndexOf', '1');
        Observer.Expect('[] vs [] Remove', 'Yes');
        Observer.Expect('[] vs [] Count after Remove', '0');
        Observer.Expect('[{"a":1}] vs [{"a":1}] IndexOf', '1');
        Observer.Expect('[{"a":1}] vs [{"a":1}] Contains', 'Yes');
        Observer.Expect('[{"a":1}] vs [{"a":1}] LastIndexOf', '1');
        Observer.Expect('[{"a":1}] vs [{"a":1}] Remove', 'Yes');
        Observer.Expect('[{"a":1}] vs [{"a":1}] Count after Remove', '0');
        Observer.Expect('[1,2] vs [2,1] IndexOf', '0');
        Observer.Expect('[1,2] vs [2,1] Contains', 'No');
        Observer.Expect('[1,2] vs [2,1] LastIndexOf', '0');
        Observer.Expect('[1,2] vs [2,1] Remove', 'No');
        Observer.Expect('[1,2] vs [2,1] Count after Remove', '1');
        Observer.Verify();
    end;

    // List of [JsonValue]: null, a value never set, text, booleans and empty text.
    [Test]
    procedure JsonValue_MoreContent_IndexOf()
    var
        Observer: Codeunit "Probe Observer";
        V: JsonValue;
        V2: JsonValue;
        N: JsonValue;
        N2: JsonValue;
    begin
        Observer.Observe('never set vs never set', ValPair(V, V2));
        Observer.Observe('never set IsNull', Format(V.IsNull()));
        N.SetValueToNull();
        N2.SetValueToNull();
        Observer.Observe('null vs null', ValPair(N, N2));
        Observer.Observe('same null', ValPair(N, N));
        Observer.Observe('never set vs null', ValPair(V, N));
        Observer.Observe('read null vs SetValueToNull', ValPair(Val('null'), N));
        Observer.Observe('"x" vs "x"', ValPair(Val('"x"'), Val('"x"')));
        Observer.Observe('"" vs ""', ValPair(Val('""'), Val('""')));
        Observer.Observe('"" vs null', ValPair(Val('""'), N));
        Observer.Observe('true vs true', ValPair(Val('true'), Val('true')));
        Observer.Observe('false vs 0', ValPair(Val('false'), Val('0')));
        Observer.Expect('never set vs never set', '1');
        Observer.Expect('never set IsNull', 'Yes');
        Observer.Expect('null vs null', '1');
        Observer.Expect('same null', '1');
        Observer.Expect('never set vs null', '1');
        Observer.Expect('read null vs SetValueToNull', '1');
        Observer.Expect('"x" vs "x"', '1');
        Observer.Expect('"" vs ""', '1');
        Observer.Expect('"" vs null', '0');
        Observer.Expect('true vs true', '1');
        Observer.Expect('false vs 0', '0');
        Observer.Verify();
    end;

    // List of [JsonValue]: all four searches and Remove for two null values and a differing pair.
    [Test]
    procedure JsonValue_MoreContent_Search()
    var
        Observer: Codeunit "Probe Observer";
        N: JsonValue;
        N2: JsonValue;
    begin
        N.SetValueToNull();
        N2.SetValueToNull();
        ValSearch(Observer, 'null vs null', N, N2);
        ValSearch(Observer, '"x" vs "x"', Val('"x"'), Val('"x"'));
        ValSearch(Observer, '1 vs 1.0', Val('1'), Val('1.0'));
        Observer.Expect('null vs null IndexOf', '1');
        Observer.Expect('null vs null Contains', 'Yes');
        Observer.Expect('null vs null LastIndexOf', '1');
        Observer.Expect('null vs null Remove', 'Yes');
        Observer.Expect('null vs null Count after Remove', '0');
        Observer.Expect('"x" vs "x" IndexOf', '1');
        Observer.Expect('"x" vs "x" Contains', 'Yes');
        Observer.Expect('"x" vs "x" LastIndexOf', '1');
        Observer.Expect('"x" vs "x" Remove', 'Yes');
        Observer.Expect('"x" vs "x" Count after Remove', '0');
        Observer.Expect('1 vs 1.0 IndexOf', '0');
        Observer.Expect('1 vs 1.0 Contains', 'No');
        Observer.Expect('1 vs 1.0 LastIndexOf', '0');
        Observer.Expect('1 vs 1.0 Remove', 'No');
        Observer.Expect('1 vs 1.0 Count after Remove', '1');
        Observer.Verify();
    end;

    // List of [JsonObject]: all four searches and Remove for pairs whose content differs.
    [Test]
    procedure JsonObject_ContentDiffers_Search()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObjSearch(Observer, '1 vs 1.0', Tok('{"a":1}').AsObject(), Tok('{"a":1.0}').AsObject());
        ObjSearch(Observer, 'null vs missing', Tok('{"a":null}').AsObject(), Tok('{}').AsObject());
        Observer.Expect('1 vs 1.0 IndexOf', '0');
        Observer.Expect('1 vs 1.0 Contains', 'No');
        Observer.Expect('1 vs 1.0 LastIndexOf', '0');
        Observer.Expect('1 vs 1.0 Remove', 'No');
        Observer.Expect('1 vs 1.0 Count after Remove', '1');
        Observer.Expect('null vs missing IndexOf', '0');
        Observer.Expect('null vs missing Contains', 'No');
        Observer.Expect('null vs missing LastIndexOf', '0');
        Observer.Expect('null vs missing Remove', 'No');
        Observer.Expect('null vs missing Count after Remove', '1');
        Observer.Verify();
    end;

    // tokens read from text: each content against every other one; a fact lists the contents that find the stored one.
    [Test]
    procedure JsonToken_EveryPairOfContents_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('1');
        Contents.Add('2');
        Contents.Add('0');
        Contents.Add('100');
        Contents.Add('1e2');
        Contents.Add('1.0');
        Contents.Add('1.5');
        Contents.Add('1.50');
        Contents.Add('-0.0');
        Contents.Add('9223372036854775808');
        Contents.Add('"1"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('"x "');
        Contents.Add('"\u0078"');
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('null');
        Contents.Add('"2024-01-31"');
        Contents.Add('"2024-01-31T10:00:00Z"');
        Contents.Add('"2024-01-31T10:00:00+00:00"');
        Contents.Add('"2024-01-31T10:00:00.000Z"');
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[2,1]');
        Contents.Add('[1.5]');
        Contents.Add('[null]');
        Contents.Add('[false]');
        Contents.Add('["1"]');
        Contents.Add('[[1]]');
        Contents.Add('[{"a":1}]');
        Contents.Add('{}');
        Contents.Add('{"a":1}');
        Contents.Add('{"a":2}');
        Contents.Add('{"a":1.0}');
        Contents.Add('{"a":1.5}');
        Contents.Add('{"a":false}');
        Contents.Add('{"a":null}');
        Contents.Add('{"A":1}');
        Contents.Add('{"b":1}');
        Contents.Add('{"a":1.5,"b":1}');
        Contents.Add('{"b":1,"a":1.5}');
        Contents.Add('{"a":1,"a":2}');
        Contents.Add('{"a":[1]}');
        Contents.Add('{"a":[1.5]}');
        Contents.Add('{"a":{"b":1}}');
        Contents.Add('{"a":{"b":1.5}}');
        Observer.Observe('1', TokHits(Contents, '1', '', ''));
        Observer.Observe('2', TokHits(Contents, '2', '', ''));
        Observer.Observe('0', TokHits(Contents, '0', '', ''));
        Observer.Observe('100', TokHits(Contents, '100', '', ''));
        Observer.Observe('1e2', TokHits(Contents, '1e2', '', ''));
        Observer.Observe('1.0', TokHits(Contents, '1.0', '', ''));
        Observer.Observe('1.5', TokHits(Contents, '1.5', '', ''));
        Observer.Observe('1.50', TokHits(Contents, '1.50', '', ''));
        Observer.Observe('-0.0', TokHits(Contents, '-0.0', '', ''));
        Observer.Observe('9223372036854775808', TokHits(Contents, '9223372036854775808', '', ''));
        Observer.Observe('"1"', TokHits(Contents, '"1"', '', ''));
        Observer.Observe('""', TokHits(Contents, '""', '', ''));
        Observer.Observe('"x"', TokHits(Contents, '"x"', '', ''));
        Observer.Observe('"X"', TokHits(Contents, '"X"', '', ''));
        Observer.Observe('"x "', TokHits(Contents, '"x "', '', ''));
        Observer.Observe('"\u0078"', TokHits(Contents, '"\u0078"', '', ''));
        Observer.Observe('true', TokHits(Contents, 'true', '', ''));
        Observer.Observe('false', TokHits(Contents, 'false', '', ''));
        Observer.Observe('null', TokHits(Contents, 'null', '', ''));
        Observer.Observe('"2024-01-31"', TokHits(Contents, '"2024-01-31"', '', ''));
        Observer.Observe('"2024-01-31T10:00:00Z"', TokHits(Contents, '"2024-01-31T10:00:00Z"', '', ''));
        Observer.Observe('"2024-01-31T10:00:00+00:00"', TokHits(Contents, '"2024-01-31T10:00:00+00:00"', '', ''));
        Observer.Observe('"2024-01-31T10:00:00.000Z"', TokHits(Contents, '"2024-01-31T10:00:00.000Z"', '', ''));
        Observer.Observe('[]', TokHits(Contents, '[]', '', ''));
        Observer.Observe('[1]', TokHits(Contents, '[1]', '', ''));
        Observer.Observe('[1,1]', TokHits(Contents, '[1,1]', '', ''));
        Observer.Observe('[1,2]', TokHits(Contents, '[1,2]', '', ''));
        Observer.Observe('[2,1]', TokHits(Contents, '[2,1]', '', ''));
        Observer.Observe('[1.5]', TokHits(Contents, '[1.5]', '', ''));
        Observer.Observe('[null]', TokHits(Contents, '[null]', '', ''));
        Observer.Observe('[false]', TokHits(Contents, '[false]', '', ''));
        Observer.Observe('["1"]', TokHits(Contents, '["1"]', '', ''));
        Observer.Observe('[[1]]', TokHits(Contents, '[[1]]', '', ''));
        Observer.Observe('[{"a":1}]', TokHits(Contents, '[{"a":1}]', '', ''));
        Observer.Observe('{}', TokHits(Contents, '{}', '', ''));
        Observer.Observe('{"a":1}', TokHits(Contents, '{"a":1}', '', ''));
        Observer.Observe('{"a":2}', TokHits(Contents, '{"a":2}', '', ''));
        Observer.Observe('{"a":1.0}', TokHits(Contents, '{"a":1.0}', '', ''));
        Observer.Observe('{"a":1.5}', TokHits(Contents, '{"a":1.5}', '', ''));
        Observer.Observe('{"a":false}', TokHits(Contents, '{"a":false}', '', ''));
        Observer.Observe('{"a":null}', TokHits(Contents, '{"a":null}', '', ''));
        Observer.Observe('{"A":1}', TokHits(Contents, '{"A":1}', '', ''));
        Observer.Observe('{"b":1}', TokHits(Contents, '{"b":1}', '', ''));
        Observer.Observe('{"a":1.5,"b":1}', TokHits(Contents, '{"a":1.5,"b":1}', '', ''));
        Observer.Observe('{"b":1,"a":1.5}', TokHits(Contents, '{"b":1,"a":1.5}', '', ''));
        Observer.Observe('{"a":1,"a":2}', TokHits(Contents, '{"a":1,"a":2}', '', ''));
        Observer.Observe('{"a":[1]}', TokHits(Contents, '{"a":[1]}', '', ''));
        Observer.Observe('{"a":[1.5]}', TokHits(Contents, '{"a":[1.5]}', '', ''));
        Observer.Observe('{"a":{"b":1}}', TokHits(Contents, '{"a":{"b":1}}', '', ''));
        Observer.Observe('{"a":{"b":1.5}}', TokHits(Contents, '{"a":{"b":1.5}}', '', ''));
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('0', '0');
        Observer.Expect('100', '100');
        Observer.Expect('1e2', '1e2');
        Observer.Expect('1.0', '1.0');
        Observer.Expect('1.5', '1.5 | 1.50');
        Observer.Expect('1.50', '1.5 | 1.50');
        Observer.Expect('-0.0', '-0.0');
        Observer.Expect('9223372036854775808', '9223372036854775808');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x" | "\u0078"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('"x "', '"x "');
        Observer.Expect('"\u0078"', '"x" | "\u0078"');
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('null', 'null');
        Observer.Expect('"2024-01-31"', '"2024-01-31"');
        Observer.Expect('"2024-01-31T10:00:00Z"', '"2024-01-31T10:00:00Z"');
        Observer.Expect('"2024-01-31T10:00:00+00:00"', '"2024-01-31T10:00:00+00:00"');
        Observer.Expect('"2024-01-31T10:00:00.000Z"', '"2024-01-31T10:00:00.000Z"');
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[2,1]', '[2,1]');
        Observer.Expect('[1.5]', '[1.5]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[false]', '[false]');
        Observer.Expect('["1"]', '["1"]');
        Observer.Expect('[[1]]', '[[1]]');
        Observer.Expect('[{"a":1}]', '[{"a":1}]');
        Observer.Expect('{}', '{}');
        Observer.Expect('{"a":1}', '{"a":1}');
        Observer.Expect('{"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":1.0}', '{"a":1.0}');
        Observer.Expect('{"a":1.5}', '{"a":1.5}');
        Observer.Expect('{"a":false}', '{"a":false}');
        Observer.Expect('{"a":null}', '{"a":null}');
        Observer.Expect('{"A":1}', '{"A":1}');
        Observer.Expect('{"b":1}', '{"b":1}');
        Observer.Expect('{"a":1.5,"b":1}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"b":1,"a":1.5}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"a":1,"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":[1]}', '{"a":[1]}');
        Observer.Expect('{"a":[1.5]}', '{"a":[1.5]}');
        Observer.Expect('{"a":{"b":1}}', '{"a":{"b":1}}');
        Observer.Expect('{"a":{"b":1.5}}', '{"a":{"b":1.5}}');
        Observer.Verify();
    end;

    // the same for the values of these tokens in a List of [JsonValue].
    [Test]
    procedure JsonValue_EveryPairOfContents_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('1');
        Contents.Add('2');
        Contents.Add('0');
        Contents.Add('100');
        Contents.Add('1e2');
        Contents.Add('1.0');
        Contents.Add('1.5');
        Contents.Add('1.50');
        Contents.Add('-0.0');
        Contents.Add('9223372036854775808');
        Contents.Add('"1"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('"x "');
        Contents.Add('"\u0078"');
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('null');
        Contents.Add('"2024-01-31"');
        Contents.Add('"2024-01-31T10:00:00Z"');
        Contents.Add('"2024-01-31T10:00:00+00:00"');
        Contents.Add('"2024-01-31T10:00:00.000Z"');
        Observer.Observe('1', ValHits(Contents, '1'));
        Observer.Observe('2', ValHits(Contents, '2'));
        Observer.Observe('0', ValHits(Contents, '0'));
        Observer.Observe('100', ValHits(Contents, '100'));
        Observer.Observe('1e2', ValHits(Contents, '1e2'));
        Observer.Observe('1.0', ValHits(Contents, '1.0'));
        Observer.Observe('1.5', ValHits(Contents, '1.5'));
        Observer.Observe('1.50', ValHits(Contents, '1.50'));
        Observer.Observe('-0.0', ValHits(Contents, '-0.0'));
        Observer.Observe('9223372036854775808', ValHits(Contents, '9223372036854775808'));
        Observer.Observe('"1"', ValHits(Contents, '"1"'));
        Observer.Observe('""', ValHits(Contents, '""'));
        Observer.Observe('"x"', ValHits(Contents, '"x"'));
        Observer.Observe('"X"', ValHits(Contents, '"X"'));
        Observer.Observe('"x "', ValHits(Contents, '"x "'));
        Observer.Observe('"\u0078"', ValHits(Contents, '"\u0078"'));
        Observer.Observe('true', ValHits(Contents, 'true'));
        Observer.Observe('false', ValHits(Contents, 'false'));
        Observer.Observe('null', ValHits(Contents, 'null'));
        Observer.Observe('"2024-01-31"', ValHits(Contents, '"2024-01-31"'));
        Observer.Observe('"2024-01-31T10:00:00Z"', ValHits(Contents, '"2024-01-31T10:00:00Z"'));
        Observer.Observe('"2024-01-31T10:00:00+00:00"', ValHits(Contents, '"2024-01-31T10:00:00+00:00"'));
        Observer.Observe('"2024-01-31T10:00:00.000Z"', ValHits(Contents, '"2024-01-31T10:00:00.000Z"'));
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('0', '0');
        Observer.Expect('100', '100');
        Observer.Expect('1e2', '1e2');
        Observer.Expect('1.0', '1.0');
        Observer.Expect('1.5', '1.5 | 1.50');
        Observer.Expect('1.50', '1.5 | 1.50');
        Observer.Expect('-0.0', '-0.0');
        Observer.Expect('9223372036854775808', '9223372036854775808');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x" | "\u0078"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('"x "', '"x "');
        Observer.Expect('"\u0078"', '"x" | "\u0078"');
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('null', 'null');
        Observer.Expect('"2024-01-31"', '"2024-01-31"');
        Observer.Expect('"2024-01-31T10:00:00Z"', '"2024-01-31T10:00:00Z"');
        Observer.Expect('"2024-01-31T10:00:00+00:00"', '"2024-01-31T10:00:00+00:00"');
        Observer.Expect('"2024-01-31T10:00:00.000Z"', '"2024-01-31T10:00:00.000Z"');
        Observer.Verify();
    end;

    // the same for a List of [JsonArray], read with JsonArray.ReadFrom.
    [Test]
    procedure JsonArray_EveryPairOfContents_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[2,1]');
        Contents.Add('[1.5]');
        Contents.Add('[null]');
        Contents.Add('[false]');
        Contents.Add('["1"]');
        Contents.Add('[[1]]');
        Contents.Add('[{"a":1}]');
        Observer.Observe('[]', ArrHits(Contents, '[]'));
        Observer.Observe('[1]', ArrHits(Contents, '[1]'));
        Observer.Observe('[1,1]', ArrHits(Contents, '[1,1]'));
        Observer.Observe('[1,2]', ArrHits(Contents, '[1,2]'));
        Observer.Observe('[2,1]', ArrHits(Contents, '[2,1]'));
        Observer.Observe('[1.5]', ArrHits(Contents, '[1.5]'));
        Observer.Observe('[null]', ArrHits(Contents, '[null]'));
        Observer.Observe('[false]', ArrHits(Contents, '[false]'));
        Observer.Observe('["1"]', ArrHits(Contents, '["1"]'));
        Observer.Observe('[[1]]', ArrHits(Contents, '[[1]]'));
        Observer.Observe('[{"a":1}]', ArrHits(Contents, '[{"a":1}]'));
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[2,1]', '[2,1]');
        Observer.Expect('[1.5]', '[1.5]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[false]', '[false]');
        Observer.Expect('["1"]', '["1"]');
        Observer.Expect('[[1]]', '[[1]]');
        Observer.Expect('[{"a":1}]', '[{"a":1}]');
        Observer.Verify();
    end;

    // the same for a List of [JsonObject], read with JsonObject.ReadFrom.
    [Test]
    procedure JsonObject_EveryPairOfContents_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('{}');
        Contents.Add('{"a":1}');
        Contents.Add('{"a":2}');
        Contents.Add('{"a":1.0}');
        Contents.Add('{"a":1.5}');
        Contents.Add('{"a":false}');
        Contents.Add('{"a":null}');
        Contents.Add('{"A":1}');
        Contents.Add('{"b":1}');
        Contents.Add('{"a":1.5,"b":1}');
        Contents.Add('{"b":1,"a":1.5}');
        Contents.Add('{"a":1,"a":2}');
        Contents.Add('{"a":[1]}');
        Contents.Add('{"a":[1.5]}');
        Contents.Add('{"a":{"b":1}}');
        Contents.Add('{"a":{"b":1.5}}');
        Observer.Observe('{}', ObjHits(Contents, '{}'));
        Observer.Observe('{"a":1}', ObjHits(Contents, '{"a":1}'));
        Observer.Observe('{"a":2}', ObjHits(Contents, '{"a":2}'));
        Observer.Observe('{"a":1.0}', ObjHits(Contents, '{"a":1.0}'));
        Observer.Observe('{"a":1.5}', ObjHits(Contents, '{"a":1.5}'));
        Observer.Observe('{"a":false}', ObjHits(Contents, '{"a":false}'));
        Observer.Observe('{"a":null}', ObjHits(Contents, '{"a":null}'));
        Observer.Observe('{"A":1}', ObjHits(Contents, '{"A":1}'));
        Observer.Observe('{"b":1}', ObjHits(Contents, '{"b":1}'));
        Observer.Observe('{"a":1.5,"b":1}', ObjHits(Contents, '{"a":1.5,"b":1}'));
        Observer.Observe('{"b":1,"a":1.5}', ObjHits(Contents, '{"b":1,"a":1.5}'));
        Observer.Observe('{"a":1,"a":2}', ObjHits(Contents, '{"a":1,"a":2}'));
        Observer.Observe('{"a":[1]}', ObjHits(Contents, '{"a":[1]}'));
        Observer.Observe('{"a":[1.5]}', ObjHits(Contents, '{"a":[1.5]}'));
        Observer.Observe('{"a":{"b":1}}', ObjHits(Contents, '{"a":{"b":1}}'));
        Observer.Observe('{"a":{"b":1.5}}', ObjHits(Contents, '{"a":{"b":1.5}}'));
        Observer.Expect('{}', '{}');
        Observer.Expect('{"a":1}', '{"a":1}');
        Observer.Expect('{"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":1.0}', '{"a":1.0}');
        Observer.Expect('{"a":1.5}', '{"a":1.5}');
        Observer.Expect('{"a":false}', '{"a":false}');
        Observer.Expect('{"a":null}', '{"a":null}');
        Observer.Expect('{"A":1}', '{"A":1}');
        Observer.Expect('{"b":1}', '{"b":1}');
        Observer.Expect('{"a":1.5,"b":1}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"b":1,"a":1.5}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"a":1,"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":[1]}', '{"a":[1]}');
        Observer.Expect('{"a":[1.5]}', '{"a":[1.5]}');
        Observer.Expect('{"a":{"b":1}}', '{"a":{"b":1}}');
        Observer.Expect('{"a":{"b":1.5}}', '{"a":{"b":1.5}}');
        Observer.Verify();
    end;

    // the same contents as the member of an object.
    [Test]
    procedure JsonToken_EveryPairOfMembers_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('1');
        Contents.Add('2');
        Contents.Add('0');
        Contents.Add('100');
        Contents.Add('1e2');
        Contents.Add('1.0');
        Contents.Add('1.5');
        Contents.Add('1.50');
        Contents.Add('-0.0');
        Contents.Add('9223372036854775808');
        Contents.Add('"1"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('"x "');
        Contents.Add('"\u0078"');
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('null');
        Contents.Add('"2024-01-31"');
        Contents.Add('"2024-01-31T10:00:00Z"');
        Contents.Add('"2024-01-31T10:00:00+00:00"');
        Contents.Add('"2024-01-31T10:00:00.000Z"');
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[2,1]');
        Contents.Add('[1.5]');
        Contents.Add('[null]');
        Contents.Add('[false]');
        Contents.Add('["1"]');
        Contents.Add('[[1]]');
        Contents.Add('[{"a":1}]');
        Contents.Add('{}');
        Contents.Add('{"a":1}');
        Contents.Add('{"a":2}');
        Contents.Add('{"a":1.0}');
        Contents.Add('{"a":1.5}');
        Contents.Add('{"a":false}');
        Contents.Add('{"a":null}');
        Contents.Add('{"A":1}');
        Contents.Add('{"b":1}');
        Contents.Add('{"a":1.5,"b":1}');
        Contents.Add('{"b":1,"a":1.5}');
        Contents.Add('{"a":1,"a":2}');
        Contents.Add('{"a":[1]}');
        Contents.Add('{"a":[1.5]}');
        Contents.Add('{"a":{"b":1}}');
        Contents.Add('{"a":{"b":1.5}}');
        Observer.Observe('1', TokHits(Contents, '1', '{"n":', '}'));
        Observer.Observe('2', TokHits(Contents, '2', '{"n":', '}'));
        Observer.Observe('0', TokHits(Contents, '0', '{"n":', '}'));
        Observer.Observe('100', TokHits(Contents, '100', '{"n":', '}'));
        Observer.Observe('1e2', TokHits(Contents, '1e2', '{"n":', '}'));
        Observer.Observe('1.0', TokHits(Contents, '1.0', '{"n":', '}'));
        Observer.Observe('1.5', TokHits(Contents, '1.5', '{"n":', '}'));
        Observer.Observe('1.50', TokHits(Contents, '1.50', '{"n":', '}'));
        Observer.Observe('-0.0', TokHits(Contents, '-0.0', '{"n":', '}'));
        Observer.Observe('9223372036854775808', TokHits(Contents, '9223372036854775808', '{"n":', '}'));
        Observer.Observe('"1"', TokHits(Contents, '"1"', '{"n":', '}'));
        Observer.Observe('""', TokHits(Contents, '""', '{"n":', '}'));
        Observer.Observe('"x"', TokHits(Contents, '"x"', '{"n":', '}'));
        Observer.Observe('"X"', TokHits(Contents, '"X"', '{"n":', '}'));
        Observer.Observe('"x "', TokHits(Contents, '"x "', '{"n":', '}'));
        Observer.Observe('"\u0078"', TokHits(Contents, '"\u0078"', '{"n":', '}'));
        Observer.Observe('true', TokHits(Contents, 'true', '{"n":', '}'));
        Observer.Observe('false', TokHits(Contents, 'false', '{"n":', '}'));
        Observer.Observe('null', TokHits(Contents, 'null', '{"n":', '}'));
        Observer.Observe('"2024-01-31"', TokHits(Contents, '"2024-01-31"', '{"n":', '}'));
        Observer.Observe('"2024-01-31T10:00:00Z"', TokHits(Contents, '"2024-01-31T10:00:00Z"', '{"n":', '}'));
        Observer.Observe('"2024-01-31T10:00:00+00:00"', TokHits(Contents, '"2024-01-31T10:00:00+00:00"', '{"n":', '}'));
        Observer.Observe('"2024-01-31T10:00:00.000Z"', TokHits(Contents, '"2024-01-31T10:00:00.000Z"', '{"n":', '}'));
        Observer.Observe('[]', TokHits(Contents, '[]', '{"n":', '}'));
        Observer.Observe('[1]', TokHits(Contents, '[1]', '{"n":', '}'));
        Observer.Observe('[1,1]', TokHits(Contents, '[1,1]', '{"n":', '}'));
        Observer.Observe('[1,2]', TokHits(Contents, '[1,2]', '{"n":', '}'));
        Observer.Observe('[2,1]', TokHits(Contents, '[2,1]', '{"n":', '}'));
        Observer.Observe('[1.5]', TokHits(Contents, '[1.5]', '{"n":', '}'));
        Observer.Observe('[null]', TokHits(Contents, '[null]', '{"n":', '}'));
        Observer.Observe('[false]', TokHits(Contents, '[false]', '{"n":', '}'));
        Observer.Observe('["1"]', TokHits(Contents, '["1"]', '{"n":', '}'));
        Observer.Observe('[[1]]', TokHits(Contents, '[[1]]', '{"n":', '}'));
        Observer.Observe('[{"a":1}]', TokHits(Contents, '[{"a":1}]', '{"n":', '}'));
        Observer.Observe('{}', TokHits(Contents, '{}', '{"n":', '}'));
        Observer.Observe('{"a":1}', TokHits(Contents, '{"a":1}', '{"n":', '}'));
        Observer.Observe('{"a":2}', TokHits(Contents, '{"a":2}', '{"n":', '}'));
        Observer.Observe('{"a":1.0}', TokHits(Contents, '{"a":1.0}', '{"n":', '}'));
        Observer.Observe('{"a":1.5}', TokHits(Contents, '{"a":1.5}', '{"n":', '}'));
        Observer.Observe('{"a":false}', TokHits(Contents, '{"a":false}', '{"n":', '}'));
        Observer.Observe('{"a":null}', TokHits(Contents, '{"a":null}', '{"n":', '}'));
        Observer.Observe('{"A":1}', TokHits(Contents, '{"A":1}', '{"n":', '}'));
        Observer.Observe('{"b":1}', TokHits(Contents, '{"b":1}', '{"n":', '}'));
        Observer.Observe('{"a":1.5,"b":1}', TokHits(Contents, '{"a":1.5,"b":1}', '{"n":', '}'));
        Observer.Observe('{"b":1,"a":1.5}', TokHits(Contents, '{"b":1,"a":1.5}', '{"n":', '}'));
        Observer.Observe('{"a":1,"a":2}', TokHits(Contents, '{"a":1,"a":2}', '{"n":', '}'));
        Observer.Observe('{"a":[1]}', TokHits(Contents, '{"a":[1]}', '{"n":', '}'));
        Observer.Observe('{"a":[1.5]}', TokHits(Contents, '{"a":[1.5]}', '{"n":', '}'));
        Observer.Observe('{"a":{"b":1}}', TokHits(Contents, '{"a":{"b":1}}', '{"n":', '}'));
        Observer.Observe('{"a":{"b":1.5}}', TokHits(Contents, '{"a":{"b":1.5}}', '{"n":', '}'));
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('0', '0');
        Observer.Expect('100', '100');
        Observer.Expect('1e2', '1e2');
        Observer.Expect('1.0', '1.0');
        Observer.Expect('1.5', '1.5 | 1.50');
        Observer.Expect('1.50', '1.5 | 1.50');
        Observer.Expect('-0.0', '-0.0');
        Observer.Expect('9223372036854775808', '9223372036854775808');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x" | "\u0078"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('"x "', '"x "');
        Observer.Expect('"\u0078"', '"x" | "\u0078"');
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('null', 'null');
        Observer.Expect('"2024-01-31"', '"2024-01-31"');
        Observer.Expect('"2024-01-31T10:00:00Z"', '"2024-01-31T10:00:00Z"');
        Observer.Expect('"2024-01-31T10:00:00+00:00"', '"2024-01-31T10:00:00+00:00"');
        Observer.Expect('"2024-01-31T10:00:00.000Z"', '"2024-01-31T10:00:00.000Z"');
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[2,1]', '[2,1]');
        Observer.Expect('[1.5]', '[1.5]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[false]', '[false]');
        Observer.Expect('["1"]', '["1"]');
        Observer.Expect('[[1]]', '[[1]]');
        Observer.Expect('[{"a":1}]', '[{"a":1}]');
        Observer.Expect('{}', '{}');
        Observer.Expect('{"a":1}', '{"a":1}');
        Observer.Expect('{"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":1.0}', '{"a":1.0}');
        Observer.Expect('{"a":1.5}', '{"a":1.5}');
        Observer.Expect('{"a":false}', '{"a":false}');
        Observer.Expect('{"a":null}', '{"a":null}');
        Observer.Expect('{"A":1}', '{"A":1}');
        Observer.Expect('{"b":1}', '{"b":1}');
        Observer.Expect('{"a":1.5,"b":1}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"b":1,"a":1.5}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"a":1,"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":[1]}', '{"a":[1]}');
        Observer.Expect('{"a":[1.5]}', '{"a":[1.5]}');
        Observer.Expect('{"a":{"b":1}}', '{"a":{"b":1}}');
        Observer.Expect('{"a":{"b":1.5}}', '{"a":{"b":1.5}}');
        Observer.Verify();
    end;

    // the same contents as the second element of an array.
    [Test]
    procedure JsonToken_EveryPairOfElements_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('1');
        Contents.Add('2');
        Contents.Add('0');
        Contents.Add('100');
        Contents.Add('1e2');
        Contents.Add('1.0');
        Contents.Add('1.5');
        Contents.Add('1.50');
        Contents.Add('-0.0');
        Contents.Add('9223372036854775808');
        Contents.Add('"1"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('"x "');
        Contents.Add('"\u0078"');
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('null');
        Contents.Add('"2024-01-31"');
        Contents.Add('"2024-01-31T10:00:00Z"');
        Contents.Add('"2024-01-31T10:00:00+00:00"');
        Contents.Add('"2024-01-31T10:00:00.000Z"');
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[2,1]');
        Contents.Add('[1.5]');
        Contents.Add('[null]');
        Contents.Add('[false]');
        Contents.Add('["1"]');
        Contents.Add('[[1]]');
        Contents.Add('[{"a":1}]');
        Contents.Add('{}');
        Contents.Add('{"a":1}');
        Contents.Add('{"a":2}');
        Contents.Add('{"a":1.0}');
        Contents.Add('{"a":1.5}');
        Contents.Add('{"a":false}');
        Contents.Add('{"a":null}');
        Contents.Add('{"A":1}');
        Contents.Add('{"b":1}');
        Contents.Add('{"a":1.5,"b":1}');
        Contents.Add('{"b":1,"a":1.5}');
        Contents.Add('{"a":1,"a":2}');
        Contents.Add('{"a":[1]}');
        Contents.Add('{"a":[1.5]}');
        Contents.Add('{"a":{"b":1}}');
        Contents.Add('{"a":{"b":1.5}}');
        Observer.Observe('1', TokHits(Contents, '1', '[1,', ']'));
        Observer.Observe('2', TokHits(Contents, '2', '[1,', ']'));
        Observer.Observe('0', TokHits(Contents, '0', '[1,', ']'));
        Observer.Observe('100', TokHits(Contents, '100', '[1,', ']'));
        Observer.Observe('1e2', TokHits(Contents, '1e2', '[1,', ']'));
        Observer.Observe('1.0', TokHits(Contents, '1.0', '[1,', ']'));
        Observer.Observe('1.5', TokHits(Contents, '1.5', '[1,', ']'));
        Observer.Observe('1.50', TokHits(Contents, '1.50', '[1,', ']'));
        Observer.Observe('-0.0', TokHits(Contents, '-0.0', '[1,', ']'));
        Observer.Observe('9223372036854775808', TokHits(Contents, '9223372036854775808', '[1,', ']'));
        Observer.Observe('"1"', TokHits(Contents, '"1"', '[1,', ']'));
        Observer.Observe('""', TokHits(Contents, '""', '[1,', ']'));
        Observer.Observe('"x"', TokHits(Contents, '"x"', '[1,', ']'));
        Observer.Observe('"X"', TokHits(Contents, '"X"', '[1,', ']'));
        Observer.Observe('"x "', TokHits(Contents, '"x "', '[1,', ']'));
        Observer.Observe('"\u0078"', TokHits(Contents, '"\u0078"', '[1,', ']'));
        Observer.Observe('true', TokHits(Contents, 'true', '[1,', ']'));
        Observer.Observe('false', TokHits(Contents, 'false', '[1,', ']'));
        Observer.Observe('null', TokHits(Contents, 'null', '[1,', ']'));
        Observer.Observe('"2024-01-31"', TokHits(Contents, '"2024-01-31"', '[1,', ']'));
        Observer.Observe('"2024-01-31T10:00:00Z"', TokHits(Contents, '"2024-01-31T10:00:00Z"', '[1,', ']'));
        Observer.Observe('"2024-01-31T10:00:00+00:00"', TokHits(Contents, '"2024-01-31T10:00:00+00:00"', '[1,', ']'));
        Observer.Observe('"2024-01-31T10:00:00.000Z"', TokHits(Contents, '"2024-01-31T10:00:00.000Z"', '[1,', ']'));
        Observer.Observe('[]', TokHits(Contents, '[]', '[1,', ']'));
        Observer.Observe('[1]', TokHits(Contents, '[1]', '[1,', ']'));
        Observer.Observe('[1,1]', TokHits(Contents, '[1,1]', '[1,', ']'));
        Observer.Observe('[1,2]', TokHits(Contents, '[1,2]', '[1,', ']'));
        Observer.Observe('[2,1]', TokHits(Contents, '[2,1]', '[1,', ']'));
        Observer.Observe('[1.5]', TokHits(Contents, '[1.5]', '[1,', ']'));
        Observer.Observe('[null]', TokHits(Contents, '[null]', '[1,', ']'));
        Observer.Observe('[false]', TokHits(Contents, '[false]', '[1,', ']'));
        Observer.Observe('["1"]', TokHits(Contents, '["1"]', '[1,', ']'));
        Observer.Observe('[[1]]', TokHits(Contents, '[[1]]', '[1,', ']'));
        Observer.Observe('[{"a":1}]', TokHits(Contents, '[{"a":1}]', '[1,', ']'));
        Observer.Observe('{}', TokHits(Contents, '{}', '[1,', ']'));
        Observer.Observe('{"a":1}', TokHits(Contents, '{"a":1}', '[1,', ']'));
        Observer.Observe('{"a":2}', TokHits(Contents, '{"a":2}', '[1,', ']'));
        Observer.Observe('{"a":1.0}', TokHits(Contents, '{"a":1.0}', '[1,', ']'));
        Observer.Observe('{"a":1.5}', TokHits(Contents, '{"a":1.5}', '[1,', ']'));
        Observer.Observe('{"a":false}', TokHits(Contents, '{"a":false}', '[1,', ']'));
        Observer.Observe('{"a":null}', TokHits(Contents, '{"a":null}', '[1,', ']'));
        Observer.Observe('{"A":1}', TokHits(Contents, '{"A":1}', '[1,', ']'));
        Observer.Observe('{"b":1}', TokHits(Contents, '{"b":1}', '[1,', ']'));
        Observer.Observe('{"a":1.5,"b":1}', TokHits(Contents, '{"a":1.5,"b":1}', '[1,', ']'));
        Observer.Observe('{"b":1,"a":1.5}', TokHits(Contents, '{"b":1,"a":1.5}', '[1,', ']'));
        Observer.Observe('{"a":1,"a":2}', TokHits(Contents, '{"a":1,"a":2}', '[1,', ']'));
        Observer.Observe('{"a":[1]}', TokHits(Contents, '{"a":[1]}', '[1,', ']'));
        Observer.Observe('{"a":[1.5]}', TokHits(Contents, '{"a":[1.5]}', '[1,', ']'));
        Observer.Observe('{"a":{"b":1}}', TokHits(Contents, '{"a":{"b":1}}', '[1,', ']'));
        Observer.Observe('{"a":{"b":1.5}}', TokHits(Contents, '{"a":{"b":1.5}}', '[1,', ']'));
        Observer.Expect('1', '1');
        Observer.Expect('2', '2');
        Observer.Expect('0', '0');
        Observer.Expect('100', '100');
        Observer.Expect('1e2', '1e2');
        Observer.Expect('1.0', '1.0');
        Observer.Expect('1.5', '1.5 | 1.50');
        Observer.Expect('1.50', '1.5 | 1.50');
        Observer.Expect('-0.0', '-0.0');
        Observer.Expect('9223372036854775808', '9223372036854775808');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x" | "\u0078"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('"x "', '"x "');
        Observer.Expect('"\u0078"', '"x" | "\u0078"');
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('null', 'null');
        Observer.Expect('"2024-01-31"', '"2024-01-31"');
        Observer.Expect('"2024-01-31T10:00:00Z"', '"2024-01-31T10:00:00Z"');
        Observer.Expect('"2024-01-31T10:00:00+00:00"', '"2024-01-31T10:00:00+00:00"');
        Observer.Expect('"2024-01-31T10:00:00.000Z"', '"2024-01-31T10:00:00.000Z"');
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[2,1]', '[2,1]');
        Observer.Expect('[1.5]', '[1.5]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[false]', '[false]');
        Observer.Expect('["1"]', '["1"]');
        Observer.Expect('[[1]]', '[[1]]');
        Observer.Expect('[{"a":1}]', '[{"a":1}]');
        Observer.Expect('{}', '{}');
        Observer.Expect('{"a":1}', '{"a":1}');
        Observer.Expect('{"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":1.0}', '{"a":1.0}');
        Observer.Expect('{"a":1.5}', '{"a":1.5}');
        Observer.Expect('{"a":false}', '{"a":false}');
        Observer.Expect('{"a":null}', '{"a":null}');
        Observer.Expect('{"A":1}', '{"A":1}');
        Observer.Expect('{"b":1}', '{"b":1}');
        Observer.Expect('{"a":1.5,"b":1}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"b":1,"a":1.5}', '{"a":1.5,"b":1} | {"b":1,"a":1.5}');
        Observer.Expect('{"a":1,"a":2}', '{"a":2} | {"a":1,"a":2}');
        Observer.Expect('{"a":[1]}', '{"a":[1]}');
        Observer.Expect('{"a":[1.5]}', '{"a":[1.5]}');
        Observer.Expect('{"a":{"b":1}}', '{"a":{"b":1}}');
        Observer.Expect('{"a":{"b":1.5}}', '{"a":{"b":1.5}}');
        Observer.Verify();
    end;

    // the variable that was added, searched by itself: IndexOf/Contains/LastIndexOf/Remove/Count after Remove.
    [Test]
    procedure JsonToken_SameVariable_EveryContent_Found()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('1', TokAll(Tok('1')));
        Observer.Observe('2', TokAll(Tok('2')));
        Observer.Observe('0', TokAll(Tok('0')));
        Observer.Observe('100', TokAll(Tok('100')));
        Observer.Observe('1e2', TokAll(Tok('1e2')));
        Observer.Observe('1.0', TokAll(Tok('1.0')));
        Observer.Observe('1.5', TokAll(Tok('1.5')));
        Observer.Observe('1.50', TokAll(Tok('1.50')));
        Observer.Observe('-0.0', TokAll(Tok('-0.0')));
        Observer.Observe('9223372036854775808', TokAll(Tok('9223372036854775808')));
        Observer.Observe('"1"', TokAll(Tok('"1"')));
        Observer.Observe('""', TokAll(Tok('""')));
        Observer.Observe('"x"', TokAll(Tok('"x"')));
        Observer.Observe('"X"', TokAll(Tok('"X"')));
        Observer.Observe('"x "', TokAll(Tok('"x "')));
        Observer.Observe('"\u0078"', TokAll(Tok('"\u0078"')));
        Observer.Observe('true', TokAll(Tok('true')));
        Observer.Observe('false', TokAll(Tok('false')));
        Observer.Observe('null', TokAll(Tok('null')));
        Observer.Observe('"2024-01-31"', TokAll(Tok('"2024-01-31"')));
        Observer.Observe('"2024-01-31T10:00:00Z"', TokAll(Tok('"2024-01-31T10:00:00Z"')));
        Observer.Observe('"2024-01-31T10:00:00+00:00"', TokAll(Tok('"2024-01-31T10:00:00+00:00"')));
        Observer.Observe('"2024-01-31T10:00:00.000Z"', TokAll(Tok('"2024-01-31T10:00:00.000Z"')));
        Observer.Observe('[]', TokAll(Tok('[]')));
        Observer.Observe('[1]', TokAll(Tok('[1]')));
        Observer.Observe('[1,1]', TokAll(Tok('[1,1]')));
        Observer.Observe('[1,2]', TokAll(Tok('[1,2]')));
        Observer.Observe('[2,1]', TokAll(Tok('[2,1]')));
        Observer.Observe('[1.5]', TokAll(Tok('[1.5]')));
        Observer.Observe('[null]', TokAll(Tok('[null]')));
        Observer.Observe('[false]', TokAll(Tok('[false]')));
        Observer.Observe('["1"]', TokAll(Tok('["1"]')));
        Observer.Observe('[[1]]', TokAll(Tok('[[1]]')));
        Observer.Observe('[{"a":1}]', TokAll(Tok('[{"a":1}]')));
        Observer.Observe('{}', TokAll(Tok('{}')));
        Observer.Observe('{"a":1}', TokAll(Tok('{"a":1}')));
        Observer.Observe('{"a":2}', TokAll(Tok('{"a":2}')));
        Observer.Observe('{"a":1.0}', TokAll(Tok('{"a":1.0}')));
        Observer.Observe('{"a":1.5}', TokAll(Tok('{"a":1.5}')));
        Observer.Observe('{"a":false}', TokAll(Tok('{"a":false}')));
        Observer.Observe('{"a":null}', TokAll(Tok('{"a":null}')));
        Observer.Observe('{"A":1}', TokAll(Tok('{"A":1}')));
        Observer.Observe('{"b":1}', TokAll(Tok('{"b":1}')));
        Observer.Observe('{"a":1.5,"b":1}', TokAll(Tok('{"a":1.5,"b":1}')));
        Observer.Observe('{"b":1,"a":1.5}', TokAll(Tok('{"b":1,"a":1.5}')));
        Observer.Observe('{"a":1,"a":2}', TokAll(Tok('{"a":1,"a":2}')));
        Observer.Observe('{"a":[1]}', TokAll(Tok('{"a":[1]}')));
        Observer.Observe('{"a":[1.5]}', TokAll(Tok('{"a":[1.5]}')));
        Observer.Observe('{"a":{"b":1}}', TokAll(Tok('{"a":{"b":1}}')));
        Observer.Observe('{"a":{"b":1.5}}', TokAll(Tok('{"a":{"b":1.5}}')));
        Observer.Expect('1', '1/Yes/1/Yes/0');
        Observer.Expect('2', '1/Yes/1/Yes/0');
        Observer.Expect('0', '1/Yes/1/Yes/0');
        Observer.Expect('100', '1/Yes/1/Yes/0');
        Observer.Expect('1e2', '1/Yes/1/Yes/0');
        Observer.Expect('1.0', '1/Yes/1/Yes/0');
        Observer.Expect('1.5', '1/Yes/1/Yes/0');
        Observer.Expect('1.50', '1/Yes/1/Yes/0');
        Observer.Expect('-0.0', '1/Yes/1/Yes/0');
        Observer.Expect('9223372036854775808', '1/Yes/1/Yes/0');
        Observer.Expect('"1"', '1/Yes/1/Yes/0');
        Observer.Expect('""', '1/Yes/1/Yes/0');
        Observer.Expect('"x"', '1/Yes/1/Yes/0');
        Observer.Expect('"X"', '1/Yes/1/Yes/0');
        Observer.Expect('"x "', '1/Yes/1/Yes/0');
        Observer.Expect('"\u0078"', '1/Yes/1/Yes/0');
        Observer.Expect('true', '1/Yes/1/Yes/0');
        Observer.Expect('false', '1/Yes/1/Yes/0');
        Observer.Expect('null', '1/Yes/1/Yes/0');
        Observer.Expect('"2024-01-31"', '1/Yes/1/Yes/0');
        Observer.Expect('"2024-01-31T10:00:00Z"', '1/Yes/1/Yes/0');
        Observer.Expect('"2024-01-31T10:00:00+00:00"', '1/Yes/1/Yes/0');
        Observer.Expect('"2024-01-31T10:00:00.000Z"', '1/Yes/1/Yes/0');
        Observer.Expect('[]', '1/Yes/1/Yes/0');
        Observer.Expect('[1]', '1/Yes/1/Yes/0');
        Observer.Expect('[1,1]', '1/Yes/1/Yes/0');
        Observer.Expect('[1,2]', '1/Yes/1/Yes/0');
        Observer.Expect('[2,1]', '1/Yes/1/Yes/0');
        Observer.Expect('[1.5]', '1/Yes/1/Yes/0');
        Observer.Expect('[null]', '1/Yes/1/Yes/0');
        Observer.Expect('[false]', '1/Yes/1/Yes/0');
        Observer.Expect('["1"]', '1/Yes/1/Yes/0');
        Observer.Expect('[[1]]', '1/Yes/1/Yes/0');
        Observer.Expect('[{"a":1}]', '1/Yes/1/Yes/0');
        Observer.Expect('{}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":1}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":2}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":1.0}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":1.5}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":false}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":null}', '1/Yes/1/Yes/0');
        Observer.Expect('{"A":1}', '1/Yes/1/Yes/0');
        Observer.Expect('{"b":1}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":1.5,"b":1}', '1/Yes/1/Yes/0');
        Observer.Expect('{"b":1,"a":1.5}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":1,"a":2}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":[1]}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":[1.5]}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":{"b":1}}', '1/Yes/1/Yes/0');
        Observer.Expect('{"a":{"b":1.5}}', '1/Yes/1/Yes/0');
        Observer.Verify();
    end;

    // the same for a List of [JsonValue], [JsonArray] and [JsonObject].
    [Test]
    procedure JsonValueArrayObject_SameVariable_EveryContent_Found()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('value 1', ValAll(Tok('1').AsValue()));
        Observer.Observe('value 2', ValAll(Tok('2').AsValue()));
        Observer.Observe('value 0', ValAll(Tok('0').AsValue()));
        Observer.Observe('value 100', ValAll(Tok('100').AsValue()));
        Observer.Observe('value 1e2', ValAll(Tok('1e2').AsValue()));
        Observer.Observe('value 1.0', ValAll(Tok('1.0').AsValue()));
        Observer.Observe('value 1.5', ValAll(Tok('1.5').AsValue()));
        Observer.Observe('value 1.50', ValAll(Tok('1.50').AsValue()));
        Observer.Observe('value -0.0', ValAll(Tok('-0.0').AsValue()));
        Observer.Observe('value 9223372036854775808', ValAll(Tok('9223372036854775808').AsValue()));
        Observer.Observe('value "1"', ValAll(Tok('"1"').AsValue()));
        Observer.Observe('value ""', ValAll(Tok('""').AsValue()));
        Observer.Observe('value "x"', ValAll(Tok('"x"').AsValue()));
        Observer.Observe('value "X"', ValAll(Tok('"X"').AsValue()));
        Observer.Observe('value "x "', ValAll(Tok('"x "').AsValue()));
        Observer.Observe('value "\u0078"', ValAll(Tok('"\u0078"').AsValue()));
        Observer.Observe('value true', ValAll(Tok('true').AsValue()));
        Observer.Observe('value false', ValAll(Tok('false').AsValue()));
        Observer.Observe('value null', ValAll(Tok('null').AsValue()));
        Observer.Observe('value "2024-01-31"', ValAll(Tok('"2024-01-31"').AsValue()));
        Observer.Observe('value "2024-01-31T10:00:00Z"', ValAll(Tok('"2024-01-31T10:00:00Z"').AsValue()));
        Observer.Observe('value "2024-01-31T10:00:00+00:00"', ValAll(Tok('"2024-01-31T10:00:00+00:00"').AsValue()));
        Observer.Observe('value "2024-01-31T10:00:00.000Z"', ValAll(Tok('"2024-01-31T10:00:00.000Z"').AsValue()));
        Observer.Observe('array []', ArrAll(Arr('[]')));
        Observer.Observe('array [1]', ArrAll(Arr('[1]')));
        Observer.Observe('array [1,1]', ArrAll(Arr('[1,1]')));
        Observer.Observe('array [1,2]', ArrAll(Arr('[1,2]')));
        Observer.Observe('array [2,1]', ArrAll(Arr('[2,1]')));
        Observer.Observe('array [1.5]', ArrAll(Arr('[1.5]')));
        Observer.Observe('array [null]', ArrAll(Arr('[null]')));
        Observer.Observe('array [false]', ArrAll(Arr('[false]')));
        Observer.Observe('array ["1"]', ArrAll(Arr('["1"]')));
        Observer.Observe('array [[1]]', ArrAll(Arr('[[1]]')));
        Observer.Observe('array [{"a":1}]', ArrAll(Arr('[{"a":1}]')));
        Observer.Observe('object {}', ObjAll(Obj('{}')));
        Observer.Observe('object {"a":1}', ObjAll(Obj('{"a":1}')));
        Observer.Observe('object {"a":2}', ObjAll(Obj('{"a":2}')));
        Observer.Observe('object {"a":1.0}', ObjAll(Obj('{"a":1.0}')));
        Observer.Observe('object {"a":1.5}', ObjAll(Obj('{"a":1.5}')));
        Observer.Observe('object {"a":false}', ObjAll(Obj('{"a":false}')));
        Observer.Observe('object {"a":null}', ObjAll(Obj('{"a":null}')));
        Observer.Observe('object {"A":1}', ObjAll(Obj('{"A":1}')));
        Observer.Observe('object {"b":1}', ObjAll(Obj('{"b":1}')));
        Observer.Observe('object {"a":1.5,"b":1}', ObjAll(Obj('{"a":1.5,"b":1}')));
        Observer.Observe('object {"b":1,"a":1.5}', ObjAll(Obj('{"b":1,"a":1.5}')));
        Observer.Observe('object {"a":1,"a":2}', ObjAll(Obj('{"a":1,"a":2}')));
        Observer.Observe('object {"a":[1]}', ObjAll(Obj('{"a":[1]}')));
        Observer.Observe('object {"a":[1.5]}', ObjAll(Obj('{"a":[1.5]}')));
        Observer.Observe('object {"a":{"b":1}}', ObjAll(Obj('{"a":{"b":1}}')));
        Observer.Observe('object {"a":{"b":1.5}}', ObjAll(Obj('{"a":{"b":1.5}}')));
        Observer.Expect('value 1', '1/Yes/1/Yes/0');
        Observer.Expect('value 2', '1/Yes/1/Yes/0');
        Observer.Expect('value 0', '1/Yes/1/Yes/0');
        Observer.Expect('value 100', '1/Yes/1/Yes/0');
        Observer.Expect('value 1e2', '1/Yes/1/Yes/0');
        Observer.Expect('value 1.0', '1/Yes/1/Yes/0');
        Observer.Expect('value 1.5', '1/Yes/1/Yes/0');
        Observer.Expect('value 1.50', '1/Yes/1/Yes/0');
        Observer.Expect('value -0.0', '1/Yes/1/Yes/0');
        Observer.Expect('value 9223372036854775808', '1/Yes/1/Yes/0');
        Observer.Expect('value "1"', '1/Yes/1/Yes/0');
        Observer.Expect('value ""', '1/Yes/1/Yes/0');
        Observer.Expect('value "x"', '1/Yes/1/Yes/0');
        Observer.Expect('value "X"', '1/Yes/1/Yes/0');
        Observer.Expect('value "x "', '1/Yes/1/Yes/0');
        Observer.Expect('value "\u0078"', '1/Yes/1/Yes/0');
        Observer.Expect('value true', '1/Yes/1/Yes/0');
        Observer.Expect('value false', '1/Yes/1/Yes/0');
        Observer.Expect('value null', '1/Yes/1/Yes/0');
        Observer.Expect('value "2024-01-31"', '1/Yes/1/Yes/0');
        Observer.Expect('value "2024-01-31T10:00:00Z"', '1/Yes/1/Yes/0');
        Observer.Expect('value "2024-01-31T10:00:00+00:00"', '1/Yes/1/Yes/0');
        Observer.Expect('value "2024-01-31T10:00:00.000Z"', '1/Yes/1/Yes/0');
        Observer.Expect('array []', '1/Yes/1/Yes/0');
        Observer.Expect('array [1]', '1/Yes/1/Yes/0');
        Observer.Expect('array [1,1]', '1/Yes/1/Yes/0');
        Observer.Expect('array [1,2]', '1/Yes/1/Yes/0');
        Observer.Expect('array [2,1]', '1/Yes/1/Yes/0');
        Observer.Expect('array [1.5]', '1/Yes/1/Yes/0');
        Observer.Expect('array [null]', '1/Yes/1/Yes/0');
        Observer.Expect('array [false]', '1/Yes/1/Yes/0');
        Observer.Expect('array ["1"]', '1/Yes/1/Yes/0');
        Observer.Expect('array [[1]]', '1/Yes/1/Yes/0');
        Observer.Expect('array [{"a":1}]', '1/Yes/1/Yes/0');
        Observer.Expect('object {}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":1}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":2}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":1.0}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":1.5}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":false}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":null}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"A":1}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"b":1}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":1.5,"b":1}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"b":1,"a":1.5}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":1,"a":2}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":[1]}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":[1.5]}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":{"b":1}}', '1/Yes/1/Yes/0');
        Observer.Expect('object {"a":{"b":1.5}}', '1/Yes/1/Yes/0');
        Observer.Verify();
    end;

    // values that SetValue wrote from each AL type, against each other and against values read from text; a fact lists the ones that find the stored one.
    [Test]
    procedure JsonValue_SetByType_EveryPair_Search()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('read 1');
        Contents.Add('read 1.0');
        Contents.Add('read "1"');
        Contents.Add('read true');
        Contents.Add('read "2024-01-31"');
        Contents.Add('Integer 1');
        Contents.Add('BigInteger 1');
        Contents.Add('Decimal 1');
        Contents.Add('Decimal 1.0');
        Contents.Add('Decimal 1.5');
        Contents.Add('Boolean true');
        Contents.Add('Text 1');
        Contents.Add('Text 2024-01-31');
        Contents.Add('Date');
        Contents.Add('DateTime');
        Contents.Add('Time');
        Contents.Add('Duration');
        Contents.Add('Byte 1');
        Contents.Add('Char 1');
        Contents.Add('Code 1');
        Contents.Add('null');
        Contents.Add('undefined');
        Contents.Add('never set');
        Observer.Observe('read 1', KindHits(Contents, 'read 1'));
        Observer.Observe('read 1.0', KindHits(Contents, 'read 1.0'));
        Observer.Observe('read "1"', KindHits(Contents, 'read "1"'));
        Observer.Observe('read true', KindHits(Contents, 'read true'));
        Observer.Observe('read "2024-01-31"', KindHits(Contents, 'read "2024-01-31"'));
        Observer.Observe('Integer 1', KindHits(Contents, 'Integer 1'));
        Observer.Observe('BigInteger 1', KindHits(Contents, 'BigInteger 1'));
        Observer.Observe('Decimal 1', KindHits(Contents, 'Decimal 1'));
        Observer.Observe('Decimal 1.0', KindHits(Contents, 'Decimal 1.0'));
        Observer.Observe('Decimal 1.5', KindHits(Contents, 'Decimal 1.5'));
        Observer.Observe('Boolean true', KindHits(Contents, 'Boolean true'));
        Observer.Observe('Text 1', KindHits(Contents, 'Text 1'));
        Observer.Observe('Text 2024-01-31', KindHits(Contents, 'Text 2024-01-31'));
        Observer.Observe('Date', KindHits(Contents, 'Date'));
        Observer.Observe('DateTime', KindHits(Contents, 'DateTime'));
        Observer.Observe('Time', KindHits(Contents, 'Time'));
        Observer.Observe('Duration', KindHits(Contents, 'Duration'));
        Observer.Observe('Byte 1', KindHits(Contents, 'Byte 1'));
        Observer.Observe('Char 1', KindHits(Contents, 'Char 1'));
        Observer.Observe('Code 1', KindHits(Contents, 'Code 1'));
        Observer.Observe('null', KindHits(Contents, 'null'));
        Observer.Observe('undefined', KindHits(Contents, 'undefined'));
        Observer.Observe('never set', KindHits(Contents, 'never set'));
        Observer.Expect('read 1', 'read 1 | Integer 1 | BigInteger 1 | Duration | Byte 1');
        Observer.Expect('read 1.0', 'read 1.0 | Decimal 1 | Decimal 1.0');
        Observer.Expect('read "1"', 'read "1" | Text 1 | Code 1');
        Observer.Expect('read true', 'read true | Boolean true');
        Observer.Expect('read "2024-01-31"', 'read "2024-01-31" | Text 2024-01-31 | Date');
        Observer.Expect('Integer 1', 'read 1 | Integer 1 | BigInteger 1 | Duration | Byte 1');
        Observer.Expect('BigInteger 1', 'read 1 | Integer 1 | BigInteger 1 | Duration | Byte 1');
        Observer.Expect('Decimal 1', 'read 1.0 | Decimal 1 | Decimal 1.0');
        Observer.Expect('Decimal 1.0', 'read 1.0 | Decimal 1 | Decimal 1.0');
        Observer.Expect('Decimal 1.5', 'Decimal 1.5');
        Observer.Expect('Boolean true', 'read true | Boolean true');
        Observer.Expect('Text 1', 'read "1" | Text 1 | Code 1');
        Observer.Expect('Text 2024-01-31', 'read "2024-01-31" | Text 2024-01-31 | Date');
        Observer.Expect('Date', 'read "2024-01-31" | Text 2024-01-31 | Date');
        Observer.Expect('DateTime', 'DateTime');
        Observer.Expect('Time', 'Time');
        Observer.Expect('Duration', 'read 1 | Integer 1 | BigInteger 1 | Duration | Byte 1');
        Observer.Expect('Byte 1', 'read 1 | Integer 1 | BigInteger 1 | Duration | Byte 1');
        Observer.Expect('Char 1', 'Char 1');
        Observer.Expect('Code 1', 'read "1" | Text 1 | Code 1');
        Observer.Expect('null', 'null | never set');
        Observer.Expect('undefined', 'undefined');
        Observer.Expect('never set', 'null | never set');
        Observer.Verify();
    end;

    // the same values, the variable searched by itself.
    [Test]
    procedure JsonValue_SetByType_SameVariable_Found()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('read 1', ValAll(SetByType('read 1')));
        Observer.Observe('read 1.0', ValAll(SetByType('read 1.0')));
        Observer.Observe('read "1"', ValAll(SetByType('read "1"')));
        Observer.Observe('read true', ValAll(SetByType('read true')));
        Observer.Observe('read "2024-01-31"', ValAll(SetByType('read "2024-01-31"')));
        Observer.Observe('Integer 1', ValAll(SetByType('Integer 1')));
        Observer.Observe('BigInteger 1', ValAll(SetByType('BigInteger 1')));
        Observer.Observe('Decimal 1', ValAll(SetByType('Decimal 1')));
        Observer.Observe('Decimal 1.0', ValAll(SetByType('Decimal 1.0')));
        Observer.Observe('Decimal 1.5', ValAll(SetByType('Decimal 1.5')));
        Observer.Observe('Boolean true', ValAll(SetByType('Boolean true')));
        Observer.Observe('Text 1', ValAll(SetByType('Text 1')));
        Observer.Observe('Text 2024-01-31', ValAll(SetByType('Text 2024-01-31')));
        Observer.Observe('Date', ValAll(SetByType('Date')));
        Observer.Observe('DateTime', ValAll(SetByType('DateTime')));
        Observer.Observe('Time', ValAll(SetByType('Time')));
        Observer.Observe('Duration', ValAll(SetByType('Duration')));
        Observer.Observe('Byte 1', ValAll(SetByType('Byte 1')));
        Observer.Observe('Char 1', ValAll(SetByType('Char 1')));
        Observer.Observe('Code 1', ValAll(SetByType('Code 1')));
        Observer.Observe('null', ValAll(SetByType('null')));
        Observer.Observe('undefined', ValAll(SetByType('undefined')));
        Observer.Observe('never set', ValAll(SetByType('never set')));
        Observer.Expect('read 1', '1/Yes/1/Yes/0');
        Observer.Expect('read 1.0', '1/Yes/1/Yes/0');
        Observer.Expect('read "1"', '1/Yes/1/Yes/0');
        Observer.Expect('read true', '1/Yes/1/Yes/0');
        Observer.Expect('read "2024-01-31"', '1/Yes/1/Yes/0');
        Observer.Expect('Integer 1', '1/Yes/1/Yes/0');
        Observer.Expect('BigInteger 1', '1/Yes/1/Yes/0');
        Observer.Expect('Decimal 1', '1/Yes/1/Yes/0');
        Observer.Expect('Decimal 1.0', '1/Yes/1/Yes/0');
        Observer.Expect('Decimal 1.5', '1/Yes/1/Yes/0');
        Observer.Expect('Boolean true', '1/Yes/1/Yes/0');
        Observer.Expect('Text 1', '1/Yes/1/Yes/0');
        Observer.Expect('Text 2024-01-31', '1/Yes/1/Yes/0');
        Observer.Expect('Date', '1/Yes/1/Yes/0');
        Observer.Expect('DateTime', '1/Yes/1/Yes/0');
        Observer.Expect('Time', '1/Yes/1/Yes/0');
        Observer.Expect('Duration', '1/Yes/1/Yes/0');
        Observer.Expect('Byte 1', '1/Yes/1/Yes/0');
        Observer.Expect('Char 1', '1/Yes/1/Yes/0');
        Observer.Expect('Code 1', '1/Yes/1/Yes/0');
        Observer.Expect('null', '1/Yes/1/Yes/0');
        Observer.Expect('undefined', '1/Yes/1/Yes/0');
        Observer.Expect('never set', '1/Yes/1/Yes/0');
        Observer.Verify();
    end;

    // a token never assigned, one that IsValue (touched), AsValue (value) or a failed ReadFrom (failed) used first, and one read or set
    // afterwards, each stored and searched; a fact lists the states that find the stored one.
    [Test]
    procedure JsonToken_FirstUse_EveryPairOfStates_Search()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('never');
        Contents.Add('touched');
        Contents.Add('value');
        Contents.Add('failed');
        Contents.Add('touched 1');
        Contents.Add('value 1');
        Contents.Add('failed 1');
        Contents.Add('touched null');
        Contents.Add('1');
        Contents.Add('null');
        Contents.Add('2 1');
        Contents.Add('1 failed');
        Contents.Add('cleared 1');
        Contents.Add('set 1');
        Observer.Observe('never', StateHits(Contents, 'never'));
        Observer.Observe('touched', StateHits(Contents, 'touched'));
        Observer.Observe('value', StateHits(Contents, 'value'));
        Observer.Observe('failed', StateHits(Contents, 'failed'));
        Observer.Observe('touched 1', StateHits(Contents, 'touched 1'));
        Observer.Observe('value 1', StateHits(Contents, 'value 1'));
        Observer.Observe('failed 1', StateHits(Contents, 'failed 1'));
        Observer.Observe('touched null', StateHits(Contents, 'touched null'));
        Observer.Observe('1', StateHits(Contents, '1'));
        Observer.Observe('null', StateHits(Contents, 'null'));
        Observer.Observe('2 1', StateHits(Contents, '2 1'));
        Observer.Observe('1 failed', StateHits(Contents, '1 failed'));
        Observer.Observe('cleared 1', StateHits(Contents, 'cleared 1'));
        Observer.Observe('set 1', StateHits(Contents, 'set 1'));
        Observer.Expect('never', 'never | touched | value | failed | touched null | null');
        Observer.Expect('touched', 'never | touched | value | failed | touched null | null');
        Observer.Expect('value', 'never | touched | value | failed | touched null | null');
        Observer.Expect('failed', 'never | touched | value | failed | touched null | null');
        Observer.Expect('touched 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('value 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('failed 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('touched null', 'never | touched | value | failed | touched null | null');
        Observer.Expect('1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('null', 'never | touched | value | failed | touched null | null');
        Observer.Expect('2 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('1 failed', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('cleared 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('set 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Verify();
    end;

    // the same states, the variable searched by itself.
    [Test]
    procedure JsonToken_FirstUse_SameVariable_Found()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('never', TokAll(State('never')));
        Observer.Observe('touched', TokAll(State('touched')));
        Observer.Observe('value', TokAll(State('value')));
        Observer.Observe('failed', TokAll(State('failed')));
        Observer.Observe('touched 1', TokAll(State('touched 1')));
        Observer.Observe('value 1', TokAll(State('value 1')));
        Observer.Observe('failed 1', TokAll(State('failed 1')));
        Observer.Observe('touched null', TokAll(State('touched null')));
        Observer.Observe('1', TokAll(State('1')));
        Observer.Observe('null', TokAll(State('null')));
        Observer.Observe('2 1', TokAll(State('2 1')));
        Observer.Observe('1 failed', TokAll(State('1 failed')));
        Observer.Observe('cleared 1', TokAll(State('cleared 1')));
        Observer.Observe('set 1', TokAll(State('set 1')));
        Observer.Expect('never', '1/Yes/1/Yes/0');
        Observer.Expect('touched', '1/Yes/1/Yes/0');
        Observer.Expect('value', '1/Yes/1/Yes/0');
        Observer.Expect('failed', '1/Yes/1/Yes/0');
        Observer.Expect('touched 1', '1/Yes/1/Yes/0');
        Observer.Expect('value 1', '1/Yes/1/Yes/0');
        Observer.Expect('failed 1', '1/Yes/1/Yes/0');
        Observer.Expect('touched null', '1/Yes/1/Yes/0');
        Observer.Expect('1', '1/Yes/1/Yes/0');
        Observer.Expect('null', '1/Yes/1/Yes/0');
        Observer.Expect('2 1', '1/Yes/1/Yes/0');
        Observer.Expect('1 failed', '1/Yes/1/Yes/0');
        Observer.Expect('cleared 1', '1/Yes/1/Yes/0');
        Observer.Expect('set 1', '1/Yes/1/Yes/0');
        Observer.Verify();
    end;

    // the same states as the member of an object; a fact lists the states whose object finds the stored one.
    [Test]
    procedure JsonToken_FirstUse_AddedToAnObject_Search()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('never');
        Contents.Add('touched');
        Contents.Add('value');
        Contents.Add('failed');
        Contents.Add('touched 1');
        Contents.Add('value 1');
        Contents.Add('failed 1');
        Contents.Add('touched null');
        Contents.Add('1');
        Contents.Add('null');
        Contents.Add('2 1');
        Contents.Add('1 failed');
        Contents.Add('cleared 1');
        Contents.Add('set 1');
        Observer.Observe('never', StateObjectHits(Contents, 'never'));
        Observer.Observe('touched', StateObjectHits(Contents, 'touched'));
        Observer.Observe('value', StateObjectHits(Contents, 'value'));
        Observer.Observe('failed', StateObjectHits(Contents, 'failed'));
        Observer.Observe('touched 1', StateObjectHits(Contents, 'touched 1'));
        Observer.Observe('value 1', StateObjectHits(Contents, 'value 1'));
        Observer.Observe('failed 1', StateObjectHits(Contents, 'failed 1'));
        Observer.Observe('touched null', StateObjectHits(Contents, 'touched null'));
        Observer.Observe('1', StateObjectHits(Contents, '1'));
        Observer.Observe('null', StateObjectHits(Contents, 'null'));
        Observer.Observe('2 1', StateObjectHits(Contents, '2 1'));
        Observer.Observe('1 failed', StateObjectHits(Contents, '1 failed'));
        Observer.Observe('cleared 1', StateObjectHits(Contents, 'cleared 1'));
        Observer.Observe('set 1', StateObjectHits(Contents, 'set 1'));
        Observer.Expect('never', 'never | touched | value | failed | touched null | null');
        Observer.Expect('touched', 'never | touched | value | failed | touched null | null');
        Observer.Expect('value', 'never | touched | value | failed | touched null | null');
        Observer.Expect('failed', 'never | touched | value | failed | touched null | null');
        Observer.Expect('touched 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('value 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('failed 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('touched null', 'never | touched | value | failed | touched null | null');
        Observer.Expect('1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('null', 'never | touched | value | failed | touched null | null');
        Observer.Expect('2 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('1 failed', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('cleared 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Expect('set 1', 'touched 1 | value 1 | failed 1 | 1 | 2 1 | 1 failed | cleared 1 | set 1');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    local procedure AddHit(var Hits: Text; Name: Text; Index: Integer; Found: Boolean; LastIndex: Integer; Removed: Boolean; CountLeft: Integer)
    begin
        // one text for the five answers of a hit or a miss, any other mix is shown
        if (Index = 0) and not Found and (LastIndex = 0) and not Removed and (CountLeft = 1) then
            exit;
        if Hits <> '' then
            Hits += ' | ';
        Hits += Name;
        if (Index <> 1) or not Found or (LastIndex <> 1) or not Removed or (CountLeft <> 0) then
            Hits += '(' + Format(Index) + '/' + Format(Found) + '/' + Format(LastIndex) + '/' + Format(Removed) + '/' + Format(CountLeft) + ')';
    end;

    local procedure TokHits(Contents: List of [Text]; Stored: Text; Before: Text; After: Text) Hits: Text
    var
        L: List of [JsonToken];
        Needle: JsonToken;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(Tok(Before + Stored + After));
            Needle := Tok(Before + Content + After);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure ValHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonValue];
        Needle: JsonValue;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(Val(Stored));
            Needle := Val(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure ArrHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonArray];
        Needle: JsonArray;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(Arr(Stored));
            Needle := Arr(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure ObjHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonObject];
        Needle: JsonObject;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(Obj(Stored));
            Needle := Obj(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure KindHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonValue];
        Needle: JsonValue;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(SetByType(Stored));
            Needle := SetByType(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure StateHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonToken];
        Needle: JsonToken;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(State(Stored));
            Needle := State(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure StateObjectHits(Contents: List of [Text]; Stored: Text) Hits: Text
    var
        L: List of [JsonObject];
        Needle: JsonObject;
        Content: Text;
        Index: Integer;
        LastIndex: Integer;
        Found: Boolean;
        Removed: Boolean;
    begin
        foreach Content in Contents do begin
            Clear(L);
            L.Add(StateObject(Stored));
            Needle := StateObject(Content);
            Index := L.IndexOf(Needle);
            Found := L.Contains(Needle);
            LastIndex := L.LastIndexOf(Needle);
            Removed := L.Remove(Needle);
            AddHit(Hits, Content, Index, Found, LastIndex, Removed, L.Count());
        end;
    end;

    local procedure TokAll(Item: JsonToken) Result: Text
    var
        L: List of [JsonToken];
    begin
        L.Add(Item);
        Result := Format(L.IndexOf(Item)) + '/' + Format(L.Contains(Item)) + '/' + Format(L.LastIndexOf(Item));
        Result += '/' + Format(L.Remove(Item)) + '/' + Format(L.Count());
    end;

    local procedure ValAll(Item: JsonValue) Result: Text
    var
        L: List of [JsonValue];
    begin
        L.Add(Item);
        Result := Format(L.IndexOf(Item)) + '/' + Format(L.Contains(Item)) + '/' + Format(L.LastIndexOf(Item));
        Result += '/' + Format(L.Remove(Item)) + '/' + Format(L.Count());
    end;

    local procedure ArrAll(Item: JsonArray) Result: Text
    var
        L: List of [JsonArray];
    begin
        L.Add(Item);
        Result := Format(L.IndexOf(Item)) + '/' + Format(L.Contains(Item)) + '/' + Format(L.LastIndexOf(Item));
        Result += '/' + Format(L.Remove(Item)) + '/' + Format(L.Count());
    end;

    local procedure ObjAll(Item: JsonObject) Result: Text
    var
        L: List of [JsonObject];
    begin
        L.Add(Item);
        Result := Format(L.IndexOf(Item)) + '/' + Format(L.Contains(Item)) + '/' + Format(L.LastIndexOf(Item));
        Result += '/' + Format(L.Remove(Item)) + '/' + Format(L.Count());
    end;

    local procedure Obj(Json: Text): JsonObject
    var
        O: JsonObject;
    begin
        O.ReadFrom(Json);
        exit(O);
    end;

    local procedure SetByType(Kind: Text): JsonValue
    var
        V: JsonValue;
        BigInt: BigInteger;
        Dec: Decimal;
        Dur: Duration;
        ByteValue: Byte;
        CharValue: Char;
        CodeValue: Code[10];
    begin
        case Kind of
            'read 1':
                V.ReadFrom('1');
            'read 1.0':
                V.ReadFrom('1.0');
            'read "1"':
                V.ReadFrom('"1"');
            'read true':
                V.ReadFrom('true');
            'read "2024-01-31"':
                V.ReadFrom('"2024-01-31"');
            'Integer 1':
                V.SetValue(1);
            'BigInteger 1':
                begin
                    BigInt := 1;
                    V.SetValue(BigInt);
                end;
            'Decimal 1':
                begin
                    Dec := 1;
                    V.SetValue(Dec);
                end;
            'Decimal 1.0':
                V.SetValue(1.0);
            'Decimal 1.5':
                V.SetValue(1.5);
            'Boolean true':
                V.SetValue(true);
            'Text 1':
                V.SetValue('1');
            'Text 2024-01-31':
                V.SetValue('2024-01-31');
            'Date':
                V.SetValue(20240131D);
            'DateTime':
                V.SetValue(CreateDateTime(20240131D, 100000T));
            'Time':
                V.SetValue(100000T);
            'Duration':
                begin
                    Dur := 1;
                    V.SetValue(Dur);
                end;
            'Byte 1':
                begin
                    ByteValue := 1;
                    V.SetValue(ByteValue);
                end;
            'Char 1':
                begin
                    CharValue := '1';
                    V.SetValue(CharValue);
                end;
            'Code 1':
                begin
                    CodeValue := '1';
                    V.SetValue(CodeValue);
                end;
            'null':
                V.SetValueToNull();
            'undefined':
                V.SetValueToUndefined();
        end;
        exit(V);
    end;

    local procedure State(Name: Text): JsonToken
    var
        T: JsonToken;
        V: JsonValue;
    begin
        // the words before the last one: what happened first; the last one: what ReadFrom read then
        if Name.StartsWith('touched') then
            if T.IsValue() then;
        if Name.StartsWith('value') then
            V := T.AsValue();
        if Name.StartsWith('failed') then
            if T.ReadFrom('not json') then;
        if Name in ['2 1', 'cleared 1'] then
            T.ReadFrom('2');
        if Name = 'cleared 1' then
            Clear(T);
        case Name of
            '1', 'touched 1', 'value 1', 'failed 1', '2 1', 'cleared 1':
                T.ReadFrom('1');
            'null', 'touched null':
                T.ReadFrom('null');
            '1 failed':
                begin
                    T.ReadFrom('1');
                    if T.ReadFrom('not json') then;
                end;
            'set 1':
                begin
                    V := T.AsValue();
                    V.SetValue(1);
                    T := V.AsToken();
                end;
        end;
        exit(T);
    end;

    local procedure StateObject(Name: Text): JsonObject
    var
        O: JsonObject;
    begin
        O.Add('k', State(Name));
        exit(O);
    end;

    // List of [JsonToken]: arrays of 0, 1, 2, 3 and 10 integer numbers, with and without null, each against every other one.
    [Test]
    procedure JsonToken_ArraysOfEveryLength_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[1,2,3]');
        Contents.Add('[1,2,3,4,5,6,7,8,9,10]');
        Contents.Add('[null]');
        Contents.Add('[null,null]');
        Contents.Add('[1,null]');
        Contents.Add('[null,1]');
        Contents.Add('[1,2,null]');
        Contents.Add('[1,2,3,4,5,6,7,8,9,null]');
        Observer.Observe('[]', TokHits(Contents, '[]', '', ''));
        Observer.Observe('[1]', TokHits(Contents, '[1]', '', ''));
        Observer.Observe('[1,1]', TokHits(Contents, '[1,1]', '', ''));
        Observer.Observe('[1,2]', TokHits(Contents, '[1,2]', '', ''));
        Observer.Observe('[1,2,3]', TokHits(Contents, '[1,2,3]', '', ''));
        Observer.Observe('[1,2,3,4,5,6,7,8,9,10]', TokHits(Contents, '[1,2,3,4,5,6,7,8,9,10]', '', ''));
        Observer.Observe('[null]', TokHits(Contents, '[null]', '', ''));
        Observer.Observe('[null,null]', TokHits(Contents, '[null,null]', '', ''));
        Observer.Observe('[1,null]', TokHits(Contents, '[1,null]', '', ''));
        Observer.Observe('[null,1]', TokHits(Contents, '[null,1]', '', ''));
        Observer.Observe('[1,2,null]', TokHits(Contents, '[1,2,null]', '', ''));
        Observer.Observe('[1,2,3,4,5,6,7,8,9,null]', TokHits(Contents, '[1,2,3,4,5,6,7,8,9,null]', '', ''));
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[1,2,3]', '[1,2,3]');
        Observer.Expect('[1,2,3,4,5,6,7,8,9,10]', '[1,2,3,4,5,6,7,8,9,10]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[null,null]', '[null,null]');
        Observer.Expect('[1,null]', '[1,null]');
        Observer.Expect('[null,1]', '[null,1]');
        Observer.Expect('[1,2,null]', '[1,2,null]');
        Observer.Expect('[1,2,3,4,5,6,7,8,9,null]', '[1,2,3,4,5,6,7,8,9,null]');
        Observer.Verify();
    end;

    // List of [JsonArray]: the same arrays.
    [Test]
    procedure JsonArray_ArraysOfEveryLength_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('[]');
        Contents.Add('[1]');
        Contents.Add('[1,1]');
        Contents.Add('[1,2]');
        Contents.Add('[1,2,3]');
        Contents.Add('[1,2,3,4,5,6,7,8,9,10]');
        Contents.Add('[null]');
        Contents.Add('[null,null]');
        Contents.Add('[1,null]');
        Contents.Add('[null,1]');
        Contents.Add('[1,2,null]');
        Contents.Add('[1,2,3,4,5,6,7,8,9,null]');
        Observer.Observe('[]', ArrHits(Contents, '[]'));
        Observer.Observe('[1]', ArrHits(Contents, '[1]'));
        Observer.Observe('[1,1]', ArrHits(Contents, '[1,1]'));
        Observer.Observe('[1,2]', ArrHits(Contents, '[1,2]'));
        Observer.Observe('[1,2,3]', ArrHits(Contents, '[1,2,3]'));
        Observer.Observe('[1,2,3,4,5,6,7,8,9,10]', ArrHits(Contents, '[1,2,3,4,5,6,7,8,9,10]'));
        Observer.Observe('[null]', ArrHits(Contents, '[null]'));
        Observer.Observe('[null,null]', ArrHits(Contents, '[null,null]'));
        Observer.Observe('[1,null]', ArrHits(Contents, '[1,null]'));
        Observer.Observe('[null,1]', ArrHits(Contents, '[null,1]'));
        Observer.Observe('[1,2,null]', ArrHits(Contents, '[1,2,null]'));
        Observer.Observe('[1,2,3,4,5,6,7,8,9,null]', ArrHits(Contents, '[1,2,3,4,5,6,7,8,9,null]'));
        Observer.Expect('[]', '[]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[1,1]', '[1,1]');
        Observer.Expect('[1,2]', '[1,2]');
        Observer.Expect('[1,2,3]', '[1,2,3]');
        Observer.Expect('[1,2,3,4,5,6,7,8,9,10]', '[1,2,3,4,5,6,7,8,9,10]');
        Observer.Expect('[null]', '[null]');
        Observer.Expect('[null,null]', '[null,null]');
        Observer.Expect('[1,null]', '[1,null]');
        Observer.Expect('[null,1]', '[null,1]');
        Observer.Expect('[1,2,null]', '[1,2,null]');
        Observer.Expect('[1,2,3,4,5,6,7,8,9,null]', '[1,2,3,4,5,6,7,8,9,null]');
        Observer.Verify();
    end;

    // List of [JsonToken]: booleans against the texts, numbers and null that look like them.
    [Test]
    procedure JsonToken_BooleansAndTexts_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('"true"');
        Contents.Add('"false"');
        Contents.Add('"True"');
        Contents.Add('"1"');
        Contents.Add('"0"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('1');
        Contents.Add('0');
        Contents.Add('null');
        Observer.Observe('true', TokHits(Contents, 'true', '', ''));
        Observer.Observe('false', TokHits(Contents, 'false', '', ''));
        Observer.Observe('"true"', TokHits(Contents, '"true"', '', ''));
        Observer.Observe('"false"', TokHits(Contents, '"false"', '', ''));
        Observer.Observe('"True"', TokHits(Contents, '"True"', '', ''));
        Observer.Observe('"1"', TokHits(Contents, '"1"', '', ''));
        Observer.Observe('"0"', TokHits(Contents, '"0"', '', ''));
        Observer.Observe('""', TokHits(Contents, '""', '', ''));
        Observer.Observe('"x"', TokHits(Contents, '"x"', '', ''));
        Observer.Observe('"X"', TokHits(Contents, '"X"', '', ''));
        Observer.Observe('1', TokHits(Contents, '1', '', ''));
        Observer.Observe('0', TokHits(Contents, '0', '', ''));
        Observer.Observe('null', TokHits(Contents, 'null', '', ''));
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('"true"', '"true"');
        Observer.Expect('"false"', '"false"');
        Observer.Expect('"True"', '"True"');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('"0"', '"0"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('1', '1');
        Observer.Expect('0', '0');
        Observer.Expect('null', 'null');
        Observer.Verify();
    end;

    // List of [JsonValue]: the same contents.
    [Test]
    procedure JsonValue_BooleansAndTexts_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('true');
        Contents.Add('false');
        Contents.Add('"true"');
        Contents.Add('"false"');
        Contents.Add('"True"');
        Contents.Add('"1"');
        Contents.Add('"0"');
        Contents.Add('""');
        Contents.Add('"x"');
        Contents.Add('"X"');
        Contents.Add('1');
        Contents.Add('0');
        Contents.Add('null');
        Observer.Observe('true', ValHits(Contents, 'true'));
        Observer.Observe('false', ValHits(Contents, 'false'));
        Observer.Observe('"true"', ValHits(Contents, '"true"'));
        Observer.Observe('"false"', ValHits(Contents, '"false"'));
        Observer.Observe('"True"', ValHits(Contents, '"True"'));
        Observer.Observe('"1"', ValHits(Contents, '"1"'));
        Observer.Observe('"0"', ValHits(Contents, '"0"'));
        Observer.Observe('""', ValHits(Contents, '""'));
        Observer.Observe('"x"', ValHits(Contents, '"x"'));
        Observer.Observe('"X"', ValHits(Contents, '"X"'));
        Observer.Observe('1', ValHits(Contents, '1'));
        Observer.Observe('0', ValHits(Contents, '0'));
        Observer.Observe('null', ValHits(Contents, 'null'));
        Observer.Expect('true', 'true');
        Observer.Expect('false', 'false');
        Observer.Expect('"true"', '"true"');
        Observer.Expect('"false"', '"false"');
        Observer.Expect('"True"', '"True"');
        Observer.Expect('"1"', '"1"');
        Observer.Expect('"0"', '"0"');
        Observer.Expect('""', '""');
        Observer.Expect('"x"', '"x"');
        Observer.Expect('"X"', '"X"');
        Observer.Expect('1', '1');
        Observer.Expect('0', '0');
        Observer.Expect('null', 'null');
        Observer.Verify();
    end;

    // List of [JsonArray]: the same contents as the only element.
    [Test]
    procedure JsonArray_BooleansAndTexts_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('[true]');
        Contents.Add('[false]');
        Contents.Add('["true"]');
        Contents.Add('["false"]');
        Contents.Add('["True"]');
        Contents.Add('["1"]');
        Contents.Add('["0"]');
        Contents.Add('[""]');
        Contents.Add('["x"]');
        Contents.Add('["X"]');
        Contents.Add('[1]');
        Contents.Add('[0]');
        Contents.Add('[null]');
        Observer.Observe('[true]', ArrHits(Contents, '[true]'));
        Observer.Observe('[false]', ArrHits(Contents, '[false]'));
        Observer.Observe('["true"]', ArrHits(Contents, '["true"]'));
        Observer.Observe('["false"]', ArrHits(Contents, '["false"]'));
        Observer.Observe('["True"]', ArrHits(Contents, '["True"]'));
        Observer.Observe('["1"]', ArrHits(Contents, '["1"]'));
        Observer.Observe('["0"]', ArrHits(Contents, '["0"]'));
        Observer.Observe('[""]', ArrHits(Contents, '[""]'));
        Observer.Observe('["x"]', ArrHits(Contents, '["x"]'));
        Observer.Observe('["X"]', ArrHits(Contents, '["X"]'));
        Observer.Observe('[1]', ArrHits(Contents, '[1]'));
        Observer.Observe('[0]', ArrHits(Contents, '[0]'));
        Observer.Observe('[null]', ArrHits(Contents, '[null]'));
        Observer.Expect('[true]', '[true]');
        Observer.Expect('[false]', '[false]');
        Observer.Expect('["true"]', '["true"]');
        Observer.Expect('["false"]', '["false"]');
        Observer.Expect('["True"]', '["True"]');
        Observer.Expect('["1"]', '["1"]');
        Observer.Expect('["0"]', '["0"]');
        Observer.Expect('[""]', '[""]');
        Observer.Expect('["x"]', '["x"]');
        Observer.Expect('["X"]', '["X"]');
        Observer.Expect('[1]', '[1]');
        Observer.Expect('[0]', '[0]');
        Observer.Expect('[null]', '[null]');
        Observer.Verify();
    end;

    // List of [JsonObject]: the same contents as the only member.
    [Test]
    procedure JsonObject_BooleansAndTexts_FindsTheSameContent()
    var
        Observer: Codeunit "Probe Observer";
        Contents: List of [Text];
    begin
        Initialize();
        Contents.Add('{"a":true}');
        Contents.Add('{"a":false}');
        Contents.Add('{"a":"true"}');
        Contents.Add('{"a":"false"}');
        Contents.Add('{"a":"True"}');
        Contents.Add('{"a":"1"}');
        Contents.Add('{"a":"0"}');
        Contents.Add('{"a":""}');
        Contents.Add('{"a":"x"}');
        Contents.Add('{"a":"X"}');
        Contents.Add('{"a":1}');
        Contents.Add('{"a":0}');
        Contents.Add('{"a":null}');
        Observer.Observe('{"a":true}', ObjHits(Contents, '{"a":true}'));
        Observer.Observe('{"a":false}', ObjHits(Contents, '{"a":false}'));
        Observer.Observe('{"a":"true"}', ObjHits(Contents, '{"a":"true"}'));
        Observer.Observe('{"a":"false"}', ObjHits(Contents, '{"a":"false"}'));
        Observer.Observe('{"a":"True"}', ObjHits(Contents, '{"a":"True"}'));
        Observer.Observe('{"a":"1"}', ObjHits(Contents, '{"a":"1"}'));
        Observer.Observe('{"a":"0"}', ObjHits(Contents, '{"a":"0"}'));
        Observer.Observe('{"a":""}', ObjHits(Contents, '{"a":""}'));
        Observer.Observe('{"a":"x"}', ObjHits(Contents, '{"a":"x"}'));
        Observer.Observe('{"a":"X"}', ObjHits(Contents, '{"a":"X"}'));
        Observer.Observe('{"a":1}', ObjHits(Contents, '{"a":1}'));
        Observer.Observe('{"a":0}', ObjHits(Contents, '{"a":0}'));
        Observer.Observe('{"a":null}', ObjHits(Contents, '{"a":null}'));
        Observer.Expect('{"a":true}', '{"a":true}');
        Observer.Expect('{"a":false}', '{"a":false}');
        Observer.Expect('{"a":"true"}', '{"a":"true"}');
        Observer.Expect('{"a":"false"}', '{"a":"false"}');
        Observer.Expect('{"a":"True"}', '{"a":"True"}');
        Observer.Expect('{"a":"1"}', '{"a":"1"}');
        Observer.Expect('{"a":"0"}', '{"a":"0"}');
        Observer.Expect('{"a":""}', '{"a":""}');
        Observer.Expect('{"a":"x"}', '{"a":"x"}');
        Observer.Expect('{"a":"X"}', '{"a":"X"}');
        Observer.Expect('{"a":1}', '{"a":1}');
        Observer.Expect('{"a":0}', '{"a":0}');
        Observer.Expect('{"a":null}', '{"a":null}');
        Observer.Verify();
    end;

    // a number that AL set against null in the lists of the other types, and the other way round.
    [Test]
    procedure Json_SetNumberAgainstNull_NotFound()
    var
        Observer: Codeunit "Probe Observer";
        V: JsonValue;
        A: JsonArray;
        O: JsonObject;
    begin
        Initialize();
        V.SetValue(1);
        A.Add(1);
        O.Add('a', 1);
        Observer.Observe('token, 1 vs null', TokPair(V.AsToken(), Tok('null')));
        Observer.Observe('token, null vs 1', TokPair(Tok('null'), V.AsToken()));
        Observer.Observe('value, null vs 1', ValPair(Val('null'), V));
        Observer.Observe('array, 1 vs null', ArrPair(A, Arr('[null]')));
        Observer.Observe('array, null vs 1', ArrPair(Arr('[null]'), A));
        Observer.Observe('object, 1 vs null', ObjPair(O, Obj('{"a":null}')));
        Observer.Observe('object, null vs 1', ObjPair(Obj('{"a":null}'), O));
        Observer.Expect('token, 1 vs null', '0');
        Observer.Expect('token, null vs 1', '0');
        Observer.Expect('value, null vs 1', '0');
        Observer.Expect('array, 1 vs null', '0');
        Observer.Expect('array, null vs 1', '0');
        Observer.Expect('object, 1 vs null', '0');
        Observer.Expect('object, null vs 1', '0');
        Observer.Verify();
    end;

    // a value that SetValue wrote from an Option holds the number of the option.
    [Test]
    procedure JsonValue_SetFromOption_FindsItsNumber()
    var
        Observer: Codeunit "Probe Observer";
        V: JsonValue;
        Choice: Option A,B,C;
    begin
        Initialize();
        Choice := Choice::B;
        V.SetValue(Choice);
        Observer.Observe('same variable', ValPair(V, V));
        Observer.Observe('option 1 vs read 1', ValPair(V, Val('1')));
        Observer.Observe('read 1 vs option 1', ValPair(Val('1'), V));
        Observer.Observe('option 1 vs 0', ValPair(V, Val('0')));
        Observer.Observe('option 1 vs 1.0', ValPair(V, Val('1.0')));
        Observer.Observe('option 1 vs "B"', ValPair(V, Val('"B"')));
        Observer.Expect('same variable', '1');
        Observer.Expect('option 1 vs read 1', '1');
        Observer.Expect('read 1 vs option 1', '1');
        Observer.Expect('option 1 vs 0', '0');
        Observer.Expect('option 1 vs 1.0', '0');
        Observer.Expect('option 1 vs "B"', '0');
        Observer.Verify();
    end;

    local procedure ObjPair(A: JsonObject; B: JsonObject): Text
    var
        L: List of [JsonObject];
    begin
        L.Add(A);
        exit(Format(L.IndexOf(B)));
    end;
}
