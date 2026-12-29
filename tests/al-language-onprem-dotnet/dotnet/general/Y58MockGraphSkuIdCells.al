// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; the DotNet aliases of Y58MockGraphSkuIds.al
// Probe: the SkuId of an in-memory SkuInfo (a nullable Guid) passed directly to List and Dictionary methods, to builtins
//   and returned from a procedure.
// Facts: everywhere measured it is the 38-character braced upper-case text. No length is checked on the element, key or
//   value type of a List or Dictionary: Text[5] and Code[5] collections hold all 38 characters. A null SkuId reads as the
//   empty Guid in that form. '<S> len=38' below stands for {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}.
// Not measured: a builtin declared with a Code parameter; a later use of an over-long element.
// Expected values: local BC 28.5 container; the corpus CI run is the evidence for all versions.
// BC versions: 27, 28, 29
table 61433 "LT Y58 Sku Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "Code Field"; Code[50]) { }
        field(2; "Text Field"; Text[50]) { }
    }
    keys
    {
        key(PK; "Code Field") { }
    }
}

codeunit 61433 "LT Y58 Sku Id Collections"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Sku: DotNet LtY58IdSku;
        LT: List of [Text];
        L5: List of [Text[5]];
        L38: List of [Text[38]];
        L50: List of [Text[50]];
        C5: List of [Code[5]];
        C50: List of [Code[50]];
        LG: List of [Guid];
        KT: Dictionary of [Text, Integer];
        K5: Dictionary of [Text[5], Integer];
        K38: Dictionary of [Text[38], Integer];
        K50: Dictionary of [Text[50], Integer];
        KC5: Dictionary of [Code[5], Integer];
        KC50: Dictionary of [Code[50], Integer];
        KG: Dictionary of [Guid, Integer];
        VT: Dictionary of [Integer, Text];
        V5: Dictionary of [Integer, Text[5]];
        V38: Dictionary of [Integer, Text[38]];
        V50: Dictionary of [Integer, Text[50]];
        VC5: Dictionary of [Integer, Code[5]];
        VC50: Dictionary of [Integer, Code[50]];
        VG: Dictionary of [Integer, Guid];
        G: Guid;
        Lit: Text;
        Seen: Text;

    local procedure Show(Value: Text): Text
    begin
        exit('<' + Value.Replace(Lit, 'S').Replace(LowerCase(Lit), 's') + '> len=' + Format(StrLen(Value)));
    end;

    local procedure Reset(Null: Boolean)
    begin
        ClearAll();
        Lit := '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}';
        Evaluate(G, Lit);
        Sku := Sku.SkuInfo();
        if not Null then
            Sku.SkuId := G;
    end;

    // runs one cell and states what it must give; 'S' expects the stored text to be the whole SkuId text
    local procedure Check(var Observer: Codeunit "Probe Observer"; N: Integer; Expected: Text)
    var
        Name: Text;
        R: Text;
    begin
        Reset(false);
        ClearLastError();
        if not Run(N, Name, R) then
            R := 'ERR ' + GetLastErrorCode() + ' : ' + GetLastErrorText().Replace(Lit, 'S');
        if Expected = 'S' then
            Expected := '<S> len=38';
        Observer.Observe(Name, R);
        Observer.Expect(Name, Expected);
    end;

    [TryFunction]
    local procedure Run(N: Integer; var Name: Text; var R: Text)
    begin
        case N of
            // List
            1: begin Name := 'List[Text].Add'; LT.Add(Sku.SkuId); R := Show(LT.Get(1)); end;
            2: begin Name := 'List[Text].Insert'; LT.Insert(1, Sku.SkuId); R := Show(LT.Get(1)); end;
            3: begin Name := 'List[Text].Set'; LT.Add('x'); LT.Set(1, Sku.SkuId); R := Show(LT.Get(1)); end;
            4: begin Name := 'List[Text].Contains'; LT.Add(Lit); R := Format(LT.Contains(Sku.SkuId)); end;
            5: begin Name := 'List[Text].IndexOf'; LT.Add(Lit); R := Format(LT.IndexOf(Sku.SkuId)); end;
            6: begin Name := 'List[Text].Remove'; LT.Add(Lit); R := Format(LT.Remove(Sku.SkuId)) + ' count ' + Format(LT.Count()); end;
            7: begin Name := 'List[Text[5]].Add'; L5.Add(Sku.SkuId); R := Show(L5.Get(1)); end;
            8: begin Name := 'List[Text[5]].Insert'; L5.Insert(1, Sku.SkuId); R := Show(L5.Get(1)); end;
            9: begin Name := 'List[Text[5]].Set'; L5.Add('x'); L5.Set(1, Sku.SkuId); R := Show(L5.Get(1)); end;
            10: begin Name := 'List[Text[5]].Contains'; L5.Add('x'); R := Format(L5.Contains(Sku.SkuId)); end;
            11: begin Name := 'List[Text[5]].IndexOf'; L5.Add('x'); R := Format(L5.IndexOf(Sku.SkuId)); end;
            12: begin Name := 'List[Text[5]].Remove'; L5.Add('x'); R := Format(L5.Remove(Sku.SkuId)) + ' count ' + Format(L5.Count()); end;
            13: begin Name := 'List[Text[38]].Add'; L38.Add(Sku.SkuId); R := Show(L38.Get(1)); end;
            14: begin Name := 'List[Text[38]].Insert'; L38.Insert(1, Sku.SkuId); R := Show(L38.Get(1)); end;
            15: begin Name := 'List[Text[38]].Set'; L38.Add('x'); L38.Set(1, Sku.SkuId); R := Show(L38.Get(1)); end;
            16: begin Name := 'List[Text[38]].Contains'; L38.Add(Lit); R := Format(L38.Contains(Sku.SkuId)); end;
            17: begin Name := 'List[Text[38]].IndexOf'; L38.Add(Lit); R := Format(L38.IndexOf(Sku.SkuId)); end;
            18: begin Name := 'List[Text[38]].Remove'; L38.Add(Lit); R := Format(L38.Remove(Sku.SkuId)) + ' count ' + Format(L38.Count()); end;
            19: begin Name := 'List[Text[50]].Add'; L50.Add(Sku.SkuId); R := Show(L50.Get(1)); end;
            20: begin Name := 'List[Text[50]].Insert'; L50.Insert(1, Sku.SkuId); R := Show(L50.Get(1)); end;
            21: begin Name := 'List[Text[50]].Set'; L50.Add('x'); L50.Set(1, Sku.SkuId); R := Show(L50.Get(1)); end;
            22: begin Name := 'List[Text[50]].Contains'; L50.Add(Lit); R := Format(L50.Contains(Sku.SkuId)); end;
            23: begin Name := 'List[Text[50]].IndexOf'; L50.Add(Lit); R := Format(L50.IndexOf(Sku.SkuId)); end;
            24: begin Name := 'List[Text[50]].Remove'; L50.Add(Lit); R := Format(L50.Remove(Sku.SkuId)) + ' count ' + Format(L50.Count()); end;
            25: begin Name := 'List[Code[5]].Add'; C5.Add(Sku.SkuId); R := Show(C5.Get(1)); end;
            26: begin Name := 'List[Code[5]].Insert'; C5.Insert(1, Sku.SkuId); R := Show(C5.Get(1)); end;
            27: begin Name := 'List[Code[5]].Set'; C5.Add('x'); C5.Set(1, Sku.SkuId); R := Show(C5.Get(1)); end;
            28: begin Name := 'List[Code[5]].Contains'; C5.Add('x'); R := Format(C5.Contains(Sku.SkuId)); end;
            29: begin Name := 'List[Code[5]].IndexOf'; C5.Add('x'); R := Format(C5.IndexOf(Sku.SkuId)); end;
            30: begin Name := 'List[Code[5]].Remove'; C5.Add('x'); R := Format(C5.Remove(Sku.SkuId)) + ' count ' + Format(C5.Count()); end;
            31: begin Name := 'List[Code[50]].Add'; C50.Add(Sku.SkuId); R := Show(C50.Get(1)); end;
            32: begin Name := 'List[Code[50]].Insert'; C50.Insert(1, Sku.SkuId); R := Show(C50.Get(1)); end;
            33: begin Name := 'List[Code[50]].Set'; C50.Add('x'); C50.Set(1, Sku.SkuId); R := Show(C50.Get(1)); end;
            34: begin Name := 'List[Code[50]].Contains'; C50.Add(Lit); R := Format(C50.Contains(Sku.SkuId)); end;
            35: begin Name := 'List[Code[50]].IndexOf'; C50.Add(Lit); R := Format(C50.IndexOf(Sku.SkuId)); end;
            36: begin Name := 'List[Code[50]].Remove'; C50.Add(Lit); R := Format(C50.Remove(Sku.SkuId)) + ' count ' + Format(C50.Count()); end;
            37: begin Name := 'List[Guid].Add'; LG.Add(Sku.SkuId); R := Show(Format(LG.Get(1))); end;
            38: begin Name := 'List[Guid].Insert'; LG.Insert(1, Sku.SkuId); R := Show(Format(LG.Get(1))); end;
            39: begin Name := 'List[Guid].Set'; LG.Add(CreateGuid()); LG.Set(1, Sku.SkuId); R := Show(Format(LG.Get(1))); end;
            40: begin Name := 'List[Guid].Contains'; LG.Add(G); R := Format(LG.Contains(Sku.SkuId)); end;
            41: begin Name := 'List[Guid].IndexOf'; LG.Add(G); R := Format(LG.IndexOf(Sku.SkuId)); end;
            42: begin Name := 'List[Guid].Remove'; LG.Add(G); R := Format(LG.Remove(Sku.SkuId)) + ' count ' + Format(LG.Count()); end;
            // Dictionary key
            101: begin Name := 'Dict key Text.Add'; KT.Add(Sku.SkuId, 1); R := Show(KT.Keys().Get(1)); end;
            102: begin Name := 'Dict key Text.Set'; KT.Set(Sku.SkuId, 1); R := Show(KT.Keys().Get(1)); end;
            103: begin Name := 'Dict key Text.Get'; KT.Add(Lit, 7); R := Format(KT.Get(Sku.SkuId)); end;
            104: begin Name := 'Dict key Text.ContainsKey'; KT.Add(Lit, 7); R := Format(KT.ContainsKey(Sku.SkuId)); end;
            105: begin Name := 'Dict key Text.Remove'; KT.Add(Lit, 7); R := Format(KT.Remove(Sku.SkuId)) + ' count ' + Format(KT.Count()); end;
            106: begin Name := 'Dict key Text[5].Add'; K5.Add(Sku.SkuId, 1); R := Show(K5.Keys().Get(1)); end;
            107: begin Name := 'Dict key Text[5].Set'; K5.Set(Sku.SkuId, 1); R := Show(K5.Keys().Get(1)); end;
            108: begin Name := 'Dict key Text[5].Get'; K5.Add('x', 7); R := Format(K5.Get(Sku.SkuId)); end;
            109: begin Name := 'Dict key Text[5].ContainsKey'; K5.Add('x', 7); R := Format(K5.ContainsKey(Sku.SkuId)); end;
            110: begin Name := 'Dict key Text[5].Remove'; K5.Add('x', 7); R := Format(K5.Remove(Sku.SkuId)) + ' count ' + Format(K5.Count()); end;
            111: begin Name := 'Dict key Text[38].Add'; K38.Add(Sku.SkuId, 1); R := Show(K38.Keys().Get(1)); end;
            112: begin Name := 'Dict key Text[38].Set'; K38.Set(Sku.SkuId, 1); R := Show(K38.Keys().Get(1)); end;
            113: begin Name := 'Dict key Text[38].Get'; K38.Add(Lit, 7); R := Format(K38.Get(Sku.SkuId)); end;
            114: begin Name := 'Dict key Text[38].ContainsKey'; K38.Add(Lit, 7); R := Format(K38.ContainsKey(Sku.SkuId)); end;
            115: begin Name := 'Dict key Text[38].Remove'; K38.Add(Lit, 7); R := Format(K38.Remove(Sku.SkuId)) + ' count ' + Format(K38.Count()); end;
            116: begin Name := 'Dict key Text[50].Add'; K50.Add(Sku.SkuId, 1); R := Show(K50.Keys().Get(1)); end;
            117: begin Name := 'Dict key Text[50].Set'; K50.Set(Sku.SkuId, 1); R := Show(K50.Keys().Get(1)); end;
            118: begin Name := 'Dict key Text[50].Get'; K50.Add(Lit, 7); R := Format(K50.Get(Sku.SkuId)); end;
            119: begin Name := 'Dict key Text[50].ContainsKey'; K50.Add(Lit, 7); R := Format(K50.ContainsKey(Sku.SkuId)); end;
            120: begin Name := 'Dict key Text[50].Remove'; K50.Add(Lit, 7); R := Format(K50.Remove(Sku.SkuId)) + ' count ' + Format(K50.Count()); end;
            121: begin Name := 'Dict key Code[5].Add'; KC5.Add(Sku.SkuId, 1); R := Show(KC5.Keys().Get(1)); end;
            122: begin Name := 'Dict key Code[5].Set'; KC5.Set(Sku.SkuId, 1); R := Show(KC5.Keys().Get(1)); end;
            123: begin Name := 'Dict key Code[5].Get'; KC5.Add('x', 7); R := Format(KC5.Get(Sku.SkuId)); end;
            124: begin Name := 'Dict key Code[5].ContainsKey'; KC5.Add('x', 7); R := Format(KC5.ContainsKey(Sku.SkuId)); end;
            125: begin Name := 'Dict key Code[5].Remove'; KC5.Add('x', 7); R := Format(KC5.Remove(Sku.SkuId)) + ' count ' + Format(KC5.Count()); end;
            126: begin Name := 'Dict key Code[50].Add'; KC50.Add(Sku.SkuId, 1); R := Show(KC50.Keys().Get(1)); end;
            127: begin Name := 'Dict key Code[50].Set'; KC50.Set(Sku.SkuId, 1); R := Show(KC50.Keys().Get(1)); end;
            128: begin Name := 'Dict key Code[50].Get'; KC50.Add(Lit, 7); R := Format(KC50.Get(Sku.SkuId)); end;
            129: begin Name := 'Dict key Code[50].ContainsKey'; KC50.Add(Lit, 7); R := Format(KC50.ContainsKey(Sku.SkuId)); end;
            130: begin Name := 'Dict key Code[50].Remove'; KC50.Add(Lit, 7); R := Format(KC50.Remove(Sku.SkuId)) + ' count ' + Format(KC50.Count()); end;
            131: begin Name := 'Dict key Guid.Add'; KG.Add(Sku.SkuId, 1); R := Show(Format(KG.Keys().Get(1))); end;
            132: begin Name := 'Dict key Guid.Set'; KG.Set(Sku.SkuId, 1); R := Show(Format(KG.Keys().Get(1))); end;
            133: begin Name := 'Dict key Guid.Get'; KG.Add(G, 7); R := Format(KG.Get(Sku.SkuId)); end;
            134: begin Name := 'Dict key Guid.ContainsKey'; KG.Add(G, 7); R := Format(KG.ContainsKey(Sku.SkuId)); end;
            135: begin Name := 'Dict key Guid.Remove'; KG.Add(G, 7); R := Format(KG.Remove(Sku.SkuId)) + ' count ' + Format(KG.Count()); end;
            // Dictionary value
            151: begin Name := 'Dict value Text.Add'; VT.Add(1, Sku.SkuId); R := Show(VT.Get(1)); end;
            152: begin Name := 'Dict value Text.Set'; VT.Add(1, 'x'); VT.Set(1, Sku.SkuId); R := Show(VT.Get(1)); end;
            153: begin Name := 'Dict value Text[5].Add'; V5.Add(1, Sku.SkuId); R := Show(V5.Get(1)); end;
            154: begin Name := 'Dict value Text[5].Set'; V5.Add(1, 'x'); V5.Set(1, Sku.SkuId); R := Show(V5.Get(1)); end;
            155: begin Name := 'Dict value Text[38].Add'; V38.Add(1, Sku.SkuId); R := Show(V38.Get(1)); end;
            156: begin Name := 'Dict value Text[38].Set'; V38.Add(1, 'x'); V38.Set(1, Sku.SkuId); R := Show(V38.Get(1)); end;
            157: begin Name := 'Dict value Text[50].Add'; V50.Add(1, Sku.SkuId); R := Show(V50.Get(1)); end;
            158: begin Name := 'Dict value Text[50].Set'; V50.Add(1, 'x'); V50.Set(1, Sku.SkuId); R := Show(V50.Get(1)); end;
            159: begin Name := 'Dict value Code[5].Add'; VC5.Add(1, Sku.SkuId); R := Show(VC5.Get(1)); end;
            160: begin Name := 'Dict value Code[5].Set'; VC5.Add(1, 'x'); VC5.Set(1, Sku.SkuId); R := Show(VC5.Get(1)); end;
            161: begin Name := 'Dict value Code[50].Add'; VC50.Add(1, Sku.SkuId); R := Show(VC50.Get(1)); end;
            162: begin Name := 'Dict value Code[50].Set'; VC50.Add(1, 'x'); VC50.Set(1, Sku.SkuId); R := Show(VC50.Get(1)); end;
            163: begin Name := 'Dict value Guid.Add'; VG.Add(1, Sku.SkuId); R := Show(Format(VG.Get(1))); end;
            164: begin Name := 'Dict value Guid.Set'; VG.Add(1, CreateGuid()); VG.Set(1, Sku.SkuId); R := Show(Format(VG.Get(1))); end;
            else
                Builtins(N, Name, R);
        end;
    end;

    local procedure Builtins(N: Integer; var Name: Text; var R: Text)
    var
        Row: Record "LT Y58 Sku Row";
        Builder: TextBuilder;
        Json: JsonObject;
        Out: Guid;
        T: Text;
    begin
        case N of
            201: begin Name := 'StrLen'; R := Format(StrLen(Sku.SkuId)); end;
            202: begin Name := 'CopyStr'; R := Show(CopyStr(Sku.SkuId, 1, 5)); end;
            203: begin Name := 'StrPos string'; R := Format(StrPos(Sku.SkuId, '-')); end;
            204: begin Name := 'StrPos substring'; R := Format(StrPos('ab' + Lit, Sku.SkuId)); end;
            205: begin Name := 'UpperCase'; R := Show(UpperCase(Sku.SkuId)); end;
            206: begin Name := 'SelectStr'; R := Show(SelectStr(1, Sku.SkuId)); end;
            207: begin Name := 'DelStr'; R := Show(DelStr(Sku.SkuId, 1, 1)); end;
            208: begin Name := 'ConvertStr'; R := Show(ConvertStr(Sku.SkuId, '-', '_')); end;
            209: begin Name := 'IncStr'; R := Show(IncStr(Sku.SkuId)); end;
            210: begin Name := 'Evaluate into Guid'; if Evaluate(Out, Sku.SkuId) then R := Show(Format(Out)) else R := 'false'; end;
            211: begin Name := 'Evaluate into Text'; if Evaluate(T, Sku.SkuId) then R := Show(T) else R := 'false'; end;
            212: begin Name := 'Format'; R := Show(Format(Sku.SkuId)); end;
            213: begin Name := 'StrSubstNo value'; R := Show(StrSubstNo('%1', Sku.SkuId)); end;
            214: begin Name := 'StrSubstNo format'; R := Show(StrSubstNo(Sku.SkuId, 1)); end;
            215: begin Name := 'TextBuilder.Append'; Builder.Append(Sku.SkuId); R := Show(Builder.ToText()); end;
            216: begin Name := 'JsonObject.Add value'; Json.Add('k', Sku.SkuId); Json.WriteTo(T); R := Show(T); end;
            217: begin Name := 'SetFilter Code value'; Row.SetFilter("Code Field", '%1', Sku.SkuId); R := Show(Row.GetFilter("Code Field")); end;
            218: begin Name := 'SetFilter Text value'; Row.SetFilter("Text Field", '%1', Sku.SkuId); R := Show(Row.GetFilter("Text Field")); end;
            219: begin Name := 'SetFilter expression'; Row.SetFilter("Text Field", Sku.SkuId); R := Show(Row.GetFilter("Text Field")); end;
            220: begin Name := 'SetRange'; Row.SetRange("Code Field", Sku.SkuId); R := Show(Row.GetFilter("Code Field")); end;
            221: begin Name := 'Error text'; Error(Sku.SkuId); end;
            222: begin Name := 'Error value'; Error('%1', Sku.SkuId); end;
            223: begin Name := 'Message text'; Seen := ''; Message(Sku.SkuId); R := Show(Seen); end;
            224: begin Name := 'Message value'; Seen := ''; Message('%1', Sku.SkuId); R := Show(Seen); end;
            // return value and exit
            301: begin Name := 'exit Text'; R := Show(ExitText()); end;
            302: begin Name := 'exit Text[50]'; R := Show(ExitText50()); end;
            303: begin Name := 'exit Code[50]'; R := Show(ExitCode50()); end;
            304: begin Name := 'named return Text'; R := Show(NamedText()); end;
            305: begin Name := 'named return Text[50]'; R := Show(NamedText50()); end;
            306: begin Name := 'named return Code[50]'; R := Show(NamedCode50()); end;
            // null SkuId
            401: begin Name := 'null List[Text].Add'; Reset(true); LT.Add(Sku.SkuId); R := Show(LT.Get(1)); end;
            402: begin Name := 'null StrLen'; Reset(true); R := Format(StrLen(Sku.SkuId)); end;
        end;
    end;

    local procedure ExitText(): Text
    begin
        exit(Sku.SkuId);
    end;

    local procedure ExitText50(): Text[50]
    begin
        exit(Sku.SkuId);
    end;

    local procedure ExitCode50(): Code[50]
    begin
        exit(Sku.SkuId);
    end;

    local procedure NamedText() Result: Text
    begin
        Result := Sku.SkuId;
    end;

    local procedure NamedText50() Result: Text[50]
    begin
        Result := Sku.SkuId;
    end;

    local procedure NamedCode50() Result: Code[50]
    begin
        Result := Sku.SkuId;
    end;

    [Test]
    procedure MockGraph_SkuId_IntoTextList()
    // CLAIM: Add, Insert and Set store all 38 characters in a List of Text, whatever its length; the lookups compare them.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 1, 'S'); Check(Observer, 2, 'S'); Check(Observer, 3, 'S');
        Check(Observer, 4, 'Yes'); Check(Observer, 5, '1'); Check(Observer, 6, 'Yes count 0');
        Check(Observer, 7, 'S'); Check(Observer, 8, 'S'); Check(Observer, 9, 'S');
        Check(Observer, 10, 'No'); Check(Observer, 11, '0'); Check(Observer, 12, 'No count 1');
        Check(Observer, 13, 'S'); Check(Observer, 14, 'S'); Check(Observer, 15, 'S');
        Check(Observer, 16, 'Yes'); Check(Observer, 17, '1'); Check(Observer, 18, 'Yes count 0');
        Check(Observer, 19, 'S'); Check(Observer, 20, 'S'); Check(Observer, 21, 'S');
        Check(Observer, 22, 'Yes'); Check(Observer, 23, '1'); Check(Observer, 24, 'Yes count 0');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_IntoCodeAndGuidList()
    // CLAIM: a List of Code[5] also takes all 38 characters; a List of Guid takes the Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 25, 'S'); Check(Observer, 26, 'S'); Check(Observer, 27, 'S');
        Check(Observer, 28, 'No'); Check(Observer, 29, '0'); Check(Observer, 30, 'No count 1');
        Check(Observer, 31, 'S'); Check(Observer, 32, 'S'); Check(Observer, 33, 'S');
        Check(Observer, 34, 'Yes'); Check(Observer, 35, '1'); Check(Observer, 36, 'Yes count 0');
        Check(Observer, 37, 'S'); Check(Observer, 38, 'S'); Check(Observer, 39, 'S');
        Check(Observer, 40, 'Yes'); Check(Observer, 41, '1'); Check(Observer, 42, 'Yes count 0');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AsDictionaryTextKey()
    // CLAIM: a Dictionary with a Text key holds and finds the 38 characters, whatever the key length.
    var
        Observer: Codeunit "Probe Observer";
        Missing: Text;
    begin
        Missing := 'ERR KeyNotFound : The given key was not present in the dictionary.';
        Check(Observer, 101, 'S'); Check(Observer, 102, 'S'); Check(Observer, 103, '7');
        Check(Observer, 104, 'Yes'); Check(Observer, 105, 'Yes count 0');
        Check(Observer, 106, 'S'); Check(Observer, 107, 'S'); Check(Observer, 108, Missing);
        Check(Observer, 109, 'No'); Check(Observer, 110, 'No count 1');
        Check(Observer, 111, 'S'); Check(Observer, 112, 'S'); Check(Observer, 113, '7');
        Check(Observer, 114, 'Yes'); Check(Observer, 115, 'Yes count 0');
        Check(Observer, 116, 'S'); Check(Observer, 117, 'S'); Check(Observer, 118, '7');
        Check(Observer, 119, 'Yes'); Check(Observer, 120, 'Yes count 0');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AsDictionaryCodeAndGuidKey()
    // CLAIM: a Code[5] key also holds all 38 characters; a Guid key takes the Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 121, 'S'); Check(Observer, 122, 'S');
        Check(Observer, 123, 'ERR KeyNotFound : The given key was not present in the dictionary.');
        Check(Observer, 124, 'No'); Check(Observer, 125, 'No count 1');
        Check(Observer, 126, 'S'); Check(Observer, 127, 'S'); Check(Observer, 128, '7');
        Check(Observer, 129, 'Yes'); Check(Observer, 130, 'Yes count 0');
        Check(Observer, 131, 'S'); Check(Observer, 132, 'S'); Check(Observer, 133, '7');
        Check(Observer, 134, 'Yes'); Check(Observer, 135, 'Yes count 0');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AsDictionaryValue()
    // CLAIM: Add and Set store all 38 characters as a Text or Code value of any length, and the Guid as a Guid value.
    var
        Observer: Codeunit "Probe Observer";
        N: Integer;
    begin
        for N := 151 to 164 do
            Check(Observer, N, 'S');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure MockGraph_SkuId_IntoMoreBuiltins()
    // CLAIM: text, filter, JSON and dialog builtins see the 38 characters.
    var
        Observer: Codeunit "Probe Observer";
        N: Integer;
    begin
        Check(Observer, 201, '38');
        Check(Observer, 202, '<{ABCD> len=5');
        Check(Observer, 203, '10');
        Check(Observer, 204, '3');
        Check(Observer, 205, 'S');
        Check(Observer, 206, 'S');
        Check(Observer, 207, '<ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}> len=37');
        Check(Observer, 208, '<{ABCDEFAB_CDEF_4ABC_8DEF_ABCDEFABCDEF}> len=38');
        Check(Observer, 209, '<{ABCDEFAB-CDEF-4ABC-9DEF-ABCDEFABCDEF}> len=38');
        for N := 210 to 215 do
            Check(Observer, N, 'S');
        Check(Observer, 216, '<{"k":"S"}> len=46');
        for N := 217 to 220 do
            Check(Observer, N, 'S');
        Check(Observer, 221, 'ERR Dialog : S');
        Check(Observer, 222, 'ERR Dialog : S');
        Check(Observer, 223, 'S');
        Check(Observer, 224, 'S');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_ReturnedWithLength()
    // CLAIM: exit and a named return value of Text, Text[50] and Code[50] give the 38 characters.
    var
        Observer: Codeunit "Probe Observer";
        N: Integer;
    begin
        for N := 301 to 306 do
            Check(Observer, N, 'S');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_NullAsArgument()
    // CLAIM: a SkuId that was never set reaches a List and StrLen as the empty Guid's 38 characters.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 401, '<{00000000-0000-0000-0000-000000000000}> len=38');
        Check(Observer, 402, '38');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Seen := Message;
    end;
}
