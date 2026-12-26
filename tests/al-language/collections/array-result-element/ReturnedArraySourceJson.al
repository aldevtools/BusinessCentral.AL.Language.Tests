// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67076 "COL RAX T Json 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure JObj_Echo2_ReadFrom()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoObj2(G)[1, 1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JObj_Row_ReadFrom()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoObj1(G[1])[1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JObj_Echo1_ReadFrom()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].Add('a', 1); P.EchoObj1(O)[1].ReadFrom('{"x":1}'); O[1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JObj_Var2_ReadFrom()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoVarObj2(G)[1, 1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"x":1}/');
    end;

    [Test]
    procedure JObj_Echo2_Change()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoObj2(G)[1, 1].Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JObj_Row_Change()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoObj1(G[1])[1].Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JObj_Echo1_Change()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].Add('a', 1); P.EchoObj1(O)[1].Add('k', 2); O[1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JObj_Var2_Change()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); P.EchoVarObj2(G)[1, 1].Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JObj_Clear2()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); Clear(G[1, 1]); G[1, 1].WriteTo(T); Rd(T); P.EchoVarObj2(G)[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/{"a":1}/');
    end;

    [Test]
    procedure JArr_Echo2_ReadFrom()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoArr2(G)[1, 1].ReadFrom('[1]'); G[1, 1].WriteTo(T); Rd(T);
        Want('[5]/');
    end;

    [Test]
    procedure JArr_Row_ReadFrom()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoArr1(G[1])[1].ReadFrom('[1]'); G[1, 1].WriteTo(T); Rd(T);
        Want('[5]/');
    end;

    [Test]
    procedure JArr_Echo1_ReadFrom()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].Add(5); P.EchoArr1(O)[1].ReadFrom('[1]'); O[1].WriteTo(T); Rd(T);
        Want('[5]/');
    end;

    [Test]
    procedure JArr_Var2_ReadFrom()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoVarArr2(G)[1, 1].ReadFrom('[1]'); G[1, 1].WriteTo(T); Rd(T);
        Want('[1]/');
    end;

    [Test]
    procedure JArr_Echo2_Change()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoArr2(G)[1, 1].Add(7); G[1, 1].WriteTo(T); Rd(T);
        Want('[5,7]/');
    end;

    [Test]
    procedure JArr_Row_Change()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoArr1(G[1])[1].Add(7); G[1, 1].WriteTo(T); Rd(T);
        Want('[5,7]/');
    end;

    [Test]
    procedure JArr_Echo1_Change()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].Add(5); P.EchoArr1(O)[1].Add(7); O[1].WriteTo(T); Rd(T);
        Want('[5,7]/');
    end;

    [Test]
    procedure JArr_Var2_Change()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); P.EchoVarArr2(G)[1, 1].Add(7); G[1, 1].WriteTo(T); Rd(T);
        Want('[5,7]/');
    end;

    [Test]
    procedure JArr_Clear2()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); Clear(G[1, 1]); G[1, 1].WriteTo(T); Rd(T); P.EchoVarArr2(G)[1, 1].WriteTo(T); Rd(T);
        Want('[5]/[5]/');
    end;

    [Test]
    procedure JArr_ClearW2()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); Clear(G); G[1, 1].WriteTo(T); Rd(T);
        Want('[5]/');
    end;

    [Test]
    procedure JVal_Echo2_ReadFrom()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVal2(G)[1, 1].ReadFrom('8'); G[1, 1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Row_ReadFrom()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVal1(G[1])[1].ReadFrom('8'); G[1, 1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Echo1_ReadFrom()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].SetValue(5); P.EchoVal1(O)[1].ReadFrom('8'); O[1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Var2_ReadFrom()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVarVal2(G)[1, 1].ReadFrom('8'); G[1, 1].WriteTo(T); Rd(T);
        Want('8/');
    end;

    [Test]
    procedure JVal_Echo2_Change()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVal2(G)[1, 1].SetValue(9); G[1, 1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Row_Change()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVal1(G[1])[1].SetValue(9); G[1, 1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Echo1_Change()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].SetValue(5); P.EchoVal1(O)[1].SetValue(9); O[1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JVal_Var2_Change()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); P.EchoVarVal2(G)[1, 1].SetValue(9); G[1, 1].WriteTo(T); Rd(T);
        Want('9/');
    end;

    [Test]
    procedure JVal_Clear2()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); Clear(G[1, 1]); G[1, 1].WriteTo(T); Rd(T); P.EchoVarVal2(G)[1, 1].WriteTo(T); Rd(T);
        Want('5/5/');
    end;

    [Test]
    procedure JVal_ClearW2()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); Clear(G); G[1, 1].WriteTo(T); Rd(T);
        Want('5/');
    end;

    [Test]
    procedure JTok_Echo2_ReadFrom()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoTok2(G)[1, 1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JTok_Row_ReadFrom()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoTok1(G[1])[1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JTok_Echo1_ReadFrom()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].ReadFrom('{"a":1}'); P.EchoTok1(O)[1].ReadFrom('{"x":1}'); O[1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JTok_Var2_ReadFrom()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoVarTok2(G)[1, 1].ReadFrom('{"x":1}'); G[1, 1].WriteTo(T); Rd(T);
        Want('{"x":1}/');
    end;

    [Test]
    procedure JTok_Echo2_Change()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoTok2(G)[1, 1].AsObject().Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JTok_Row_Change()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoTok1(G[1])[1].AsObject().Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JTok_Echo1_Change()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        O[1].ReadFrom('{"a":1}'); P.EchoTok1(O)[1].AsObject().Add('k', 2); O[1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JTok_Var2_Change()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); P.EchoVarTok2(G)[1, 1].AsObject().Add('k', 2); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/');
    end;

    [Test]
    procedure JTok_Clear2()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); Clear(G[1, 1]); G[1, 1].WriteTo(T); Rd(T); P.EchoVarTok2(G)[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/{"a":1}/');
    end;

    [Test]
    procedure JTok_ClearW2()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); Clear(G); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    local procedure Want(BC: Text)
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(BC, S, 'what BC gives');
    end;

    local procedure Rd(T: Text)
    begin
        S += T + '/';
    end;

    local procedure Ask()
    var
        Pub: Codeunit "COL RAX Pub";
    begin
        S += '<' + Pub.Ask() + '>/';
    end;

    local procedure Kind(V: Variant): Text
    begin
        case true of
            V.IsInteger():
                exit('Integer:' + Format(V));
            V.IsRecord():
                exit('Record:' + NameOf(V));
            V.IsCodeunit():
                exit('Codeunit');
            Format(V) = '':
                exit('empty');
        end;
        exit('other:' + Format(V));
    end;

    local procedure NameOf(V: Variant): Text
    var
        Rec: Record "COL RAX Rec";
    begin
        Rec := V;
        exit(Rec.Name);
    end;

    local procedure ClearVarParam(var A: array[3] of Variant)
    begin
        Clear(A);
    end;

    local procedure ClearByValue(A: array[3] of Variant)
    begin
        Clear(A);
    end;
}

codeunit 67078 "COL RAX T Json 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure JObj_Bv2_ReadFrom()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); Rd(P.BvObj2(G, 1)); G[1, 1].WriteTo(T); Rd(T);
        Want('{"x":1}/{"a":1}/');
    end;

    [Test]
    procedure JObj_Bv2_Change()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); Rd(P.BvObj2(G, 2)); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/{"a":1,"k":2}/');
    end;

    [Test]
    procedure JObj_ClearW2()
    var
        G: array[2, 2] of JsonObject; O: array[2] of JsonObject; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add('a', 1); Clear(G); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1}/');
    end;

    [Test]
    procedure JArr_Bv2_ReadFrom()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); Rd(P.BvArr2(G, 1)); G[1, 1].WriteTo(T); Rd(T);
        Want('[1]/[5]/');
    end;

    [Test]
    procedure JArr_Bv2_Change()
    var
        G: array[2, 2] of JsonArray; O: array[2] of JsonArray; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].Add(5); Rd(P.BvArr2(G, 2)); G[1, 1].WriteTo(T); Rd(T);
        Want('[5,7]/[5,7]/');
    end;

    [Test]
    procedure JVal_Bv2_ReadFrom()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); Rd(P.BvVal2(G, 1)); G[1, 1].WriteTo(T); Rd(T);
        Want('8/5/');
    end;

    [Test]
    procedure JVal_Bv2_Change()
    var
        G: array[2, 2] of JsonValue; O: array[2] of JsonValue; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].SetValue(5); Rd(P.BvVal2(G, 2)); G[1, 1].WriteTo(T); Rd(T);
        Want('9/5/');
    end;

    [Test]
    procedure JTok_Bv2_ReadFrom()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); Rd(P.BvTok2(G, 1)); G[1, 1].WriteTo(T); Rd(T);
        Want('{"x":1}/{"a":1}/');
    end;

    [Test]
    procedure JTok_Bv2_Change()
    var
        G: array[2, 2] of JsonToken; O: array[2] of JsonToken; P: Codeunit "COL RAX Json"; T: Text;
    begin
        S := '';
        G[1, 1].ReadFrom('{"a":1}'); Rd(P.BvTok2(G, 2)); G[1, 1].WriteTo(T); Rd(T);
        Want('{"a":1,"k":2}/{"a":1,"k":2}/');
    end;

    local procedure Want(BC: Text)
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(BC, S, 'what BC gives');
    end;

    local procedure Rd(T: Text)
    begin
        S += T + '/';
    end;

    local procedure Ask()
    var
        Pub: Codeunit "COL RAX Pub";
    begin
        S += '<' + Pub.Ask() + '>/';
    end;

    local procedure Kind(V: Variant): Text
    begin
        case true of
            V.IsInteger():
                exit('Integer:' + Format(V));
            V.IsRecord():
                exit('Record:' + NameOf(V));
            V.IsCodeunit():
                exit('Codeunit');
            Format(V) = '':
                exit('empty');
        end;
        exit('other:' + Format(V));
    end;

    local procedure NameOf(V: Variant): Text
    var
        Rec: Record "COL RAX Rec";
    begin
        Rec := V;
        exit(Rec.Name);
    end;

    local procedure ClearVarParam(var A: array[3] of Variant)
    begin
        Clear(A);
    end;

    local procedure ClearByValue(A: array[3] of Variant)
    begin
        Clear(A);
    end;
}
