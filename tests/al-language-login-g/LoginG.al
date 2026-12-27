// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Probe (al-runner issue 10624; tests: tests/al-language-login-session/language/types/LoginSingleTypes.al): a dependency app's
//   "System Initialization".OnAfterLogin subscriber sets one global of every value type in a SingleInstance codeunit. What do the
//   first test codeunit, a later one, and a GetDatabaseTableTriggerSetup ask made in a test read?
//   The login writes no database row, so it raises no trigger setup ask and leaves the other login fixtures as they were.
// BC versions: 27 - 29

table 81430 "ML G Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; B; Blob) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 81431 "ML G Fresh"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

enum 81432 "ML G Enum"
{
    Extensible = true;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
}

interface "ML G Face"
{
    procedure Touch();
    procedure Count(): Integer;
}

codeunit 81433 "ML G Face Single" implements "ML G Face"
{
    SingleInstance = true;

    var
        N: Integer;

    procedure Touch()
    begin
        N += 1;
    end;

    procedure Count(): Integer
    begin
        exit(N);
    end;
}

codeunit 81434 "ML G Face Normal" implements "ML G Face"
{
    var
        N: Integer;

    procedure Touch()
    begin
        N += 1;
    end;

    procedure Count(): Integer
    begin
        exit(N);
    end;
}

codeunit 81435 "ML G Help"
{
    var
        N: Integer;

    procedure Touch()
    begin
        N += 1;
    end;

    procedure Count(): Integer
    begin
        exit(N);
    end;
}

codeunit 81436 "ML G Single"
{
    SingleInstance = true;

    var
        N: Integer;

    procedure Touch()
    begin
        N += 1;
    end;

    procedure Count(): Integer
    begin
        exit(N);
    end;
}

