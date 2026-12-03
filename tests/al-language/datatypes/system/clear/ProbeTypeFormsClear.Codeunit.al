// Probe: Evaluate/Format of enums and DateFormula, InitValue of a DateFormula, Clear, CopyFilter, TableFilter,
// Format(Record) with FlowFilter / unloaded Blob, arrays of Option, ClientType and ExecutionMode members.
codeunit 56987 "Probe Type Forms Clear"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Clear_TemporaryRecordWithRows_ThenCount()
    var
        Temp: Record "Probe Ty Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Temp.Id := 1;
        Temp.Insert();
        Temp.Id := 2;
        Temp.Insert();
        Temp.SetRange(Id, 1);
        Observer.Observe('countBefore', Format(Temp.Count()));
        Clear(Temp);
        Observer.Observe('countAfter', Format(Temp.Count()));
        Observer.Observe('idAfter', Format(Temp.Id));
        Observer.Observe('filtersAfter', Temp.GetFilters());
        Observer.Observe('isTemporary', Format(Temp.IsTemporary()));
        Observer.Expect('countBefore', '1');
        Observer.Expect('countAfter', '2');
        Observer.Expect('idAfter', '0');
        Observer.Expect('filtersAfter', '');
        Observer.Expect('isTemporary', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Clear_ArrayPassedByVar_AndLocalArray()
    var
        Arr: array[3] of Integer;
        Txts: array[2] of Text;
        Observer: Codeunit "Probe Observer";
    begin
        Arr[1] := 5;
        Arr[2] := 6;
        Arr[3] := 7;
        ClearViaVar(Arr);
        Observer.Observe('afterVarClear', Format(Arr[1]) + ',' + Format(Arr[2]) + ',' + Format(Arr[3]));
        Txts[1] := 'a';
        Txts[2] := 'b';
        Clear(Txts);
        Observer.Observe('afterLocalClear', '[' + Txts[1] + '][' + Txts[2] + ']');
        Observer.Expect('afterVarClear', '0,0,0');
        Observer.Expect('afterLocalClear', '[][]');
        Observer.Verify();
    end;

    local procedure ClearViaVar(var A: array[3] of Integer)
    begin
        Clear(A);
    end;

    [Test]
    procedure Clear_JsonTypes_GiveFreshUnassigned()
    var
        Obj: JsonObject;
        Arr: JsonArray;
        Val: JsonValue;
        Tok: JsonToken;
        Observer: Codeunit "Probe Observer";
    begin
        Obj.Add('a', 1);
        Arr.Add(1);
        Val.SetValue(5);
        Tok := Obj.AsToken();
        Clear(Obj);
        Clear(Arr);
        Clear(Val);
        Clear(Tok);
        Observer.Observe('objText', Format(Obj));
        Observer.Observe('arrCount', Format(Arr.Count()));
        Observer.Observe('valIsNull', Format(Val.IsNull()));
        Observer.Observe('valIsUndefined', Format(Val.IsUndefined()));
        Observer.Observe('tokIsValue', Format(Tok.IsValue()));
        Observer.Observe('tokText', Format(Tok));
        Observer.Expect('objText', '{}');
        Observer.Expect('arrCount', '0');
        Observer.Expect('valIsNull', 'Yes');
        Observer.Expect('valIsUndefined', 'No');
        Observer.Expect('tokIsValue', 'Yes');
        Observer.Expect('tokText', 'null');
        Observer.Verify();
    end;
}
