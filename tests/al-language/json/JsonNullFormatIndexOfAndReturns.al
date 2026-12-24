// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/json/jsontoken-data-type
// Json variables (runner issue 11229), three rules:
//  - Format(X, 0, 9) of a JsonToken never used or holding a null raises; formats 0, 1 and 2 give 'null'.
//  - JsonArray.IndexOf of a JsonValue that Add put in the array answers the place of that element, not of an equal one.
//  - A write on a return value gives the variable a new node: the container keeps the old one. Add on a returned
//    JsonObject changes the node both share.
// Each write cell shows every variable as name=json@path.
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
codeunit 66824 "JN Json Null IndexOf Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        GTok: JsonToken;
        GVal: JsonValue;
        GObj: JsonObject;

    [Test]
    procedure T_Never_Var()
    var
        X: JsonToken;
        Out: Text;
    begin
        Out := ShwT(X);
        Assert.AreEqual('9=E<Standard format number 9 does not exist for the type ''JsonToken''.> 0=<null> 1=<null> 2=<null>', Out, 'T_Never_Var');
    end;

    [Test]
    procedure T_Read_Clone()
    var
        X: JsonToken;
        Y: JsonToken;
        Out: Text;
    begin
        if X.IsValue() then;
        Y := X.Clone();
        Out := ShwT(Y);
        Assert.AreEqual('9=E<Standard format number 9 does not exist for the type ''JsonToken''.> 0=<null> 1=<null> 2=<null>', Out, 'T_Read_Clone');
    end;

    [Test]
    procedure T_Rf1Null_Get()
    var
        X: JsonToken;
        O: JsonObject;
        M: JsonToken;
        Out: Text;
    begin
        X.ReadFrom('1');
        X.ReadFrom('null');
        O.Add('k', X);
        O.Get('k', M);
        Out := ShwT(M) + ' src ' + ShwT(X);
        Assert.AreEqual('9=E<Standard format number 9 does not exist for the type ''JsonToken''.> 0=<null> 1=<null> 2=<null> src 9=E<Standard format number 9 does not exist for the type ''JsonToken''.> 0=<null> 1=<null> 2=<null>', Out, 'T_Rf1Null_Get');
    end;

    [Test]
    procedure T_RfBad_Var()
    var
        X: JsonToken;
        Out: Text;
    begin
        if X.ReadFrom('{') then;
        Out := ShwT(X);
        Assert.AreEqual('9=E<Standard format number 9 does not exist for the type ''JsonToken''.> 0=<null> 1=<null> 2=<null>', Out, 'T_RfBad_Var');
    end;

    [Test]
    procedure I_Text_P2()
    var
        X: JsonValue;
        A: JsonArray;
        Out: Text;
    begin
        X.SetValue('b');
        A.Add('f1');
        A.Add('f2');
        A.Add(X);
        Out := 'i=' + Format(A.IndexOf(X));
        Assert.AreEqual('i=2', Out, 'I_Text_P2');
    end;

    [Test]
    procedure I_Dec_Eq1()
    var
        X: JsonValue;
        A: JsonArray;
        Out: Text;
    begin
        X.SetValue(1.5);
        A.Add('f1');
        A.Add(1.5);
        A.Add(X);
        Out := 'i=' + Format(A.IndexOf(X));
        Assert.AreEqual('i=2', Out, 'I_Dec_Eq1');
    end;

    [Test]
    procedure I_Null_P2()
    var
        X: JsonValue;
        A: JsonArray;
        Out: Text;
    begin
        X.SetValueToNull();
        A.Add('f1');
        A.Add('f2');
        A.Add(X);
        Out := 'i=' + Format(A.IndexOf(X));
        Assert.AreEqual('i=2', Out, 'I_Null_P2');
    end;

    [Test]
    procedure I_Undef_P2()
    var
        X: JsonValue;
        A: JsonArray;
        Out: Text;
    begin
        X.SetValueToUndefined();
        A.Add('f1');
        A.Add('f2');
        A.Add(X);
        Out := 'i=' + Format(A.IndexOf(X));
        Assert.AreEqual('i=2', Out, 'I_Undef_P2');
    end;

    [Test]
    procedure I_Date_P2()
    var
        X: JsonValue;
        A: JsonArray;
        Out: Text;
    begin
        X.SetValue(20240102D);
        A.Add('f1');
        A.Add('f2');
        A.Add(X);
        Out := 'i=' + Format(A.IndexOf(X));
        Assert.AreEqual('i=2', Out, 'I_Date_P2');
    end;

    [Test]
    procedure W_Tok_MemGet_Rf()
    var
        R: JsonObject;
        Out: Text;
    begin
        Clear(GTok);
        Clear(GVal);
        Clear(GObj);
        R.Add('k', 'b');
        R.Get('k', GTok);
        GetTok().ReadFrom('"m"');
        Out := 'G=' + TT(GTok) + ' ; R=' + TOb(R);
        Assert.AreEqual('G="m"@ ; R={"k":"b"}@', Out, 'W_Tok_MemGet_Rf');
    end;

    [Test]
    procedure W_Val_MemGet_SetV()
    var
        R: JsonObject;
        T: JsonToken;
        Out: Text;
    begin
        Clear(GTok);
        Clear(GVal);
        Clear(GObj);
        R.Add('k', 'b');
        R.Get('k', T);
        GVal := T.AsValue();
        GetVal().SetValue('m');
        Out := 'G=' + TV(GVal) + ' ; R=' + TOb(R);
        Assert.AreEqual('G="m"@ ; R={"k":"b"}@', Out, 'W_Val_MemGet_SetV');
    end;

    [Test]
    procedure W_Obj_MemGet_Add()
    var
        R: JsonObject;
        T: JsonToken;
        Out: Text;
    begin
        Clear(GTok);
        Clear(GVal);
        Clear(GObj);
        R.ReadFrom('{"k":{"a":1}}');
        R.Get('k', T);
        GObj := T.AsObject();
        GetObj().Add('m', 1);
        Out := 'G=' + TOb(GObj) + ' ; R=' + TOb(R);
        Assert.AreEqual('G={"a":1,"m":1}@k ; R={"k":{"a":1,"m":1}}@', Out, 'W_Obj_MemGet_Add');
    end;

    [Test]
    procedure W_List_MemGet_Rf()
    var
        R: JsonObject;
        S: JsonToken;
        L: List of [JsonToken];
        Out: Text;
    begin
        Clear(GTok);
        Clear(GVal);
        Clear(GObj);
        R.Add('k', 'b');
        R.Get('k', S);
        L.Add(S);
        L.Get(1).ReadFrom('"m"');
        Out := 'S=' + TT(S) + ' ; C=' + TT(L.Get(1)) + ' ; R=' + TOb(R);
        Assert.AreEqual('S="m"@ ; C="m"@ ; R={"k":"b"}@', Out, 'W_List_MemGet_Rf');
    end;

    local procedure ShwT(X: JsonToken): Text
    begin
        exit('9=' + FT(X, 9) + ' 0=' + FT(X, 0) + ' 1=' + FT(X, 1) + ' 2=' + FT(X, 2));
    end;

    local procedure GetTok(): JsonToken
    begin
        exit(GTok);
    end;

    local procedure GetVal(): JsonValue
    begin
        exit(GVal);
    end;

    local procedure GetObj(): JsonObject
    begin
        exit(GObj);
    end;

    local procedure TT(X: JsonToken): Text
    var
        R: Text;
    begin
        X.WriteTo(R);
        exit(R + '@' + X.Path());
    end;

    local procedure TV(X: JsonValue): Text
    var
        R: Text;
    begin
        X.WriteTo(R);
        exit(R + '@' + X.Path());
    end;

    local procedure TOb(X: JsonObject): Text
    var
        R: Text;
    begin
        X.WriteTo(R);
        exit(R + '@' + X.Path());
    end;

    local procedure FT(X: JsonToken; N: Integer): Text
    var
        R: Text;
    begin
        if TryT(X, N, R) then
            exit('<' + R + '>');
        exit('E<' + GetLastErrorText() + '>');
    end;

    [TryFunction]
    local procedure TryT(X: JsonToken; N: Integer; var R: Text)
    begin
        R := Format(X, 0, N);
    end;
}
