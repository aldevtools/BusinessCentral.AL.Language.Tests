// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// Probe: where a read SkuInfo.SkuId (nullable Guid) lands, and which value kind a List or Dictionary element has per source.
// Facts: a value parameter and a table field check the declared length against the 38 characters. A local variable, an array
//   element, exit and a named return do not; MaxStrLen of that variable or element then answers 2048. A collection element
//   has the collection's element type (a Code collection upper-cases and holds Code) whatever the source.
//   '<S> len=38' stands for {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}.
// Cells are named c<number>; the case arm with the same number in Run names what the cell does.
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

    local procedure One(N: Integer)
    var
        Observer: Codeunit "Probe Observer";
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
        Observer.Observe(Format(N), R);
        Observer.Expect(Format(N), Expected(N));
        Observer.Verify();
    end;

    local procedure TooLong(Max: Integer): Text
    begin
        exit('ERR StringLengthExceeded : The length of the string is 38, but it must be less than or equal to ' +
            Format(Max) + ' characters. Value: S');
    end;

    local procedure Expected(N: Integer): Text
    begin
        case N of
            101, 104, 107, 201, 204, 207, 301, 304, 307:
                exit('c=Yes t=No g=No <S> len=38');
            102, 103, 105, 106, 108, 109, 202, 203, 205, 206, 208, 209, 302, 303, 305, 306, 308, 309:
                exit('c=No t=Yes g=No <S> len=38');
            401, 404, 407, 411, 417, 901, 904, 907:
                exit('c=Yes t=No g=No <ABC> len=3');
            402, 403, 405, 406, 408, 409, 413, 902, 903, 803, 804:
                exit('c=No t=Yes g=No <abc> len=3');
            801, 802:
                exit('c=No t=No g=Yes <S> len=38');
            501 .. 507, 631 .. 634:
                exit('<S> len=38 max=2048');
            511 .. 517, 635 .. 637:
                exit('c=Yes t=No g=No <S> len=38 max=2048');
            524, 534:
                exit('<S> len=38 max=38');
            525, 535:
                exit('<S> len=38 max=39');
            526, 536:
                exit('<S> len=38 max=100');
            527, 537:
                exit('<S> len=38 max=250');
            521, 531, 582, 601, 605, 611, 615, 621, 625, 642:
                exit(TooLong(10));
            522, 532:
                exit(TooLong(36));
            523, 533:
                exit(TooLong(37));
            583:
                exit('ERR StringLengthExceeded : The length of the string is 36, but it must be less than or equal to 10 characters. Value: abcdefab-cdef-4abc-8def-abcdefabcdef');
            else
                exit('<S> len=38');
        end;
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

    [Test] procedure c501() begin One(501) end;
    [Test] procedure c502() begin One(502) end;
    [Test] procedure c503() begin One(503) end;
    [Test] procedure c504() begin One(504) end;
    [Test] procedure c505() begin One(505) end;
    [Test] procedure c506() begin One(506) end;
    [Test] procedure c507() begin One(507) end;
    [Test] procedure c511() begin One(511) end;
    [Test] procedure c512() begin One(512) end;
    [Test] procedure c513() begin One(513) end;
    [Test] procedure c514() begin One(514) end;
    [Test] procedure c515() begin One(515) end;
    [Test] procedure c516() begin One(516) end;
    [Test] procedure c517() begin One(517) end;
    [Test] procedure c521() begin One(521) end;
    [Test] procedure c522() begin One(522) end;
    [Test] procedure c523() begin One(523) end;
    [Test] procedure c524() begin One(524) end;
    [Test] procedure c525() begin One(525) end;
    [Test] procedure c526() begin One(526) end;
    [Test] procedure c527() begin One(527) end;
    [Test] procedure c531() begin One(531) end;
    [Test] procedure c532() begin One(532) end;
    [Test] procedure c533() begin One(533) end;
    [Test] procedure c534() begin One(534) end;
    [Test] procedure c535() begin One(535) end;
    [Test] procedure c536() begin One(536) end;
    [Test] procedure c537() begin One(537) end;
    [Test] procedure c541() begin One(541) end;
    [Test] procedure c542() begin One(542) end;
    [Test] procedure c543() begin One(543) end;
    [Test] procedure c544() begin One(544) end;
    [Test] procedure c545() begin One(545) end;
    [Test] procedure c546() begin One(546) end;
    [Test] procedure c547() begin One(547) end;
    [Test] procedure c551() begin One(551) end;
    [Test] procedure c552() begin One(552) end;
    [Test] procedure c553() begin One(553) end;
    [Test] procedure c554() begin One(554) end;
    [Test] procedure c555() begin One(555) end;
    [Test] procedure c556() begin One(556) end;
    [Test] procedure c557() begin One(557) end;
    [Test] procedure c561() begin One(561) end;
    [Test] procedure c562() begin One(562) end;
    [Test] procedure c563() begin One(563) end;
    [Test] procedure c564() begin One(564) end;
    [Test] procedure c565() begin One(565) end;
    [Test] procedure c566() begin One(566) end;
    [Test] procedure c567() begin One(567) end;
    [Test] procedure c571() begin One(571) end;
    [Test] procedure c572() begin One(572) end;
    [Test] procedure c573() begin One(573) end;
    [Test] procedure c574() begin One(574) end;
    [Test] procedure c575() begin One(575) end;
    [Test] procedure c576() begin One(576) end;
    [Test] procedure c577() begin One(577) end;
    [Test] procedure c582() begin One(582) end;
    [Test] procedure c583() begin One(583) end;
    [Test] procedure c601() begin One(601) end;
    [Test] procedure c602() begin One(602) end;
    [Test] procedure c603() begin One(603) end;
    [Test] procedure c604() begin One(604) end;
    [Test] procedure c605() begin One(605) end;
    [Test] procedure c606() begin One(606) end;
    [Test] procedure c607() begin One(607) end;
    [Test] procedure c611() begin One(611) end;
    [Test] procedure c612() begin One(612) end;
    [Test] procedure c613() begin One(613) end;
    [Test] procedure c614() begin One(614) end;
    [Test] procedure c615() begin One(615) end;
    [Test] procedure c616() begin One(616) end;
    [Test] procedure c617() begin One(617) end;
    [Test] procedure c621() begin One(621) end;
    [Test] procedure c623() begin One(623) end;
    [Test] procedure c625() begin One(625) end;
    [Test] procedure c627() begin One(627) end;
    [Test] procedure c631() begin One(631) end;
    [Test] procedure c632() begin One(632) end;
    [Test] procedure c633() begin One(633) end;
    [Test] procedure c634() begin One(634) end;
    [Test] procedure c635() begin One(635) end;
    [Test] procedure c636() begin One(636) end;
    [Test] procedure c637() begin One(637) end;
    [Test] procedure c638() begin One(638) end;
    [Test] procedure c641() begin One(641) end;
    [Test] procedure c642() begin One(642) end;
    [Test] procedure c101() begin One(101) end;
    [Test] procedure c102() begin One(102) end;
    [Test] procedure c103() begin One(103) end;
    [Test] procedure c104() begin One(104) end;
    [Test] procedure c105() begin One(105) end;
    [Test] procedure c106() begin One(106) end;
    [Test] procedure c107() begin One(107) end;
    [Test] procedure c108() begin One(108) end;
    [Test] procedure c109() begin One(109) end;
    [Test] procedure c201() begin One(201) end;
    [Test] procedure c202() begin One(202) end;
    [Test] procedure c203() begin One(203) end;
    [Test] procedure c204() begin One(204) end;
    [Test] procedure c205() begin One(205) end;
    [Test] procedure c206() begin One(206) end;
    [Test] procedure c207() begin One(207) end;
    [Test] procedure c208() begin One(208) end;
    [Test] procedure c209() begin One(209) end;
    [Test] procedure c301() begin One(301) end;
    [Test] procedure c302() begin One(302) end;
    [Test] procedure c303() begin One(303) end;
    [Test] procedure c304() begin One(304) end;
    [Test] procedure c305() begin One(305) end;
    [Test] procedure c306() begin One(306) end;
    [Test] procedure c307() begin One(307) end;
    [Test] procedure c308() begin One(308) end;
    [Test] procedure c309() begin One(309) end;
    [Test] procedure c401() begin One(401) end;
    [Test] procedure c402() begin One(402) end;
    [Test] procedure c403() begin One(403) end;
    [Test] procedure c404() begin One(404) end;
    [Test] procedure c405() begin One(405) end;
    [Test] procedure c406() begin One(406) end;
    [Test] procedure c407() begin One(407) end;
    [Test] procedure c408() begin One(408) end;
    [Test] procedure c409() begin One(409) end;
    [Test] procedure c411() begin One(411) end;
    [Test] procedure c413() begin One(413) end;
    [Test] procedure c417() begin One(417) end;
    [Test] procedure c901() begin One(901) end;
    [Test] procedure c902() begin One(902) end;
    [Test] procedure c903() begin One(903) end;
    [Test] procedure c904() begin One(904) end;
    [Test] procedure c907() begin One(907) end;
    [Test] procedure c801() begin One(801) end;
    [Test] procedure c802() begin One(802) end;
    [Test] procedure c803() begin One(803) end;
    [Test] procedure c804() begin One(804) end;
}
