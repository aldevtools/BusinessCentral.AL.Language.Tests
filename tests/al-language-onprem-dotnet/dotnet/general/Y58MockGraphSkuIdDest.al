// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// Probe: where a read SkuInfo.SkuId (nullable Guid) lands, and which value kind a List or Dictionary element has per source.
// Facts: a value parameter and a table field check the declared length against the 38 characters. A local variable, an array
//   element, exit and a named return do not; MaxStrLen of that variable or element then answers 2048. A collection element
//   has the collection's element type (a Code collection upper-cases and holds Code) whatever the source.
//   '<S> len=38' stands for {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}.
// Each test is one claim about one destination and lists its cells by number; the case arm with that number in Run names
//   what the cell does. A failure message names the cell: number and description.
// Not measured: global variables and var parameters; a later use of an over-long variable; AL Guid into Text[10] (AL0777,
//   does not compile).
// Expected values: local BC 28.5 container; the corpus CI run is the evidence for all versions.
// BC versions: 27, 28, 29
dotnet
{
    assembly("Microsoft.Dynamics.Nav.LicensingService.Model")
    {
        type("Microsoft.Dynamics.Nav.LicensingService.Model.SkuInfo"; PrSku) { }
    }
    assembly("mscorlib")
    {
        type("System.Guid"; PrGuid) { }
        type("System.Text.StringBuilder"; PrSb) { }
        type("System.Collections.ArrayList"; PrArrayList) { }
    }
}

table 61434 "LT Y58 Sku Store"
{
    fields
    {
        field(1; "No"; Integer) { }
        field(2; T10; Text[10]) { }
        field(3; T38; Text[38]) { }
        field(4; T50; Text[50]) { }
        field(5; T250; Text[250]) { }
        field(6; C10; Code[10]) { }
        field(7; C38; Code[38]) { }
        field(8; C50; Code[50]) { }
    }
    keys
    {
        key(PK; "No") { }
    }
}

