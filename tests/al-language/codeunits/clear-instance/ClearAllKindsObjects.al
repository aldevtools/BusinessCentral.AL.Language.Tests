// Fixtures of ClearAllKindsTests.al and ClearAllKindsHolderTests.al.

table 93875 "CAK Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Amount; Decimal) { }
        field(3; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

enum 93870 "CAK Enum"
{
    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
}

interface "CAK IFace"
{
    procedure Name(): Text;
    procedure SetValue(V: Text);
    procedure State(): Text;
}

interface "CAK IInner"
{
    procedure State(): Text;
}

interface "CAK IKind"
{
    procedure State(): Text;
}

codeunit 93929 "CAK Handler" implements "CAK IFace"
{
    var
        Value: Text;
        Cnt: Integer;
        Row: Record "CAK Row";
        Tmp: Record "CAK Row" temporary;

    procedure Name(): Text
    begin
        Cnt += 1;
        exit('h' + Value + Format(Cnt));
    end;

    procedure SetValue(V: Text)
    begin
        Value := V;
        Row."No." := CopyStr(V, 1, 10);
        Row.SetRange("No.", Row."No.");
        Tmp."No." := CopyStr(V, 1, 10);
        if Tmp.Insert() then;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('v=%1 c=%2 r=%3 f=%4 t=%5', Value, Cnt, Row."No.", Row.GetFilters(), Tmp.Count()));
    end;
}

codeunit 93930 "CAK Kind Inner" implements "CAK IInner"
{
    var
        V: Text;

    procedure SetValue(NewV: Text)
    begin
        V := NewV;
    end;

    procedure State(): Text
    begin
        exit('<' + V + '>');
    end;
}

