// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-listresources-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-getresourceasjson-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the resources in session/res/nrs (13 files, listed in "LT NRS Facts".Mine); install codeunit
//   "LT G1S Main Install" (98482, G1sInstallSessionTests.al) calls "LT NRS Facts".StoreAll('company') from OnInstallAppPerCompany.
// Probe (al-runner issues 6924 and 9817): what NavApp.ListResources, GetResourceAsJson, GetResourceAsText and GetResource return for the
//   running app's own resources, in a test session and in the app's install code (OnInstallAppPerCompany).
//   - ListResources returns names relative to the resource folder, with the subfolder path and '/' (nrs/sub/d.yaml). The filter is matched
//     case-sensitively against that full name; '*' also matches '/', '?' is not a wildcard, a backslash does not match '/', the folder
//     prefix of the resource folder (session/res) is not part of the name. A filter without a wildcard and without the subfolder
//     ('a.yaml') still finds 'nrs/a.yaml'. No filter, '' and '*' give the same list in the same order.
//   - The ORDER of the list is not stable: a standalone measurement gave two different orders for the same app in two service tier runs.
//     Within one session a filtered list keeps the order of the full list. So the tests assert membership (in the fixed order of
//     "LT NRS Facts".Mine), the count, and the relations, never the order.
//   - GetResourceAsJson returns the object of a JSON object resource; WriteTo gives it back compact, 1e3 as 1000.0, a 20-digit integer
//     unchanged, a duplicate key keeps its first position with the last value. A JSON array, a scalar, a file with a UTF-8 byte order mark
//     (also with TextEncoding::UTF8) and a YAML file raise 'The data does not represent a valid JSON token.' (InvalidJsonData).
//   - The install code sees the same values as the test session; NavApp.IsInstalling is true there.
// Measured first with a standalone app (same files at the top of its resource folder) on BC 29.0, then with this case on BC 29.0
//   (local BC on Linux); the CI run of the pull request confirms 27, 28 and 29.
// local object: ids 78030 - 78032 and the prefix "LT NRS" are free in the whole tree and on the open corpus branches.
// BC versions: 27 - 29

table 78030 "LT NRS Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Phase; Text[30]) { }
        field(2; Fact; Text[50]) { }
        field(3; Value; Text[2048]) { }
    }

    keys
    {
        key(PK; Phase, Fact) { Clustered = true; }
    }
}

