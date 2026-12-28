// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/datatransfer/datatransfer-data-type
// Scope: in-scope
// Fixtures used: own objects 86941-86950; codeunit 74900 "DKV Values" and tables "DKV Single", "DKV Pair" (DecimalCutValues.al)
// local object: the cells need a Decimal in the whole primary key, in no key, in the first field of a two-field key, alone in a unique key
//   and alone in a secondary key without properties, as source, filtered destination, constant target and join field; ids were free on
//   master and on the open pull requests.
// Facts: what DataTransfer does with a Decimal of more than 20 decimals, run in OnInstallAppPerCompany.
// Values and row lists as in DecimalCutValues.al. Each filter cell records five results: =L, =E, =D, >=L, <L.
// Probe: measured on local BC 28.5 (standalone app).
// BC versions: 27+; the destination filter cells 28+ (AddDestinationFilter does not compile before)

table 86941 "DKVT Keyed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Pl; Decimal) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueValue; Uq) { Unique = true; }
        key(PlainValue; Pl) { }
    }
}

table 86942 "DKVT Dest PK"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Hit; Integer) { }
    }
    keys { key(PK; Dc) { Clustered = true; } }
}

table 86943 "DKVT Dest Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Hit; Integer) { }
    }
    keys { key(PK; Dc, Id) { Clustered = true; } }
}

table 86944 "DKVT Dest Unique"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Hit; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueValue; Dc) { Unique = true; }
    }
}

table 86945 "DKVT Dest Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Hit; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(PlainValue; Dc) { }
    }
}

table 86946 "DKVT Dest No Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
        field(3; Hit; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 86947 "DKVT Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Tag; Code[20]) { }
        field(2; Id; Integer) { }
    }
    keys { key(PK; Tag, Id) { Clustered = true; } }
}