// singleinstance-shared-on-purpose: the probe is what the login leaves for every later test codeunit of the session.
codeunit 81437 "ML G Hold"
{
    SingleInstance = true;

    var
        Filled: Boolean;
        FillSession: Integer;
        Df: DateFormula;
        Ch: Char;
        By: Byte;
        ArrT: array[3] of Text;
        ArrI: array[3] of Integer;
        LstI: List of [Integer];
        LstC: List of [Code[10]];
        LstG: List of [Guid];
        DictT: Dictionary of [Text, Text];
        DictL: Dictionary of [Integer, List of [Text]];
        Tb: TextBuilder;
        Bt: BigText;
        J: JsonObject;
        Ja: JsonArray;
        Jt: JsonToken;
        JtIn: JsonToken;
        Xml: XmlDocument;
        Http: HttpClient;
        Rid: RecordId;
        Rr: RecordRef;
        RrShut: RecordRef;
        Fr: FieldRef;
        Row: Record AllObj;
        Tmp: Record "ML G Row" temporary;
        TmpB: Record "ML G Row" temporary;
        Help: Codeunit "ML G Help";
        Single: Codeunit "ML G Single";
        FaceS: Interface "ML G Face";
        FaceN: Interface "ML G Face";
        VarT: Variant;
        VarR: Variant;
        Secret: SecretText;
        Ins: InStream;
        Dec: Decimal;
        Big: BigInteger;
        Cod: Code[10];
        Dat: Date;
        Tim: Time;
        Dtm: DateTime;
        Dur: Duration;
        Gd: Guid;
        Opt: Option A,B,C;
        En: Enum "ML G Enum";
        AskDump: Text;

    procedure IsFilled(): Boolean
    begin
        exit(Filled);
    end;

    procedure Fill()
    var
        FS: Codeunit "ML G Face Single";
        FN: Codeunit "ML G Face Normal";
        Sub: List of [Text];
        Child: JsonObject;
        Os: OutStream;
        I: Integer;
    begin
        FillSession := SessionId();
        Evaluate(Df, '<1M+2D>');
        Ch := 'Z';
        By := 200;
        ArrT[1] := 'a1';
        ArrT[3] := 'a3';
        ArrI[1] := 11;
        ArrI[3] := 33;
        LstI.Add(7);
        LstI.Add(8);
        LstC.Add('C1');
        LstG.Add('{00000000-0000-0000-0000-000000000007}');
        DictT.Add('k', 'v');
        Sub.Add('s1');
        DictL.Add(1, Sub);
        Tb.Append('tb');
        Bt.AddText('big');
        J.Add('k', 1);
        J.Add('o', Child);
        J.Get('o', JtIn);
        Ja.Add(5);
        Ja.Get(0, Jt);
        Xml := XmlDocument.Create();
        Xml.Add(XmlElement.Create('r'));
        Http.SetBaseAddress('https://example.com/');
        Row.SetRange("Object Type", Row."Object Type"::Table);
        Row.SetRange("Object ID", Database::"ML G Row");
        if Row.FindFirst() then;
        Rid := Row.RecordId();
        Rr.Open(Database::AllObj);
        Rr.Field(Row.FieldNo("Object Type")).SetRange(Row."Object Type"::Table);
        Rr.Field(Row.FieldNo("Object ID")).SetRange(Database::"ML G Row");
        if Rr.FindFirst() then;
        RrShut.Open(Database::AllObj);
        RrShut.Close();
        Fr := Rr.Field(Row.FieldNo("Object Name"));
        for I := 1 to 3 do begin
            Tmp.Init();
            Tmp."No." := I;
            Tmp.Txt := 't' + Format(I);
            Tmp.Insert();
        end;
        Tmp.Get(2);
        Tmp.SetRange("No.", 1, 3);
        TmpB.Init();
        TmpB."No." := 1;
        TmpB.B.CreateOutStream(Os);
        Os.WriteText('blobtext');
        TmpB.Insert();
        Help.Touch();
        Single.Touch();
        FaceS := FS;
        FaceS.Touch();
        FaceN := FN;
        FaceN.Touch();
        VarT := 'vtext';
        VarR := Tmp;
        Secret := SecretStrSubstNo('sx');
        TmpB.B.CreateInStream(Ins);
        Dec := 1.5;
        Big := 12;
        Cod := 'CODE1';
        Dat := DMY2Date(2, 1, 2020);
        Tim := 120000T;
        Dtm := CreateDateTime(Dat, Tim);
        Dur := 5000;
        Evaluate(Gd, '{00000000-0000-0000-0000-000000000007}');
        Opt := Opt::B;
        En := "ML G Enum"::Two;
        Filled := true;
    end;

    procedure Change()
    var
        Sub: List of [Text];
        Root: XmlElement;
        Os: OutStream;
    begin
        Evaluate(Df, '<1Y>');
        Ch := 'Q';
        By := 201;
        ArrT[2] := 'a2';
        ArrI[2] := 22;
        LstI.Add(9);
        LstC.Add('C2');
        LstG.Add('{00000000-0000-0000-0000-000000000008}');
        DictT.Add('k2', 'v2');
        Sub := DictL.Get(1);
        Sub.Add('s2');
        Tb.Append('+');
        Bt.AddText('+');
        J.Replace('k', 2);
        JtIn.AsObject().Add('in', 1);
        Ja.Add(6);
        Xml.GetRoot(Root);
        Root.Add(XmlElement.Create('c'));
        Http.SetBaseAddress('https://example.org/');
        Rr.Field(Row.FieldNo("Object Name")).Value := 'rrchanged';
        Tmp.Init();
        Tmp."No." := 4;
        Tmp.Insert();
        Tmp.Get(3);
        Tmp.SetRange("No.", 1, 4);
        Clear(TmpB.B);
        TmpB.B.CreateOutStream(Os);
        Os.WriteText('blob2');
        TmpB.Modify();
        Help.Touch();
        Single.Touch();
        FaceS.Touch();
        FaceN.Touch();
        VarT := 'vtext2';
        Clear(Secret);
        Dec += 1;
        Big += 1;
        Cod := 'CODE2';
        Dat := Dat + 1;
        Tim := 130000T;
        Dtm := Dtm + 1000;
        Dur += 1;
        Evaluate(Gd, '{00000000-0000-0000-0000-000000000009}');
        Opt := Opt::C;
        En := "ML G Enum"::One;
    end;

    procedure ReadStream(): Text
    var
        T: Text;
        Before: Boolean;
    begin
        Before := Ins.EOS();
        Ins.ReadText(T);
        exit('ins.eosBefore=' + Format(Before) + ';ins.read=' + T + ';ins.eosAfter=' + Format(Ins.EOS()));
    end;

    procedure StepTmp(): Text
    var
        Steps: Integer;
    begin
        Steps := Tmp.Next();
        exit('tmp.next=' + Format(Steps) + '/' + Format(Tmp."No."));
    end;

    procedure NoteAsk()
    begin
        if Filled then
            AskDump := Dump();
    end;

    procedure AskedDump(): Text
    begin
        exit(AskDump);
    end;

    procedure Dump(): Text
    var
        R: Text;
        T: Text;
        K: Text;
        G: Guid;
        C: Code[10];
        I: Integer;
        Sub: List of [Text];
        Root: XmlElement;
        VRow: Record "ML G Row" temporary;
        BIns: InStream;
    begin
        Add(R, 'filled', Format(Filled));
        Add(R, 'sameSession', Format(FillSession = SessionId()));
        Add(R, 'dateformula', Format(Df));
        I := Ch;
        Add(R, 'char', Format(I));
        I := By;
        Add(R, 'byte', Format(I));
        Add(R, 'arrText', ArrT[1] + ',' + ArrT[2] + ',' + ArrT[3]);
        Add(R, 'arrInt', Format(ArrI[1]) + ',' + Format(ArrI[2]) + ',' + Format(ArrI[3]));
        foreach I in LstI do
            K += Format(I) + ',';
        Add(R, 'listInt', K);
        K := '';
        foreach C in LstC do
            K += C + ',';
        Add(R, 'listCode', K);
        K := '';
        foreach G in LstG do
            K += Format(G) + ',';
        Add(R, 'listGuid', K);
        K := '';
        foreach T in DictT.Keys() do
            K += T + ':' + DictT.Get(T) + ',';
        Add(R, 'dictText', K);
        K := Format(DictL.Count()) + ':';
        if DictL.ContainsKey(1) then begin
            Sub := DictL.Get(1);
            foreach T in Sub do
                K += T + ',';
        end;
        Add(R, 'dictList', K);
        Add(R, 'textbuilder', Tb.ToText());
        K := '';
        if Bt.Length() > 0 then
            Bt.GetSubText(K, 1);
        Add(R, 'bigtext', K);
        J.WriteTo(T);
        Add(R, 'jsonobject', T);
        Ja.WriteTo(T);
        Add(R, 'jsonarray', T);
        K := 'none';
        if Jt.IsValue() then
            K := Jt.AsValue().AsText();
        Add(R, 'jsontoken', K);
        K := 'none';
        if JtIn.IsObject() then
            JtIn.WriteTo(K);
        Add(R, 'jsontokenIntoObject', K);
        K := 'none';
        if Xml.GetRoot(Root) then
            K := Root.Name() + '/' + Format(Root.GetChildElements().Count());
        Add(R, 'xml', K);
        Add(R, 'http', Http.GetBaseAddress());
        Add(R, 'recordid', Format(Rid.TableNo()) + '/' + Format(Rid = Row.RecordId()));
        Add(R, 'record', Row."Object Name" + '/filtered:' + Format(Row.GetFilters() <> ''));
        K := 'shut';
        if Rr.Number() <> 0 then
            K := Format(Rr.Number()) + '/' + Format(Rr.Field(Row.FieldNo("Object Name")).Value()) + '/filtered:' + Format(Rr.GetFilters() <> '');
        Add(R, 'recordref', K);
        Add(R, 'recordrefShutNo', Format(RrShut.Number()));
        K := '';
        if Rr.Number() <> 0 then
            K := Format(Fr.Number()) + '/' + Format(Fr.Value());
        Add(R, 'fieldref', K);
        Add(R, 'temprec', Format(Tmp.Count()) + '/cur:' + Format(Tmp."No.") + '/' + Tmp.Txt + '/filter:' + Tmp.GetFilter("No."));
        K := 'nohasvalue';
        if TmpB.B.HasValue() then begin
            TmpB.B.CreateInStream(BIns);
            BIns.ReadText(K);
        end;
        Add(R, 'blob', K);
        Add(R, 'cuvar', Format(Help.Count()));
        Add(R, 'cuvarSingle', Format(Single.Count()));
        K := 'unset';
        if Filled then
            K := Format(FaceS.Count());
        Add(R, 'faceSingle', K);
        K := 'unset';
        if Filled then
            K := Format(FaceN.Count());
        Add(R, 'faceNormal', K);
        K := 'none';
        if VarT.IsText() then
            K := VarT;
        Add(R, 'variantText', K);
        K := 'none';
        if VarR.IsRecord() then begin
            VRow.Copy(VarR, false);
            K := 'rec/' + Format(VRow."No.") + '/' + VRow.Txt;
        end;
        Add(R, 'variantRec', K);
        Add(R, 'secretEmpty', Format(Secret.IsEmpty()));
        Add(R, 'decimal', Format(Dec, 0, 9));
        Add(R, 'biginteger', Format(Big));
        Add(R, 'code', Cod);
        Add(R, 'date', Format(Dat, 0, 9));
        Add(R, 'time', Format(Tim, 0, 9));
        Add(R, 'datetime', Format(Dtm, 0, 9));
        Add(R, 'duration', Format(Dur, 0, 9));
        Add(R, 'guid', Format(Gd));
        Add(R, 'option', Format(Opt));
        Add(R, 'enum', Format(En));
        exit(R);
    end;

    local procedure Add(var R: Text; K: Text; V: Text)
    begin
        if R <> '' then
            R += ';';
        R += K + '=' + V;
    end;
}

codeunit 81438 "ML G Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Hold: Codeunit "ML G Hold";
    begin
        if not Hold.IsFilled() then
            Hold.Fill();
    end;
}

// Only a test inserts into "ML G Fresh", so this reads the holder at an ask made after the login.
codeunit 81439 "ML G Asks"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Hold: Codeunit "ML G Hold";
    begin
        if TableId = Database::"ML G Fresh" then
            Hold.NoteAsk();
    end;
}