codeunit 78031 "LT NRS Facts"
{
    // Called from install code: nothing here may raise. Every NavApp call runs in a TryFunction that writes nothing;
    // the only write is `if Insert() then;` into the DataPerCompany = false table "LT NRS Log".
    procedure StoreAll(Phase: Text[30])
    var
        Log: Record "LT NRS Log";
        Name: Text;
    begin
        foreach Name in Names() do begin
            Log.Init();
            Log.Phase := Phase;
            Log.Fact := CopyStr(Name, 1, MaxStrLen(Log.Fact));
            Log.Value := CopyStr(Fact(Name), 1, MaxStrLen(Log.Value));
            if Log.Insert() then;
        end;
    end;

    procedure Names(): List of [Text]
    var
        L: List of [Text];
    begin
        L.Add('list()');
        L.Add('list(empty)');
        L.Add('list(*)');
        L.Add('list(*.yaml)');
        L.Add('list(*.YAML)');
        L.Add('list(*yaml)');
        L.Add('list(*.xml)');
        L.Add('list(*/*.yaml)');
        L.Add('list(nrs/*)');
        L.Add('list(nrs/*.json)');
        L.Add('list(nrs/sub/*)');
        L.Add('list(nrs/sub/*.yaml)');
        L.Add('list(nrs/sub/deep/*)');
        L.Add('list(nrs*)');
        L.Add('list(NRS/*)');
        L.Add('list(nrs\*)');
        L.Add('list(nrs/a.yaml)');
        L.Add('list(nrs/A.yaml)');
        L.Add('list(nrs/?.yaml)');
        L.Add('list(nrs/a.yam?)');
        L.Add('list(a.yaml)');
        L.Add('list(session/res/nrs/*)');
        L.Add('list(*.xyz)');
        L.Add('order(empty)');
        L.Add('order(*)');
        L.Add('order(*.yaml)');
        L.Add('order(nrs/*)');
        L.Add('order(nrs/sub/*)');
        L.Add('json(nrs/obj.json)');
        L.Add('json(nrs/dup.json)');
        L.Add('json(nrs/emptyobj.json)');
        L.Add('json(nrs/bom.json)');
        L.Add('json(nrs/bom.json,utf8)');
        L.Add('json(nrs/arr.json)');
        L.Add('json(nrs/scalar.json)');
        L.Add('json(nrs/a.yaml)');
        L.Add('json(nrs/sub/deep/f.yaml)');
        L.Add('numbers(nrs/obj.json)');
        L.Add('text(nrs/obj.json)');
        L.Add('text(nrs/arr.json)');
        L.Add('text(nrs/bom.json,utf8)');
        L.Add('stream(nrs/obj.json)');
        L.Add('stream(nrs/sub/d.yaml)');
        L.Add('isinstalling');
        exit(L);
    end;

    procedure Fact(Name: Text): Text
    var
        Arg: Text;
        Kind: Text;
    begin
        if Name = 'isinstalling' then
            exit(Format(NavApp.IsInstalling()));
        if Name = 'list()' then
            exit(ListAll());
        Kind := CopyStr(Name, 1, StrPos(Name, '(') - 1);
        Arg := CopyStr(Name, StrPos(Name, '(') + 1);
        Arg := CopyStr(Arg, 1, StrLen(Arg) - 1);
        if Arg = 'empty' then
            Arg := '';
        case Kind of
            'list':
                exit(List(Arg));
            'order':
                exit(Order(Arg));
            'json':
                exit(Json(Arg));
            'numbers':
                exit(Numbers(Arg));
            'text':
                exit(AsText(Arg));
            'stream':
                exit(Stream(Arg));
        end;
        exit('unknown fact');
    end;

    // The resources this file adds, in a fixed order. The app has other resources (session/res); filters that reach them
    // report them only as a count of names outside this list, or not at all (no filter, '' and '*').
    local procedure Mine(): List of [Text]
    var
        L: List of [Text];
    begin
        L.Add('nrs/a.yaml');
        L.Add('nrs/b.yaml');
        L.Add('nrs/Upper.YAML');
        L.Add('nrs/c.xml');
        L.Add('nrs/obj.json');
        L.Add('nrs/dup.json');
        L.Add('nrs/emptyobj.json');
        L.Add('nrs/bom.json');
        L.Add('nrs/arr.json');
        L.Add('nrs/scalar.json');
        L.Add('nrs/sub/d.yaml');
        L.Add('nrs/sub/e.xml');
        L.Add('nrs/sub/deep/f.yaml');
        exit(L);
    end;

    local procedure Members(Names: List of [Text]; WithOthers: Boolean): Text
    var
        Candidate: Text;
        Name: Text;
        R: Text;
        Others: Integer;
    begin
        foreach Candidate in Mine() do
            if Names.Contains(Candidate) then
                R += '[' + Candidate + ']';
        foreach Name in Names do
            if not Mine().Contains(Name) then
                Others += 1;
        if WithOthers then
            exit('count=' + Format(Names.Count()) + ' others=' + Format(Others) + ' ' + R);
        exit('mine=' + R);
    end;

    local procedure ListAll(): Text
    var
        Names: List of [Text];
    begin
        if not TryListAll(Names) then
            exit(Err());
        exit(Members(Names, false));
    end;

    local procedure List(Filter: Text): Text
    var
        Names: List of [Text];
    begin
        if not TryList(Filter, Names) then
            exit(Err());
        exit(Members(Names, (Filter <> '') and (Filter <> '*')));
    end;

    // The order relation in one session: for '' and '*', the same list as ListResources() in the same order;
    // for the other filters, whether the list is a subsequence of ListResources() (same relative order).
    local procedure Order(Filter: Text): Text
    var
        All: List of [Text];
        Filtered: List of [Text];
        I: Integer;
        J: Integer;
    begin
        if not TryListAll(All) then
            exit(Err());
        if not TryList(Filter, Filtered) then
            exit(Err());
        if (Filter = '') or (Filter = '*') then begin
            if All.Count() <> Filtered.Count() then
                exit('different count');
            for I := 1 to All.Count() do
                if All.Get(I) <> Filtered.Get(I) then
                    exit('different at ' + Format(I));
            exit('same list, same order');
        end;
        J := 1;
        for I := 1 to All.Count() do
            if J <= Filtered.Count() then
                if All.Get(I) = Filtered.Get(J) then
                    J += 1;
        if J > Filtered.Count() then
            exit('subsequence of ListResources()');
        exit('not a subsequence');
    end;

    local procedure Json(Arg: Text): Text
    var
        J: JsonObject;
        T: Text;
    begin
        if Arg.EndsWith(',utf8') then begin
            if not TryJsonUtf8(Arg.Replace(',utf8', ''), J) then
                exit(Err());
        end else
            if not TryJson(Arg, J) then
                exit(Err());
        J.WriteTo(T);
        exit('ok keys=' + Format(J.Keys().Count()) + ' ' + T);
    end;

    local procedure Numbers(Arg: Text): Text
    var
        J: JsonObject;
        Tok: JsonToken;
        R: Text;
    begin
        if not TryJson(Arg, J) then
            exit(Err());
        J.Get('dec', Tok);
        R += 'dec=' + Format(Tok.AsValue().AsDecimal(), 0, 9);
        J.Get('exp', Tok);
        R += ';exp=' + Format(Tok.AsValue().AsDecimal(), 0, 9);
        J.Get('big', Tok);
        R += ';big=' + Format(Tok.AsValue().AsDecimal(), 0, 9);
        J.Get('n', Tok);
        R += ';n=' + Format(Tok.AsValue().AsInteger());
        J.Get('nul', Tok);
        R += ';nul.IsNull=' + Format(Tok.AsValue().IsNull());
        J.Get('t', Tok);
        R += ';t=' + Format(Tok.AsValue().AsBoolean());
        J.Get('nested', Tok);
        R += ';nested.IsObject=' + Format(Tok.IsObject());
        J.Get('arr', Tok);
        R += ';arr.Count=' + Format(Tok.AsArray().Count());
        exit(R);
    end;

    local procedure AsText(Arg: Text): Text
    var
        T: Text;
        First: Integer;
    begin
        if Arg.EndsWith(',utf8') then begin
            if not TryTextUtf8(Arg.Replace(',utf8', ''), T) then
                exit(Err());
        end else
            if not TryText(Arg, T) then
                exit(Err());
        if T = '' then
            exit('ok len=0');
        First := T[1];
        exit('ok len=' + Format(StrLen(T)) + ' first=' + Format(First) + ' rest=' + CopyStr(T, 2));
    end;

    local procedure Stream(Arg: Text): Text
    var
        T: Text;
    begin
        if not TryStream(Arg, T) then
            exit(Err());
        exit('ok ' + T);
    end;

    local procedure Err(): Text
    var
        R: Text;
    begin
        R := 'error ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        ClearLastError();
        exit(R);
    end;

    [TryFunction]
    local procedure TryListAll(var Names: List of [Text])
    begin
        Names := NavApp.ListResources();
    end;

    [TryFunction]
    local procedure TryList(Filter: Text; var Names: List of [Text])
    begin
        Names := NavApp.ListResources(Filter);
    end;

    [TryFunction]
    local procedure TryJson(Name: Text; var J: JsonObject)
    begin
        J := NavApp.GetResourceAsJson(Name);
    end;

    [TryFunction]
    local procedure TryJsonUtf8(Name: Text; var J: JsonObject)
    begin
        J := NavApp.GetResourceAsJson(Name, TextEncoding::UTF8);
    end;

    [TryFunction]
    local procedure TryText(Name: Text; var T: Text)
    begin
        T := NavApp.GetResourceAsText(Name);
    end;

    [TryFunction]
    local procedure TryTextUtf8(Name: Text; var T: Text)
    begin
        T := NavApp.GetResourceAsText(Name, TextEncoding::UTF8);
    end;

    // Each line read with ReadText, closed with '|'.
    [TryFunction]
    local procedure TryStream(Name: Text; var T: Text)
    var
        InS: InStream;
        Line: Text;
    begin
        NavApp.GetResource(Name, InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            T += Line + '|';
        end;
    end;
}

codeunit 78032 "LT NRS Resource Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ListResources_All_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'list1');
        Observer.Expect('list()', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(empty)', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*)', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_GlobalFilters_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'list2');
        Observer.Expect('list(*.yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.YAML)', 'count=1 others=0 [nrs/Upper.YAML]');
        Observer.Expect('list(*yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.xml)', 'count=2 others=0 [nrs/c.xml][nrs/sub/e.xml]');
        Observer.Expect('list(*/*.yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.xyz)', 'count=0 others=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_PathFilters_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'list3');
        Observer.Expect('list(nrs/*)', 'count=13 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/*.json)', 'count=6 others=0 [nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json]');
        Observer.Expect('list(nrs/sub/*)', 'count=3 others=0 [nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/sub/*.yaml)', 'count=2 others=0 [nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/sub/deep/*)', 'count=1 others=0 [nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs*)', 'count=13 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(NRS/*)', 'count=0 others=0 ');
        Observer.Expect('list(nrs\*)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/a.yaml)', 'count=1 others=0 [nrs/a.yaml]');
        Observer.Expect('list(nrs/A.yaml)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/?.yaml)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/a.yam?)', 'count=0 others=0 ');
        Observer.Expect('list(a.yaml)', 'count=1 others=0 [nrs/a.yaml]');
        Observer.Expect('list(session/res/nrs/*)', 'count=0 others=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_Order_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'order');
        Observer.Expect('order(empty)', 'same list, same order');
        Observer.Expect('order(*)', 'same list, same order');
        Observer.Expect('order(*.yaml)', 'subsequence of ListResources()');
        Observer.Expect('order(nrs/*)', 'subsequence of ListResources()');
        Observer.Expect('order(nrs/sub/*)', 'subsequence of ListResources()');
        Observer.Verify();
    end;

    [Test]
    procedure GetResourceAsJson_Values_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'json');
        ObserveKind(Observer, 'numbers');
        Observer.Expect('json(nrs/obj.json)', 'ok keys=11 {"name":"x","n":1,"dec":1.5,"exp":1000.0,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}');
        Observer.Expect('json(nrs/dup.json)', 'ok keys=3 {"k":2,"b":0,"a":0}');
        Observer.Expect('json(nrs/emptyobj.json)', 'ok keys=0 {}');
        Observer.Expect('json(nrs/bom.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/bom.json,utf8)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/arr.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/scalar.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/a.yaml)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/sub/deep/f.yaml)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('numbers(nrs/obj.json)', 'dec=1.5;exp=1000;big=123456789012345;n=1;nul.IsNull=Yes;t=Yes;nested.IsObject=Yes;arr.Count=3');
        Observer.Verify();
    end;

    [Test]
    procedure GetResourceAsText_Stream_TestSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveKind(Observer, 'text');
        ObserveKind(Observer, 'stream');
        ObserveKind(Observer, 'isinstalling');
        Observer.Expect('text(nrs/obj.json)', 'ok len=165 first=123 rest="name":"x","n":1,"dec":1.5,"exp":1e3,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}');
        Observer.Expect('text(nrs/arr.json)', 'ok len=13 first=91 rest=1,2,{"a":1}]');
        Observer.Expect('text(nrs/bom.json,utf8)', 'ok len=10 first=65279 rest={"x":"ä"}');
        Observer.Expect('stream(nrs/obj.json)', 'ok {"name":"x","n":1,"dec":1.5,"exp":1e3,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}|');
        Observer.Expect('stream(nrs/sub/d.yaml)', 'ok d: 1|');
        Observer.Expect('isinstalling', 'No');
        Observer.Verify();
    end;

    // What OnInstallAppPerCompany stored (first company), fact by fact.
    [Test]
    procedure ListResources_All_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'list1');
        Observer.Expect('list()', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(empty)', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*)', 'mine=[nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_GlobalFilters_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'list2');
        Observer.Expect('list(*.yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.YAML)', 'count=1 others=0 [nrs/Upper.YAML]');
        Observer.Expect('list(*yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.xml)', 'count=2 others=0 [nrs/c.xml][nrs/sub/e.xml]');
        Observer.Expect('list(*/*.yaml)', 'count=4 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(*.xyz)', 'count=0 others=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_PathFilters_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'list3');
        Observer.Expect('list(nrs/*)', 'count=13 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/*.json)', 'count=6 others=0 [nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json]');
        Observer.Expect('list(nrs/sub/*)', 'count=3 others=0 [nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/sub/*.yaml)', 'count=2 others=0 [nrs/sub/d.yaml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs/sub/deep/*)', 'count=1 others=0 [nrs/sub/deep/f.yaml]');
        Observer.Expect('list(nrs*)', 'count=13 others=0 [nrs/a.yaml][nrs/b.yaml][nrs/Upper.YAML][nrs/c.xml][nrs/obj.json][nrs/dup.json][nrs/emptyobj.json][nrs/bom.json][nrs/arr.json][nrs/scalar.json][nrs/sub/d.yaml][nrs/sub/e.xml][nrs/sub/deep/f.yaml]');
        Observer.Expect('list(NRS/*)', 'count=0 others=0 ');
        Observer.Expect('list(nrs\*)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/a.yaml)', 'count=1 others=0 [nrs/a.yaml]');
        Observer.Expect('list(nrs/A.yaml)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/?.yaml)', 'count=0 others=0 ');
        Observer.Expect('list(nrs/a.yam?)', 'count=0 others=0 ');
        Observer.Expect('list(a.yaml)', 'count=1 others=0 [nrs/a.yaml]');
        Observer.Expect('list(session/res/nrs/*)', 'count=0 others=0 ');
        Observer.Verify();
    end;

    [Test]
    procedure ListResources_Order_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'order');
        Observer.Expect('order(empty)', 'same list, same order');
        Observer.Expect('order(*)', 'same list, same order');
        Observer.Expect('order(*.yaml)', 'subsequence of ListResources()');
        Observer.Expect('order(nrs/*)', 'subsequence of ListResources()');
        Observer.Expect('order(nrs/sub/*)', 'subsequence of ListResources()');
        Observer.Verify();
    end;

    [Test]
    procedure GetResourceAsJson_Values_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'json');
        ObserveInstalled(Observer, 'numbers');
        Observer.Expect('json(nrs/obj.json)', 'ok keys=11 {"name":"x","n":1,"dec":1.5,"exp":1000.0,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}');
        Observer.Expect('json(nrs/dup.json)', 'ok keys=3 {"k":2,"b":0,"a":0}');
        Observer.Expect('json(nrs/emptyobj.json)', 'ok keys=0 {}');
        Observer.Expect('json(nrs/bom.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/bom.json,utf8)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/arr.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/scalar.json)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/a.yaml)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('json(nrs/sub/deep/f.yaml)', 'error InvalidJsonData: The data does not represent a valid JSON token.');
        Observer.Expect('numbers(nrs/obj.json)', 'dec=1.5;exp=1000;big=123456789012345;n=1;nul.IsNull=Yes;t=Yes;nested.IsObject=Yes;arr.Count=3');
        Observer.Verify();
    end;

    [Test]
    procedure GetResourceAsText_Stream_InstallPerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstalled(Observer, 'text');
        ObserveInstalled(Observer, 'stream');
        ObserveInstalled(Observer, 'isinstalling');
        Observer.Expect('text(nrs/obj.json)', 'ok len=165 first=123 rest="name":"x","n":1,"dec":1.5,"exp":1e3,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}');
        Observer.Expect('text(nrs/arr.json)', 'ok len=13 first=91 rest=1,2,{"a":1}]');
        Observer.Expect('text(nrs/bom.json,utf8)', 'ok len=10 first=65279 rest={"x":"ä"}');
        Observer.Expect('stream(nrs/obj.json)', 'ok {"name":"x","n":1,"dec":1.5,"exp":1e3,"big":123456789012345,"huge":12345678901234567890,"t":true,"f":false,"nul":null,"arr":[1,"two",{"k":3}],"nested":{"z":1,"a":2}}|');
        Observer.Expect('stream(nrs/sub/d.yaml)', 'ok d: 1|');
        Observer.Expect('isinstalling', 'Yes');
        Observer.Verify();
    end;

    // The relation: which facts of the install code differ from the test session.
    [Test]
    procedure InstallPerCompany_SameAsTestSession()
    var
        Observer: Codeunit "Probe Observer";
        Facts: Codeunit "LT NRS Facts";
        Log: Record "LT NRS Log";
        Name: Text;
        Differ: Text;
        Missing: Integer;
    begin
        foreach Name in Facts.Names() do
            if not Log.Get('company', CopyStr(Name, 1, MaxStrLen(Log.Fact))) then
                Missing += 1
            else
                if Log.Value <> Facts.Fact(Name) then
                    Differ += '[' + Name + ']';
        Observer.Observe('facts without an install row', Format(Missing));
        Observer.Observe('facts that differ', Differ);
        Observer.Expect('facts without an install row', '0');
        Observer.Expect('facts that differ', '[isinstalling]');
        Observer.Verify();
    end;

    // 'list1': no filter, '' and '*'; 'list2': the other filters that start with '*'; 'list3': the filters with a path.
    local procedure InKind(Name: Text; Kind: Text): Boolean
    begin
        case Kind of
            'list1':
                exit(Name in ['list()', 'list(empty)', 'list(*)']);
            'list2':
                exit(Name.StartsWith('list(*') and (Name <> 'list(*)'));
            'list3':
                exit(Name.StartsWith('list(') and not Name.StartsWith('list(*') and not (Name in ['list()', 'list(empty)']));
        end;
        exit(Name.StartsWith(Kind));
    end;

    local procedure ObserveKind(var Observer: Codeunit "Probe Observer"; Kind: Text)
    var
        Facts: Codeunit "LT NRS Facts";
        Name: Text;
    begin
        foreach Name in Facts.Names() do
            if InKind(Name, Kind) then
                Observer.Observe(Name, Facts.Fact(Name));
    end;

    local procedure ObserveInstalled(var Observer: Codeunit "Probe Observer"; Kind: Text)
    var
        Facts: Codeunit "LT NRS Facts";
        Log: Record "LT NRS Log";
        Name: Text;
    begin
        foreach Name in Facts.Names() do
            if InKind(Name, Kind) then
                if Log.Get('company', CopyStr(Name, 1, MaxStrLen(Log.Fact))) then
                    Observer.Observe(Name, Log.Value)
                else
                    Observer.Observe(Name, '<no install row>');
    end;
}