table 86948 "DKVT Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[30]) { }
        field(2; Txt; Text[250]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 86949 "DKVT Transfer Install"
{
    Subtype = Install;

    var
        V: Codeunit "DKV Values";

    trigger OnInstallAppPerCompany()
    var
        Kind: Integer;
        F: Integer;
    begin
        SeedSources();
        for Kind := 1 to 5 do
            for F := 1 to 5 do begin
                CopyRowsSourceFilter(Kind, F);
                CopyFieldsSourceFilter(Kind, F);
#if BC28PLUS
                CopyFieldsDestinationFilter(Kind, F);
#endif
            end;
        for Kind := 1 to 5 do
            CopyRowsConstant(Kind);
        for Kind := 3 to 5 do
            CopyFieldsConstant(Kind);
        Join(1);
        Join(4);
    end;

    local procedure SeedSources()
    var
        Log: Record "DKVT Log";
        Rows: Record "DKVT Rows";
        Keyed: Record "DKVT Keyed";
        I: Integer;
        Value: Decimal;
    begin
        Log.DeleteAll();
        Rows.DeleteAll();
        Keyed.DeleteAll();
        V.Seed();
        for I := 1 to 3 do begin
            case I of
                1:
                    Value := 0.000000000001;
                2:
                    Value := V.L();
                3:
                    Value := V.Parse('0.5');
            end;
            Keyed.Init();
            Keyed.Id := I;
            Keyed.Uq := Value;
            Keyed.Pl := Value;
            Keyed.Insert();
        end;
    end;

    local procedure Put(C: Text; T: Text)
    var
        Log: Record "DKVT Log";
    begin
        Log."Code" := CopyStr(C, 1, 30);
        Log.Txt := CopyStr(T, 1, 250);
        Log.Insert();
    end;

    // Kind 1 whole primary key, 2 first of two key fields, 3 unique key, 4 secondary key without properties, 5 no key.
    local procedure DestinationTable(Kind: Integer): Integer
    begin
        case Kind of
            1:
                exit(Database::"DKVT Dest PK");
            2:
                exit(Database::"DKVT Dest Pair");
            3:
                exit(Database::"DKVT Dest Unique");
            4:
                exit(Database::"DKVT Dest Plain");
            5:
                exit(Database::"DKVT Dest No Key");
        end;
    end;

    local procedure SourceTable(Kind: Integer): Integer
    begin
        case Kind of
            1, 5:
                exit(Database::"DKV Single");
            2:
                exit(Database::"DKV Pair");
            3, 4:
                exit(Database::"DKVT Keyed");
        end;
    end;

    local procedure SourceField(Kind: Integer): Integer
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        Keyed: Record "DKVT Keyed";
    begin
        case Kind of
            1:
                exit(Single.FieldNo(Dc));
            2:
                exit(Pair.FieldNo(Dc));
            3:
                exit(Keyed.FieldNo(Uq));
            4:
                exit(Keyed.FieldNo(Pl));
            5:
                exit(Single.FieldNo(Nk));
        end;
    end;

    local procedure SourceId(Kind: Integer): Integer
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        Keyed: Record "DKVT Keyed";
    begin
        case Kind of
            1, 5:
                exit(Single.FieldNo(Id));
            2:
                exit(Pair.FieldNo(Id));
            3, 4:
                exit(Keyed.FieldNo(Id));
        end;
    end;

    local procedure SourceFilter(var DT: DataTransfer; FieldNo: Integer; F: Integer)
    begin
        case F of
            1:
                DT.AddSourceFilter(FieldNo, '=%1', V.L());
            2:
                DT.AddSourceFilter(FieldNo, '=%1', V.E());
            3:
                DT.AddSourceFilter(FieldNo, '=%1', V.D());
            4:
                DT.AddSourceFilter(FieldNo, '>=%1', V.L());
            5:
                DT.AddSourceFilter(FieldNo, '<%1', V.L());
        end;
    end;

    // Destination rows 1, 2, 3 hold the given values in Dc.
    local procedure SeedDestination(TableNo: Integer; V1: Decimal; V2: Decimal; V3: Decimal)
    var
        Ref: RecordRef;
        I: Integer;
    begin
        Ref.Open(TableNo);
        Ref.DeleteAll();
        for I := 1 to 3 do begin
            Ref.Init();
            case I of
                1:
                    Ref.Field(1).Value := V1;
                2:
                    Ref.Field(1).Value := V2;
                3:
                    Ref.Field(1).Value := V3;
            end;
            Ref.Field(2).Value := I;
            Ref.Field(3).Value := 0;
            Ref.Insert();
        end;
        Ref.Close();
    end;

    local procedure Hits(TableNo: Integer) S: Text
    var
        Ref: RecordRef;
        Hit: Integer;
        I: Integer;
        Id: Integer;
    begin
        Ref.Open(TableNo);
        for I := 1 to 3 do begin
            Ref.Field(2).SetRange(I);
            if Ref.FindFirst() then begin
                Hit := Ref.Field(3).Value;
                Id := Ref.Field(2).Value;
                if Hit <> 0 then
                    S += Format(Id);
            end;
        end;
        Ref.Close();
    end;

    local procedure CopyRowsSourceFilter(Kind: Integer; F: Integer)
    var
        Rows: Record "DKVT Rows";
        DT: DataTransfer;
        Tag: Code[20];
        S: Text;
    begin
        Tag := CopyStr(StrSubstNo('%1-%2', Kind, F), 1, 20);
        DT.SetTables(SourceTable(Kind), Database::"DKVT Rows");
        DT.AddFieldValue(SourceId(Kind), Rows.FieldNo(Id));
        DT.AddConstantValue(Tag, Rows.FieldNo(Tag));
        SourceFilter(DT, SourceField(Kind), F);
        DT.CopyRows();
        Rows.SetRange(Tag, Tag);
        if Rows.FindSet() then
            repeat
                S += Format(Rows.Id);
            until Rows.Next() = 0;
        Put('CR' + Tag, S);
    end;

    local procedure CopyFieldsSourceFilter(Kind: Integer; F: Integer)
    var
        DT: DataTransfer;
    begin
        SeedDestination(Database::"DKVT Dest No Key", 0, 0, 0);
        DT.SetTables(SourceTable(Kind), Database::"DKVT Dest No Key");
        DT.AddFieldValue(SourceId(Kind), 3);
        DT.AddJoin(SourceId(Kind), 2);
        SourceFilter(DT, SourceField(Kind), F);
        DT.CopyFields();
        Put('CF' + StrSubstNo('%1-%2', Kind, F), Hits(Database::"DKVT Dest No Key"));
    end;

#if BC28PLUS
    local procedure CopyFieldsDestinationFilter(Kind: Integer; F: Integer)
    var
        Single: Record "DKV Single";
        DT: DataTransfer;
    begin
        SeedDestination(DestinationTable(Kind), 0.000000000001, V.L(), V.Parse('0.5'));
        DT.SetTables(Database::"DKV Single", DestinationTable(Kind));
        DT.AddFieldValue(Single.FieldNo(Id), 3);
        DT.AddJoin(Single.FieldNo(Id), 2);
        case F of
            1:
                DT.AddDestinationFilter(1, '=%1', V.L());
            2:
                DT.AddDestinationFilter(1, '=%1', V.E());
            3:
                DT.AddDestinationFilter(1, '=%1', V.D());
            4:
                DT.AddDestinationFilter(1, '>=%1', V.L());
            5:
                DT.AddDestinationFilter(1, '<%1', V.L());
        end;
        DT.CopyFields();
        Put('DF' + StrSubstNo('%1-%2', Kind, F), Hits(DestinationTable(Kind)));
    end;
#endif

    local procedure Stored(TableNo: Integer) S: Text
    var
        Ref: RecordRef;
        Value: Decimal;
    begin
        SelectLatestVersion();
        Ref.Open(TableNo);
        if Ref.FindFirst() then begin
            Value := Ref.Field(1).Value;
            S := V.Kind(Value);
        end;
        Ref.Close();
    end;

    local procedure CopyRowsConstant(Kind: Integer)
    var
        Single: Record "DKV Single";
        Ref: RecordRef;
        DT: DataTransfer;
    begin
        Ref.Open(DestinationTable(Kind));
        Ref.DeleteAll();
        Ref.Close();
        DT.SetTables(Database::"DKV Single", DestinationTable(Kind));
        DT.AddFieldValue(Single.FieldNo(Id), 2);
        DT.AddConstantValue(V.L(), 1);
        DT.AddSourceFilter(Single.FieldNo(Id), '=%1', 1);
        DT.CopyRows();
        Put('RC' + Format(Kind), Stored(DestinationTable(Kind)));
    end;

    local procedure CopyFieldsConstant(Kind: Integer)
    var
        Single: Record "DKV Single";
        Ref: RecordRef;
        DT: DataTransfer;
    begin
        Ref.Open(DestinationTable(Kind));
        Ref.DeleteAll();
        Ref.Init();
        Ref.Field(1).Value := V.Parse('0.1');
        Ref.Field(2).Value := 1;
        Ref.Insert();
        Ref.Close();
        DT.SetTables(Database::"DKV Single", DestinationTable(Kind));
        DT.AddConstantValue(V.L(), 1);
        DT.AddJoin(Single.FieldNo(Id), 2);
        DT.CopyFields();
        Put('FC' + Format(Kind), Stored(DestinationTable(Kind)));
    end;

    // The source rows hold the value written from L, destination row 2 is written from D: two values with the same 20 decimals.
    local procedure Join(SourceFieldNo: Integer)
    var
        Single: Record "DKV Single";
        DT: DataTransfer;
    begin
        SeedDestination(Database::"DKVT Dest No Key", 0.000000000001, V.D(), V.Parse('0.5'));
        DT.SetTables(Database::"DKV Single", Database::"DKVT Dest No Key");
        DT.AddFieldValue(Single.FieldNo(Id), 3);
        DT.AddJoin(SourceFieldNo, 1);
        DT.CopyFields();
        Put('JN' + Format(SourceFieldNo), Hits(Database::"DKVT Dest No Key"));
    end;
}

codeunit 86950 "DKVT Transfer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";

    local procedure Logged(C: Text): Text
    var
        Log: Record "DKVT Log";
    begin
        if not Log.Get(CopyStr(C, 1, 30)) then
            exit('no log');
        if Log.Txt = '' then
            exit('-');
        exit(Log.Txt);
    end;

    // Expected holds the five row lists of =L, =E, =D, >=L and <L, separated by a slash.
    local procedure Five(Prefix: Text; Kind: Integer; Expected: Text)
    var
        S: Text;
        F: Integer;
    begin
        for F := 1 to 5 do begin
            if F > 1 then
                S += '/';
            S += Logged(Prefix + StrSubstNo('%1-%2', Kind, F));
        end;
        Observer.Observe(Prefix + Format(Kind), S);
        Observer.Expect(Prefix + Format(Kind), Expected);
        Observer.Verify();
    end;

    local procedure One(C: Text; Expected: Text)
    begin
        Observer.Observe(C, Logged(C));
        Observer.Expect(C, Expected);
    end;

    [Test]
    procedure CopyRows_SourceFilter_WholePrimaryKey()
    begin
        Five('CR', 1, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyRows_SourceFilter_FirstOfTwoKeyFields()
    begin
        Five('CR', 2, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyRows_SourceFilter_UniqueKey()
    begin
        Five('CR', 3, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyRows_SourceFilter_SecondaryKey()
    begin
        Five('CR', 4, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyRows_SourceFilter_NoKey()
    begin
        Five('CR', 5, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_SourceFilter_WholePrimaryKey()
    begin
        Five('CF', 1, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_SourceFilter_FirstOfTwoKeyFields()
    begin
        Five('CF', 2, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_SourceFilter_UniqueKey()
    begin
        Five('CF', 3, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_SourceFilter_SecondaryKey()
    begin
        Five('CF', 4, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_SourceFilter_NoKey()
    begin
        Five('CF', 5, '2/2/2/23/1');
    end;

#if BC28PLUS
    [Test]
    procedure CopyFields_DestinationFilter_WholePrimaryKey()
    begin
        Five('DF', 1, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_DestinationFilter_FirstOfTwoKeyFields()
    begin
        Five('DF', 2, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_DestinationFilter_UniqueKey()
    begin
        Five('DF', 3, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_DestinationFilter_SecondaryKey()
    begin
        Five('DF', 4, '2/2/2/23/1');
    end;

    [Test]
    procedure CopyFields_DestinationFilter_NoKey()
    begin
        Five('DF', 5, '2/2/2/23/1');
    end;
#endif

    [Test]
    procedure CopyRows_ConstantValue_StoresCut()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 5 do
            One('RC' + Format(Kind), 'cut');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFields_ConstantValue_StoresCut()
    var
        Kind: Integer;
    begin
        for Kind := 3 to 5 do
            One('FC' + Format(Kind), 'cut');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFields_Join_ComparesStoredValues()
    begin
        One('JN1', '123');
        One('JN4', '123');
        Observer.Verify();
    end;
}