// One global of each measured kind. State() is the four group texts joined.
codeunit 93931 "CAK Kind Handler" implements "CAK IKind"
{
    var
        Value: Text;
        Cnt: Integer;
        Row: Record "CAK Row";
        Tmp: Record "CAK Row" temporary;
        Bo: Boolean;
        Dc: Decimal;
        Dt: Date;
        Dtm: DateTime;
        Gd: Guid;
        Opt: Option O0,O1,O2;
        En: Enum "CAK Enum";
        Cd: Code[20];
        Lst: List of [Integer];
        Dic: Dictionary of [Integer, Text];
        Arr: array[3] of Integer;
        RRef: RecordRef;
        FRef: FieldRef;
        Vrnt: Variant;
        Js: JsonObject;
        XDoc: XmlDocument;
        Tb: TextBuilder;
        BlobRow: Record "CAK Row";
        InS: InStream;
        Http: HttpClient;
        Sec: SecretText;
        Inner: Codeunit "CAK Kind Inner";
        InnerOwn: Interface "CAK IInner";
        InnerShared: Interface "CAK IInner";
        Lbl: Label 'lbl';

    procedure SetAll()
    var
        Own: Codeunit "CAK Kind Inner";
        OutS: OutStream;
        Plain: Text;
    begin
        Value := 'Y';
        Cnt := 3;
        Row."No." := 'Y';
        Row.SetRange("No.", 'Y');
        Tmp."No." := 'Y';
        if Tmp.Insert() then;
        Bo := true;
        Dc := 1.5;
        Dt := DMY2Date(2, 3, 2024);
        Dtm := CreateDateTime(Dt, 120000T);
        Evaluate(Gd, '{11111111-2222-3333-4444-555555555555}');
        Opt := Opt::O2;
        En := En::Two;
        Cd := 'abc';
        Lst.Add(1);
        Lst.Add(2);
        Dic.Add(1, 'one');
        Arr[2] := 9;
        RRef.Open(Database::"CAK Row");
        FRef := RRef.Field(1);
        FRef.SetRange('B');
        Vrnt := 42;
        Js.Add('k', 1);
        XDoc := XmlDocument.Create();
        XDoc.Add(XmlElement.Create('root'));
        Tb.Append('abc');
        BlobRow.Data.CreateOutStream(OutS);
        OutS.WriteText('hello');
        BlobRow.Data.CreateInStream(InS);
        Http.Timeout := 5000;
        Http.SetBaseAddress('http://example.invalid/');
        Http.DefaultRequestHeaders().Add('X-A', '1');
        Plain := 'secret';
        Sec := Plain;
        Inner.SetValue('in');
        Own.SetValue('own');
        InnerOwn := Own;
    end;

    procedure SetShared(var J: Codeunit "CAK Kind Inner")
    begin
        InnerShared := J;
    end;

    procedure GetRefs(var L: List of [Integer]; var D: Dictionary of [Integer, Text]; var J: JsonObject; var T: TextBuilder; var I: Codeunit "CAK Kind Inner")
    begin
        L := Lst;
        D := Dic;
        J := Js;
        T := Tb;
        I := Inner;
    end;

    procedure State(): Text
    begin
        exit(ValueState() + CollectionState() + PlatformState() + ObjectState());
    end;

    procedure ValueState(): Text
    var
        S: Text;
    begin
        S := StrSubstNo('v=%1 c=%2 r=%3 f=%4 t=%5', Value, Cnt, Row."No.", Row.GetFilters(), Tmp.Count());
        S += StrSubstNo(' bo=%1 dc=%2 dt=%3 dtm=%4 gd=%5', Bo, Format(Dc, 0, 9), Format(Dt, 0, 9), Format(Dtm, 0, 9), Gd);
        S += StrSubstNo(' opt=%1 en=%2 cd=%3', Format(Opt, 0, 2), En.AsInteger(), Cd);
        exit(S);
    end;

    procedure CollectionState(): Text
    begin
        exit(StrSubstNo(' lst=%1 dic=%2 arr=%3', Lst.Count(), Dic.Count(), Arr[2]));
    end;

    procedure PlatformState(): Text
    var
        J: Text;
        S: Text;
    begin
        S := ' rr=' + Format(RRef.Number());
        if RRef.Number() <> 0 then
            S += '/' + RRef.GetFilters();
        S += ' fr=' + RdFRef();
        S += ' vr=' + RdVar();
        Js.WriteTo(J);
        S += ' js=' + J;
        S += ' xml=' + RdXml();
        S += StrSubstNo(' tb=%1:%2', Tb.Length(), Tb.ToText());
        S += StrSubstNo(' blob=%1 ins=%2', BlobRow.Data.HasValue(), RdIns());
        S += StrSubstNo(' http=%1,%2,%3', Format(Http.Timeout(), 0, 9), Http.GetBaseAddress(), Http.DefaultRequestHeaders().Contains('X-A'));
        S += StrSubstNo(' sec=%1', Sec.IsEmpty());
        exit(S);
    end;

    procedure ObjectState(): Text
    var
        S: Text;
    begin
        S := ' inner=' + Inner.State();
        S += ' iown=' + RdOwn();
        S += ' ishared=' + RdShared();
        S += ' lbl=' + Lbl;
        exit(S);
    end;

    [TryFunction]
    local procedure TryFRef(var S: Text)
    begin
        S := Format(FRef.Number()) + ':' + FRef.GetFilter();
    end;

    local procedure RdFRef(): Text
    var
        S: Text;
    begin
        if TryFRef(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryVar(var S: Text)
    begin
        S := Format(Vrnt) + '/' + Format(Vrnt.IsInteger());
    end;

    local procedure RdVar(): Text
    var
        S: Text;
    begin
        if TryVar(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryXml(var S: Text)
    begin
        XDoc.WriteTo(S);
        S := CopyStr(S, StrLen(S) - 7);
    end;

    local procedure RdXml(): Text
    var
        S: Text;
    begin
        if TryXml(S) then
            exit(S);
        exit('ERR ' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryIns(var S: Text)
    begin
        S := Format(InS.Length()) + '@' + Format(InS.Position());
    end;

    local procedure RdIns(): Text
    var
        S: Text;
    begin
        if TryIns(S) then
            exit(S);
        exit('ERR ' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryOwn(var S: Text)
    begin
        S := InnerOwn.State();
    end;

    local procedure RdOwn(): Text
    var
        S: Text;
    begin
        if TryOwn(S) then
            exit(S);
        exit('ERR ' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryShared(var S: Text)
    begin
        S := InnerShared.State();
    end;

    local procedure RdShared(): Text
    var
        S: Text;
    begin
        if TryShared(S) then
            exit(S);
        exit('ERR ' + CopyStr(GetLastErrorText(), 1, 60));
    end;
}

// Owners with a codeunit global and an Interface global.
codeunit 93932 "CAK Plain"
{
    var
        Def: Codeunit "CAK Kind Handler";
        Cur: Interface "CAK IKind";

    procedure Setup(var J: Codeunit "CAK Kind Inner")
    begin
        Def.SetAll();
        Def.SetShared(J);
        Cur := Def;
    end;

    procedure GetDef(var X: Codeunit "CAK Kind Handler")
    begin
        X := Def;
    end;

    procedure GetCur(): Interface "CAK IKind"
    begin
        exit(Cur);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

page 93877 "CAK Page"
{
    var
        Def: Codeunit "CAK Kind Handler";
        Cur: Interface "CAK IKind";

    procedure Setup(var J: Codeunit "CAK Kind Inner")
    begin
        Def.SetAll();
        Def.SetShared(J);
        Cur := Def;
    end;

    procedure GetDef(var X: Codeunit "CAK Kind Handler")
    begin
        X := Def;
    end;

    procedure GetCur(): Interface "CAK IKind"
    begin
        exit(Cur);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

// Owners with an Interface global only.
codeunit 93933 "CAK PlainI"
{
    var
        Cur: Interface "CAK IKind";

    procedure Use(H: Interface "CAK IKind")
    begin
        Cur := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

page 93878 "CAK PageI"
{
    var
        Cur: Interface "CAK IKind";

    procedure Use(H: Interface "CAK IKind")
    begin
        Cur := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

// Holders of a caller's Interface variable, one per owner kind.
codeunit 93934 "CAK Single"
{
    SingleInstance = true;

    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        Calls: Integer;

    procedure Initialize(H: Interface "CAK IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

page 93879 "CAK Holder Page"
{
    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        Calls: Integer;

    procedure Initialize(H: Interface "CAK IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

report 93870 "CAK Holder Report"
{
    ProcessingOnly = true;

    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        Calls: Integer;

    procedure Initialize(H: Interface "CAK IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

table 93876 "CAK Holder Table"
{
    fields
    {
        field(1; "No."; Code[10]) { }
    }

    var
        Def: Codeunit "CAK Handler";
        Cur: Interface "CAK IFace";
        Calls: Integer;

    procedure Initialize(H: Interface "CAK IFace")
    begin
        ClearAll();
        Cur := H;
    end;

    procedure Call(): Text
    begin
        Calls += 1;
        exit(Cur.Name() + '/' + Format(Calls));
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

// Owners of the "Interface global stays assigned" cells.
codeunit 93935 "CAK Own"
{
    var
        Cur: Interface "CAK IFace";

    procedure InitOwn()
    var
        V: Codeunit "CAK Handler";
    begin
        V.SetValue('Y');
        V.Name();
        Cur := V;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryCur(var S: Text)
    begin
        S := Cur.State();
    end;

    procedure CurState(): Text
    var
        S: Text;
    begin
        if TryCur(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    procedure Call(): Text
    begin
        exit(Cur.Name());
    end;

    procedure GetCur(): Interface "CAK IFace"
    begin
        exit(Cur);
    end;
}

page 93880 "CAK Own Page"
{
    var
        Cur: Interface "CAK IFace";

    procedure InitOwn()
    var
        V: Codeunit "CAK Handler";
    begin
        V.SetValue('Y');
        V.Name();
        Cur := V;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryCur(var S: Text)
    begin
        S := Cur.State();
    end;

    procedure CurState(): Text
    var
        S: Text;
    begin
        if TryCur(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    procedure Call(): Text
    begin
        exit(Cur.Name());
    end;

    procedure GetCur(): Interface "CAK IFace"
    begin
        exit(Cur);
    end;
}

codeunit 93936 "CAK Arr Owner"
{
    var
        Ifs: array[3] of Interface "CAK IFace";
        Cus: array[2] of Codeunit "CAK Handler";

    procedure Setup(H: Interface "CAK IFace")
    var
        Own: Codeunit "CAK Handler";
    begin
        Own.SetValue('O');
        Ifs[1] := H;
        Ifs[2] := Own;
        Cus[1].SetValue('A');
        Cus[2].SetValue('B');
    end;

    procedure GetCu(var X: Codeunit "CAK Handler")
    begin
        X := Cus[1];
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryIf(N: Integer; var S: Text)
    begin
        S := Ifs[N].State();
    end;

    procedure IfState(N: Integer): Text
    var
        S: Text;
    begin
        if TryIf(N, S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    procedure CuState(N: Integer): Text
    begin
        exit(Cus[N].State());
    end;
}

// SingleInstance codeunits, one per test of ClearAllKindsHolderTests.al.
codeunit 93937 "CAK Single One" implements "CAK IFace"
{
    SingleInstance = true;

    var
        Value: Text;
        Cnt: Integer;
        Tmp: Record "CAK Row" temporary;

    procedure Name(): Text
    begin
        Cnt += 1;
        exit('s' + Value + Format(Cnt));
    end;

    procedure SetValue(V: Text)
    begin
        Value := V;
        Tmp."No." := CopyStr(V, 1, 10);
        if Tmp.Insert() then;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('v=%1 c=%2 t=%3', Value, Cnt, Tmp.Count()));
    end;
}

codeunit 93938 "CAK Single Two" implements "CAK IFace"
{
    SingleInstance = true;

    var
        Value: Text;
        Cnt: Integer;
        Tmp: Record "CAK Row" temporary;

    procedure Name(): Text
    begin
        Cnt += 1;
        exit('s' + Value + Format(Cnt));
    end;

    procedure SetValue(V: Text)
    begin
        Value := V;
        Tmp."No." := CopyStr(V, 1, 10);
        if Tmp.Insert() then;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('v=%1 c=%2 t=%3', Value, Cnt, Tmp.Count()));
    end;
}

codeunit 93939 "CAK Single Three" implements "CAK IFace"
{
    SingleInstance = true;

    var
        Value: Text;
        Cnt: Integer;
        Tmp: Record "CAK Row" temporary;

    procedure Name(): Text
    begin
        Cnt += 1;
        exit('s' + Value + Format(Cnt));
    end;

    procedure SetValue(V: Text)
    begin
        Value := V;
        Tmp."No." := CopyStr(V, 1, 10);
        if Tmp.Insert() then;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('v=%1 c=%2 t=%3', Value, Cnt, Tmp.Count()));
    end;
}

codeunit 93940 "CAK Iface Owner"
{
    var
        Cur: Interface "CAK IFace";

    procedure Use(H: Interface "CAK IFace")
    begin
        Cur := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryCur(var S: Text)
    begin
        S := Cur.State();
    end;

    procedure CurState(): Text
    var
        S: Text;
    begin
        if TryCur(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;
}

page 93881 "CAK Iface Page"
{
    var
        Cur: Interface "CAK IFace";

    procedure Use(H: Interface "CAK IFace")
    begin
        Cur := H;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}

codeunit 93941 "CAK Single Global Owner"
{
    var
        Def: Codeunit "CAK Single Two";
        Cur: Interface "CAK IFace";

    procedure Setup()
    begin
        Def.SetValue('Y');
        Def.Name();
        Cur := Def;
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure DefState(): Text
    begin
        exit(Def.State());
    end;

    procedure CurState(): Text
    begin
        exit(Cur.State());
    end;
}