codeunit 61434 "LT Y58 Sku Id Destinations"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Sku: DotNet PrSku;
        DG: DotNet PrGuid;
        Sb: DotNet PrSb;
        Arr: DotNet PrArrayList;
        G: Guid;
        Lit: Text;
        Abc: Text;
        V: Variant;
        LC: List of [Code[50]];
        LT50: List of [Text[50]];
        LT: List of [Text];
        KC: Dictionary of [Code[50], Integer];
        K50: Dictionary of [Text[50], Integer];
        KT: Dictionary of [Text, Integer];
        VC: Dictionary of [Integer, Code[50]];
        V50: Dictionary of [Integer, Text[50]];
        VT: Dictionary of [Integer, Text];

    local procedure Show(Value: Text): Text
    begin
        exit('<' + Value.Replace(Lit, 'S').Replace(LowerCase(Lit), 's') + '> len=' + Format(StrLen(Value)));
    end;

    local procedure Kind(Value: Variant): Text
    begin
        exit('c=' + Format(Value.IsCode()) + ' t=' + Format(Value.IsText()) + ' g=' + Format(Value.IsGuid()) + ' ' + Show(Format(Value)));
    end;

    // Runs cell N from a clean state and records its result and the expected one under '<number> <description>'.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; N: Integer; ExpectedResult: Text)
    var
        Name: Text;
        R: Text;
    begin
        ClearAll();
        Lit := '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}';
        Evaluate(G, Lit);
        Sku := Sku.SkuInfo();
        Sku.SkuId := G;
        Sb := Sb.StringBuilder('abc');
        Arr := Arr.ArrayList();
        Arr.Add('abc');
        Abc := 'abc';
        ClearLastError();
        if not Run(N, Name, R) then
            R := 'ERR ' + GetLastErrorCode() + ' : ' + GetLastErrorText().Replace(Lit, 'S');
        Observer.Observe(Format(N) + ' ' + Name, R);
        Observer.Expect(Format(N) + ' ' + Name, ExpectedResult);
    end;

    local procedure TooLong(Max: Integer): Text
    begin
        exit('ERR StringLengthExceeded : The length of the string is 38, but it must be less than or equal to ' +
            Format(Max) + ' characters. Value: S');
    end;

    [TryFunction]
    local procedure Run(N: Integer; var Name: Text; var R: Text)
    var
        T10: Text[10];
        T36: Text[36];
        T37: Text[37];
        T38: Text[38];
        T39: Text[39];
        T100: Text[100];
        T250: Text[250];
        C10: Code[10];
        C36: Code[36];
        C37: Code[37];
        C38: Code[38];
        C39: Code[39];
        C100: Code[100];
        C250: Code[250];
        T50: Text[50];
        C50: Code[50];
        TAny: Text;
        AT10: array[2] of Text[10];
        AT38: array[2] of Text[38];
        AT50: array[2] of Text[50];
        AT250: array[2] of Text[250];
        AC10: array[2] of Code[10];
        AC38: array[2] of Code[38];
        AC50: array[2] of Code[50];
        AT: array[2] of Text;
        Row: Record "LT Y58 Sku Store";
        Tmp: Record "LT Y58 Sku Store" temporary;
        Ref: RecordRef;
    begin
        Name := Format(N);
        case N of
            // variables
            501: begin Name := 'var Text[10]'; T10 := Sku.SkuId; R := Show(T10) + ' max=' + Format(MaxStrLen(T10)); end;
            502: begin Name := 'var Text[36]'; T36 := Sku.SkuId; R := Show(T36) + ' max=' + Format(MaxStrLen(T36)); end;
            503: begin Name := 'var Text[37]'; T37 := Sku.SkuId; R := Show(T37) + ' max=' + Format(MaxStrLen(T37)); end;
            504: begin Name := 'var Text[38]'; T38 := Sku.SkuId; R := Show(T38) + ' max=' + Format(MaxStrLen(T38)); end;
            505: begin Name := 'var Text[39]'; T39 := Sku.SkuId; R := Show(T39) + ' max=' + Format(MaxStrLen(T39)); end;
            506: begin Name := 'var Text[100]'; T100 := Sku.SkuId; R := Show(T100) + ' max=' + Format(MaxStrLen(T100)); end;
            507: begin Name := 'var Text[250]'; T250 := Sku.SkuId; R := Show(T250) + ' max=' + Format(MaxStrLen(T250)); end;
            511: begin Name := 'var Code[10]'; C10 := Sku.SkuId; V := C10; R := Kind(V) + ' max=' + Format(MaxStrLen(C10)); end;
            512: begin Name := 'var Code[36]'; C36 := Sku.SkuId; V := C36; R := Kind(V) + ' max=' + Format(MaxStrLen(C36)); end;
            513: begin Name := 'var Code[37]'; C37 := Sku.SkuId; V := C37; R := Kind(V) + ' max=' + Format(MaxStrLen(C37)); end;
            514: begin Name := 'var Code[38]'; C38 := Sku.SkuId; V := C38; R := Kind(V) + ' max=' + Format(MaxStrLen(C38)); end;
            515: begin Name := 'var Code[39]'; C39 := Sku.SkuId; V := C39; R := Kind(V) + ' max=' + Format(MaxStrLen(C39)); end;
            516: begin Name := 'var Code[100]'; C100 := Sku.SkuId; V := C100; R := Kind(V) + ' max=' + Format(MaxStrLen(C100)); end;
            517: begin Name := 'var Code[250]'; C250 := Sku.SkuId; V := C250; R := Kind(V) + ' max=' + Format(MaxStrLen(C250)); end;
            // parameters
            521: begin Name := 'param Text[10]'; R := PT10(Sku.SkuId); end;
            522: begin Name := 'param Text[36]'; R := PT36(Sku.SkuId); end;
            523: begin Name := 'param Text[37]'; R := PT37(Sku.SkuId); end;
            524: begin Name := 'param Text[38]'; R := PT38(Sku.SkuId); end;
            525: begin Name := 'param Text[39]'; R := PT39(Sku.SkuId); end;
            526: begin Name := 'param Text[100]'; R := PT100(Sku.SkuId); end;
            527: begin Name := 'param Text[250]'; R := PT250(Sku.SkuId); end;
            531: begin Name := 'param Code[10]'; R := PC10(Sku.SkuId); end;
            532: begin Name := 'param Code[36]'; R := PC36(Sku.SkuId); end;
            533: begin Name := 'param Code[37]'; R := PC37(Sku.SkuId); end;
            534: begin Name := 'param Code[38]'; R := PC38(Sku.SkuId); end;
            535: begin Name := 'param Code[39]'; R := PC39(Sku.SkuId); end;
            536: begin Name := 'param Code[100]'; R := PC100(Sku.SkuId); end;
            537: begin Name := 'param Code[250]'; R := PC250(Sku.SkuId); end;
            // exit
            541: begin Name := 'exit Text[10]'; R := Show(ET10()); end;
            542: begin Name := 'exit Text[36]'; R := Show(ET36()); end;
            543: begin Name := 'exit Text[37]'; R := Show(ET37()); end;
            544: begin Name := 'exit Text[38]'; R := Show(ET38()); end;
            545: begin Name := 'exit Text[39]'; R := Show(ET39()); end;
            546: begin Name := 'exit Text[100]'; R := Show(ET100()); end;
            547: begin Name := 'exit Text[250]'; R := Show(ET250()); end;
            551: begin Name := 'exit Code[10]'; R := Show(EC10()); end;
            552: begin Name := 'exit Code[36]'; R := Show(EC36()); end;
            553: begin Name := 'exit Code[37]'; R := Show(EC37()); end;
            554: begin Name := 'exit Code[38]'; R := Show(EC38()); end;
            555: begin Name := 'exit Code[39]'; R := Show(EC39()); end;
            556: begin Name := 'exit Code[100]'; R := Show(EC100()); end;
            557: begin Name := 'exit Code[250]'; R := Show(EC250()); end;
            // named return value
            561: begin Name := 'named Text[10]'; R := Show(NT10()); end;
            562: begin Name := 'named Text[36]'; R := Show(NT36()); end;
            563: begin Name := 'named Text[37]'; R := Show(NT37()); end;
            564: begin Name := 'named Text[38]'; R := Show(NT38()); end;
            565: begin Name := 'named Text[39]'; R := Show(NT39()); end;
            566: begin Name := 'named Text[100]'; R := Show(NT100()); end;
            567: begin Name := 'named Text[250]'; R := Show(NT250()); end;
            571: begin Name := 'named Code[10]'; R := Show(NC10()); end;
            572: begin Name := 'named Code[36]'; R := Show(NC36()); end;
            573: begin Name := 'named Code[37]'; R := Show(NC37()); end;
            574: begin Name := 'named Code[38]'; R := Show(NC38()); end;
            575: begin Name := 'named Code[39]'; R := Show(NC39()); end;
            576: begin Name := 'named Code[100]'; R := Show(NC100()); end;
            577: begin Name := 'named Code[250]'; R := Show(NC250()); end;
            // short variable from other sources
            582: begin Name := 'var Text[10] from Format(Guid)'; T10 := Format(G); R := Show(T10); end;
            583: begin Name := 'var Text[10] from .NET Guid.ToString'; DG := DG.Parse(Lit); T10 := DG.ToString(); R := Show(T10); end;
            // table field
            601: begin Name := 'field Text[10]'; Row.T10 := Sku.SkuId; R := Show(Row.T10); end;
            602: begin Name := 'field Text[38]'; Row.T38 := Sku.SkuId; R := Show(Row.T38); end;
            603: begin Name := 'field Text[50]'; Row.T50 := Sku.SkuId; R := Show(Row.T50); end;
            604: begin Name := 'field Text[250]'; Row.T250 := Sku.SkuId; R := Show(Row.T250); end;
            605: begin Name := 'field Code[10]'; Row.C10 := Sku.SkuId; R := Show(Row.C10); end;
            606: begin Name := 'field Code[38]'; Row.C38 := Sku.SkuId; R := Show(Row.C38); end;
            607: begin Name := 'field Code[50]'; Row.C50 := Sku.SkuId; R := Show(Row.C50); end;
            611: begin Name := 'temp field Text[10]'; Tmp.T10 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.T10); end;
            612: begin Name := 'temp field Text[38]'; Tmp.T38 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.T38); end;
            613: begin Name := 'temp field Text[50]'; Tmp.T50 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.T50); end;
            614: begin Name := 'temp field Text[250]'; Tmp.T250 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.T250); end;
            615: begin Name := 'temp field Code[10]'; Tmp.C10 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.C10); end;
            616: begin Name := 'temp field Code[38]'; Tmp.C38 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.C38); end;
            617: begin Name := 'temp field Code[50]'; Tmp.C50 := Sku.SkuId; Tmp.Insert(); Tmp.Get(0); R := Show(Tmp.C50); end;
            621: begin Name := 'Validate Text[10]'; Row.Validate(T10, Sku.SkuId); R := Show(Row.T10); end;
            623: begin Name := 'Validate Text[50]'; Row.Validate(T50, Sku.SkuId); R := Show(Row.T50); end;
            625: begin Name := 'Validate Code[10]'; Row.Validate(C10, Sku.SkuId); R := Show(Row.C10); end;
            627: begin Name := 'Validate Code[50]'; Row.Validate(C50, Sku.SkuId); R := Show(Row.C50); end;
            // array element
            631: begin Name := 'array Text[10]'; AT10[2] := Sku.SkuId; R := Show(AT10[2]) + ' max=' + Format(MaxStrLen(AT10[2])); end;
            632: begin Name := 'array Text[38]'; AT38[2] := Sku.SkuId; R := Show(AT38[2]) + ' max=' + Format(MaxStrLen(AT38[2])); end;
            633: begin Name := 'array Text[50]'; AT50[2] := Sku.SkuId; R := Show(AT50[2]) + ' max=' + Format(MaxStrLen(AT50[2])); end;
            634: begin Name := 'array Text[250]'; AT250[2] := Sku.SkuId; R := Show(AT250[2]) + ' max=' + Format(MaxStrLen(AT250[2])); end;
            635: begin Name := 'array Code[10]'; AC10[2] := Sku.SkuId; V := AC10[2]; R := Kind(V) + ' max=' + Format(MaxStrLen(AC10[2])); end;
            636: begin Name := 'array Code[38]'; AC38[2] := Sku.SkuId; V := AC38[2]; R := Kind(V) + ' max=' + Format(MaxStrLen(AC38[2])); end;
            637: begin Name := 'array Code[50]'; AC50[2] := Sku.SkuId; V := AC50[2]; R := Kind(V) + ' max=' + Format(MaxStrLen(AC50[2])); end;
            638: begin Name := 'array Text'; AT[2] := Sku.SkuId; R := Show(AT[2]); end;
            // FieldRef
            641: begin Name := 'FieldRef Text[50]'; Ref.GetTable(Row); Ref.Field(4).Value := Sku.SkuId; Ref.SetTable(Row); R := Show(Row.T50); end;
            642: begin Name := 'FieldRef Code[10]'; Ref.GetTable(Row); Ref.Field(6).Value := Sku.SkuId; Ref.SetTable(Row); R := Show(Row.C10); end;
            // collection element read into a Variant: source SkuId
            101: begin Name := 'Sku List[Code[50]]'; LC.Add(Sku.SkuId); V := LC.Get(1); R := Kind(V); end;
            102: begin Name := 'Sku List[Text[50]]'; LT50.Add(Sku.SkuId); V := LT50.Get(1); R := Kind(V); end;
            103: begin Name := 'Sku List[Text]'; LT.Add(Sku.SkuId); V := LT.Get(1); R := Kind(V); end;
            104: begin Name := 'Sku Key Code[50]'; KC.Add(Sku.SkuId, 1); V := KC.Keys().Get(1); R := Kind(V); end;
            105: begin Name := 'Sku Key Text[50]'; K50.Add(Sku.SkuId, 1); V := K50.Keys().Get(1); R := Kind(V); end;
            106: begin Name := 'Sku Key Text'; KT.Add(Sku.SkuId, 1); V := KT.Keys().Get(1); R := Kind(V); end;
            107: begin Name := 'Sku Value Code[50]'; VC.Add(1, Sku.SkuId); V := VC.Get(1); R := Kind(V); end;
            108: begin Name := 'Sku Value Text[50]'; V50.Add(1, Sku.SkuId); V := V50.Get(1); R := Kind(V); end;
            109: begin Name := 'Sku Value Text'; VT.Add(1, Sku.SkuId); V := VT.Get(1); R := Kind(V); end;
            // source AL Guid variable
            201: begin Name := 'ALGuid List[Code[50]]'; LC.Add(G); V := LC.Get(1); R := Kind(V); end;
            202: begin Name := 'ALGuid List[Text[50]]'; LT50.Add(G); V := LT50.Get(1); R := Kind(V); end;
            203: begin Name := 'ALGuid List[Text]'; LT.Add(G); V := LT.Get(1); R := Kind(V); end;
            204: begin Name := 'ALGuid Key Code[50]'; KC.Add(G, 1); V := KC.Keys().Get(1); R := Kind(V); end;
            205: begin Name := 'ALGuid Key Text[50]'; K50.Add(G, 1); V := K50.Keys().Get(1); R := Kind(V); end;
            206: begin Name := 'ALGuid Key Text'; KT.Add(G, 1); V := KT.Keys().Get(1); R := Kind(V); end;
            207: begin Name := 'ALGuid Value Code[50]'; VC.Add(1, G); V := VC.Get(1); R := Kind(V); end;
            208: begin Name := 'ALGuid Value Text[50]'; V50.Add(1, G); V := V50.Get(1); R := Kind(V); end;
            209: begin Name := 'ALGuid Value Text'; VT.Add(1, G); V := VT.Get(1); R := Kind(V); end;
            // source .NET System.Guid value
            301: begin Name := 'NetGuid List[Code[50]]'; DG := DG.Parse(Lit); LC.Add(DG); V := LC.Get(1); R := Kind(V); end;
            302: begin Name := 'NetGuid List[Text[50]]'; DG := DG.Parse(Lit); LT50.Add(DG); V := LT50.Get(1); R := Kind(V); end;
            303: begin Name := 'NetGuid List[Text]'; DG := DG.Parse(Lit); LT.Add(DG); V := LT.Get(1); R := Kind(V); end;
            304: begin Name := 'NetGuid Key Code[50]'; DG := DG.Parse(Lit); KC.Add(DG, 1); V := KC.Keys().Get(1); R := Kind(V); end;
            305: begin Name := 'NetGuid Key Text[50]'; DG := DG.Parse(Lit); K50.Add(DG, 1); V := K50.Keys().Get(1); R := Kind(V); end;
            306: begin Name := 'NetGuid Key Text'; DG := DG.Parse(Lit); KT.Add(DG, 1); V := KT.Keys().Get(1); R := Kind(V); end;
            307: begin Name := 'NetGuid Value Code[50]'; DG := DG.Parse(Lit); VC.Add(1, DG); V := VC.Get(1); R := Kind(V); end;
            308: begin Name := 'NetGuid Value Text[50]'; DG := DG.Parse(Lit); V50.Add(1, DG); V := V50.Get(1); R := Kind(V); end;
            309: begin Name := 'NetGuid Value Text'; DG := DG.Parse(Lit); VT.Add(1, DG); V := VT.Get(1); R := Kind(V); end;
            // source .NET string: StringBuilder.ToString() of 'abc'
            401: begin Name := 'NetStr List[Code[50]]'; LC.Add(Sb.ToString()); V := LC.Get(1); R := Kind(V); end;
            402: begin Name := 'NetStr List[Text[50]]'; LT50.Add(Sb.ToString()); V := LT50.Get(1); R := Kind(V); end;
            403: begin Name := 'NetStr List[Text]'; LT.Add(Sb.ToString()); V := LT.Get(1); R := Kind(V); end;
            404: begin Name := 'NetStr Key Code[50]'; KC.Add(Sb.ToString(), 1); V := KC.Keys().Get(1); R := Kind(V); end;
            405: begin Name := 'NetStr Key Text[50]'; K50.Add(Sb.ToString(), 1); V := K50.Keys().Get(1); R := Kind(V); end;
            406: begin Name := 'NetStr Key Text'; KT.Add(Sb.ToString(), 1); V := KT.Keys().Get(1); R := Kind(V); end;
            407: begin Name := 'NetStr Value Code[50]'; VC.Add(1, Sb.ToString()); V := VC.Get(1); R := Kind(V); end;
            408: begin Name := 'NetStr Value Text[50]'; V50.Add(1, Sb.ToString()); V := V50.Get(1); R := Kind(V); end;
            409: begin Name := 'NetStr Value Text'; VT.Add(1, Sb.ToString()); V := VT.Get(1); R := Kind(V); end;
            // source .NET object holding a string: ArrayList.Item(0)
            411: begin Name := 'NetObj List[Code[50]]'; LC.Add(Arr.Item(0)); V := LC.Get(1); R := Kind(V); end;
            413: begin Name := 'NetObj List[Text]'; LT.Add(Arr.Item(0)); V := LT.Get(1); R := Kind(V); end;
            417: begin Name := 'NetObj Value Code[50]'; VC.Add(1, Arr.Item(0)); V := VC.Get(1); R := Kind(V); end;
            // source AL Text variable 'abc'
            901: begin Name := 'ALText List[Code[50]]'; LC.Add(Abc); V := LC.Get(1); R := Kind(V); end;
            902: begin Name := 'ALText List[Text[50]]'; LT50.Add(Abc); V := LT50.Get(1); R := Kind(V); end;
            903: begin Name := 'ALText List[Text]'; LT.Add(Abc); V := LT.Get(1); R := Kind(V); end;
            904: begin Name := 'ALText Key Code[50]'; KC.Add(Abc, 1); V := KC.Keys().Get(1); R := Kind(V); end;
            907: begin Name := 'ALText Value Code[50]'; VC.Add(1, Abc); V := VC.Get(1); R := Kind(V); end;
            // direct into a Variant, no collection
            801: begin Name := 'Variant := SkuId'; V := Sku.SkuId; R := Kind(V); end;
            802: begin Name := 'Variant := NetGuid'; DG := DG.Parse(Lit); V := DG; R := Kind(V); end;
            803: begin Name := 'Variant := NetStr'; V := Sb.ToString(); R := Kind(V); end;
            804: begin Name := 'Variant := NetObj'; V := Arr.Item(0); R := Kind(V); end;
        end;
    end;

    local procedure PT10(P: Text[10]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT36(P: Text[36]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT37(P: Text[37]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT38(P: Text[38]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT39(P: Text[39]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT100(P: Text[100]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PT250(P: Text[250]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC10(P: Code[10]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC36(P: Code[36]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC37(P: Code[37]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC38(P: Code[38]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC39(P: Code[39]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC100(P: Code[100]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;
    local procedure PC250(P: Code[250]): Text begin exit(Show(P) + ' max=' + Format(MaxStrLen(P))); end;

    local procedure ET10(): Text[10] begin exit(Sku.SkuId); end;
    local procedure ET36(): Text[36] begin exit(Sku.SkuId); end;
    local procedure ET37(): Text[37] begin exit(Sku.SkuId); end;
    local procedure ET38(): Text[38] begin exit(Sku.SkuId); end;
    local procedure ET39(): Text[39] begin exit(Sku.SkuId); end;
    local procedure ET100(): Text[100] begin exit(Sku.SkuId); end;
    local procedure ET250(): Text[250] begin exit(Sku.SkuId); end;
    local procedure EC10(): Code[10] begin exit(Sku.SkuId); end;
    local procedure EC36(): Code[36] begin exit(Sku.SkuId); end;
    local procedure EC37(): Code[37] begin exit(Sku.SkuId); end;
    local procedure EC38(): Code[38] begin exit(Sku.SkuId); end;
    local procedure EC39(): Code[39] begin exit(Sku.SkuId); end;
    local procedure EC100(): Code[100] begin exit(Sku.SkuId); end;
    local procedure EC250(): Code[250] begin exit(Sku.SkuId); end;

    local procedure NT10() Result: Text[10] begin Result := Sku.SkuId; end;
    local procedure NT36() Result: Text[36] begin Result := Sku.SkuId; end;
    local procedure NT37() Result: Text[37] begin Result := Sku.SkuId; end;
    local procedure NT38() Result: Text[38] begin Result := Sku.SkuId; end;
    local procedure NT39() Result: Text[39] begin Result := Sku.SkuId; end;
    local procedure NT100() Result: Text[100] begin Result := Sku.SkuId; end;
    local procedure NT250() Result: Text[250] begin Result := Sku.SkuId; end;
    local procedure NC10() Result: Code[10] begin Result := Sku.SkuId; end;
    local procedure NC36() Result: Code[36] begin Result := Sku.SkuId; end;
    local procedure NC37() Result: Code[37] begin Result := Sku.SkuId; end;
    local procedure NC38() Result: Code[38] begin Result := Sku.SkuId; end;
    local procedure NC39() Result: Code[39] begin Result := Sku.SkuId; end;
    local procedure NC100() Result: Code[100] begin Result := Sku.SkuId; end;
    local procedure NC250() Result: Code[250] begin Result := Sku.SkuId; end;

    // local variables

    [Test]
    procedure SkuId_IntoLocalText_LengthNotCheckedMaxStrLen2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], [36], [37], [38], [39], [100], [250]
        Cell(Observer, 501, '<S> len=38 max=2048');
        Cell(Observer, 502, '<S> len=38 max=2048');
        Cell(Observer, 503, '<S> len=38 max=2048');
        Cell(Observer, 504, '<S> len=38 max=2048');
        Cell(Observer, 505, '<S> len=38 max=2048');
        Cell(Observer, 506, '<S> len=38 max=2048');
        Cell(Observer, 507, '<S> len=38 max=2048');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoLocalCode_LengthNotCheckedMaxStrLen2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Code[10], [36], [37], [38], [39], [100], [250]; the variable holds a Code value
        Cell(Observer, 511, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 512, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 513, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 514, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 515, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 516, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 517, 'c=Yes t=No g=No <S> len=38 max=2048');
        Observer.Verify();
    end;

    [Test]
    procedure OtherGuidText_IntoLocalText10_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // the contrast to SkuId: Format(Guid) and .NET Guid.ToString() are checked
        Cell(Observer, 582, TooLong(10));
        Cell(Observer, 583, 'ERR StringLengthExceeded : The length of the string is 36, but it must be less than or equal to 10 characters. Value: abcdefab-cdef-4abc-8def-abcdefabcdef');
        Observer.Verify();
    end;

    // value parameters

    [Test]
    procedure SkuId_IntoValueParameter_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], [36], [37], then Code[10], [36], [37]
        Cell(Observer, 521, TooLong(10));
        Cell(Observer, 522, TooLong(36));
        Cell(Observer, 523, TooLong(37));
        Cell(Observer, 531, TooLong(10));
        Cell(Observer, 532, TooLong(36));
        Cell(Observer, 533, TooLong(37));
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoValueParameter_LongEnoughKeepsDeclaredMaxStrLen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[38], [39], [100], [250], then the same lengths of Code
        Cell(Observer, 524, '<S> len=38 max=38');
        Cell(Observer, 525, '<S> len=38 max=39');
        Cell(Observer, 526, '<S> len=38 max=100');
        Cell(Observer, 527, '<S> len=38 max=250');
        Cell(Observer, 534, '<S> len=38 max=38');
        Cell(Observer, 535, '<S> len=38 max=39');
        Cell(Observer, 536, '<S> len=38 max=100');
        Cell(Observer, 537, '<S> len=38 max=250');
        Observer.Verify();
    end;

    // return values

    [Test]
    procedure SkuId_IntoExit_LengthNotChecked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], [36], [37], [38], [39], [100], [250], then the same lengths of Code
        Cell(Observer, 541, '<S> len=38');
        Cell(Observer, 542, '<S> len=38');
        Cell(Observer, 543, '<S> len=38');
        Cell(Observer, 544, '<S> len=38');
        Cell(Observer, 545, '<S> len=38');
        Cell(Observer, 546, '<S> len=38');
        Cell(Observer, 547, '<S> len=38');
        Cell(Observer, 551, '<S> len=38');
        Cell(Observer, 552, '<S> len=38');
        Cell(Observer, 553, '<S> len=38');
        Cell(Observer, 554, '<S> len=38');
        Cell(Observer, 555, '<S> len=38');
        Cell(Observer, 556, '<S> len=38');
        Cell(Observer, 557, '<S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoNamedReturn_LengthNotChecked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], [36], [37], [38], [39], [100], [250], then the same lengths of Code
        Cell(Observer, 561, '<S> len=38');
        Cell(Observer, 562, '<S> len=38');
        Cell(Observer, 563, '<S> len=38');
        Cell(Observer, 564, '<S> len=38');
        Cell(Observer, 565, '<S> len=38');
        Cell(Observer, 566, '<S> len=38');
        Cell(Observer, 567, '<S> len=38');
        Cell(Observer, 571, '<S> len=38');
        Cell(Observer, 572, '<S> len=38');
        Cell(Observer, 573, '<S> len=38');
        Cell(Observer, 574, '<S> len=38');
        Cell(Observer, 575, '<S> len=38');
        Cell(Observer, 576, '<S> len=38');
        Cell(Observer, 577, '<S> len=38');
        Observer.Verify();
    end;

    // table fields

    [Test]
    procedure SkuId_IntoTableField_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], Code[10]
        Cell(Observer, 601, TooLong(10));
        Cell(Observer, 605, TooLong(10));
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoTableField_LongEnoughIsHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[38], [50], [250], Code[38], [50]
        Cell(Observer, 602, '<S> len=38');
        Cell(Observer, 603, '<S> len=38');
        Cell(Observer, 604, '<S> len=38');
        Cell(Observer, 606, '<S> len=38');
        Cell(Observer, 607, '<S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoTemporaryTableField_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], Code[10]
        Cell(Observer, 611, TooLong(10));
        Cell(Observer, 615, TooLong(10));
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoTemporaryTableField_LongEnoughIsHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[38], [50], [250], Code[38], [50]; read back after Insert and Get
        Cell(Observer, 612, '<S> len=38');
        Cell(Observer, 613, '<S> len=38');
        Cell(Observer, 614, '<S> len=38');
        Cell(Observer, 616, '<S> len=38');
        Cell(Observer, 617, '<S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoValidate_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], Code[10]
        Cell(Observer, 621, TooLong(10));
        Cell(Observer, 625, TooLong(10));
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoValidate_LongEnoughIsHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50], Code[50]
        Cell(Observer, 623, '<S> len=38');
        Cell(Observer, 627, '<S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoFieldRefValue_TooLongRaises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Code[10]
        Cell(Observer, 642, TooLong(10));
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoFieldRefValue_LongEnoughIsHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50]
        Cell(Observer, 641, '<S> len=38');
        Observer.Verify();
    end;

    // array elements

    [Test]
    procedure SkuId_IntoTextArrayElement_LengthNotCheckedMaxStrLen2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[10], [38], [50], [250]; 638 is an array of unsized Text, MaxStrLen not read
        Cell(Observer, 631, '<S> len=38 max=2048');
        Cell(Observer, 632, '<S> len=38 max=2048');
        Cell(Observer, 633, '<S> len=38 max=2048');
        Cell(Observer, 634, '<S> len=38 max=2048');
        Cell(Observer, 638, '<S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoCodeArrayElement_LengthNotCheckedMaxStrLen2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Code[10], [38], [50]; the element holds a Code value
        Cell(Observer, 635, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 636, 'c=Yes t=No g=No <S> len=38 max=2048');
        Cell(Observer, 637, 'c=Yes t=No g=No <S> len=38 max=2048');
        Observer.Verify();
    end;

    // collection elements, per source: List element, Dictionary key, Dictionary value

    [Test]
    procedure SkuId_IntoCodeCollection_HoldsCodeValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 101, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 104, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 107, 'c=Yes t=No g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure SkuId_IntoTextCollection_HoldsTextValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50] and Text elements
        Cell(Observer, 102, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 103, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 105, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 106, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 108, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 109, 'c=No t=Yes g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure AlGuid_IntoCodeCollection_HoldsCodeValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 201, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 204, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 207, 'c=Yes t=No g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure AlGuid_IntoTextCollection_HoldsTextValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50] and Text elements
        Cell(Observer, 202, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 203, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 205, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 206, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 208, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 209, 'c=No t=Yes g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure NetGuid_IntoCodeCollection_HoldsCodeValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 301, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 304, 'c=Yes t=No g=No <S> len=38');
        Cell(Observer, 307, 'c=Yes t=No g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure NetGuid_IntoTextCollection_HoldsTextValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50] and Text elements
        Cell(Observer, 302, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 303, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 305, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 306, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 308, 'c=No t=Yes g=No <S> len=38');
        Cell(Observer, 309, 'c=No t=Yes g=No <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure NetString_IntoCodeCollection_HoldsUpperCaseCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 401, 'c=Yes t=No g=No <ABC> len=3');
        Cell(Observer, 404, 'c=Yes t=No g=No <ABC> len=3');
        Cell(Observer, 407, 'c=Yes t=No g=No <ABC> len=3');
        Observer.Verify();
    end;

    [Test]
    procedure NetString_IntoTextCollection_KeepsText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Text[50] and Text elements
        Cell(Observer, 402, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 403, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 405, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 406, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 408, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 409, 'c=No t=Yes g=No <abc> len=3');
        Observer.Verify();
    end;

    [Test]
    procedure NetObject_IntoCodeCollection_HoldsUpperCaseCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // List element and Dictionary value
        Cell(Observer, 411, 'c=Yes t=No g=No <ABC> len=3');
        Cell(Observer, 417, 'c=Yes t=No g=No <ABC> len=3');
        Observer.Verify();
    end;

    [Test]
    procedure NetObject_IntoTextList_KeepsText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 413, 'c=No t=Yes g=No <abc> len=3');
        Observer.Verify();
    end;

    [Test]
    procedure AlText_IntoCodeCollection_HoldsUpperCaseCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 901, 'c=Yes t=No g=No <ABC> len=3');
        Cell(Observer, 904, 'c=Yes t=No g=No <ABC> len=3');
        Cell(Observer, 907, 'c=Yes t=No g=No <ABC> len=3');
        Observer.Verify();
    end;

    [Test]
    procedure AlText_IntoTextCollection_KeepsText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // List of [Text[50]] and List of [Text]
        Cell(Observer, 902, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 903, 'c=No t=Yes g=No <abc> len=3');
        Observer.Verify();
    end;

    // direct into a Variant

    [Test]
    procedure GuidSource_IntoVariant_IsGuid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // SkuId and a .NET Guid
        Cell(Observer, 801, 'c=No t=No g=Yes <S> len=38');
        Cell(Observer, 802, 'c=No t=No g=Yes <S> len=38');
        Observer.Verify();
    end;

    [Test]
    procedure NetStringSource_IntoVariant_IsText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // a .NET string and a .NET object holding a string
        Cell(Observer, 803, 'c=No t=Yes g=No <abc> len=3');
        Cell(Observer, 804, 'c=No t=Yes g=No <abc> len=3');
        Observer.Verify();
    end;
}
