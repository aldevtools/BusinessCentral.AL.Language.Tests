// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app), DecimalCutValues.al
// Probe: values and versions are in the header of DecimalCutValues.al. 'cut' is E (or the cut new value 'cut2'), 'long' is L.
//   DecimalKeyCutStoredValue.al has Insert; this file has the other writers.
// Facts:
// - Modify, ModifyAll, Rename, RecordRef Insert and Modify, XmlPort import and an Insert from a temporary record store the value cut to 20
//   decimals. The temporary record keeps the long value.
// - Rename finds related rows by the cut old key and writes the cut new key into them, whether the variable holds the long value or not.
// BC versions: 27+

table 74924 "DKV Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Info; Integer) { }
    }
    keys { key(PK; Dc) { Clustered = true; } }
}

table 74925 "DKV Child In Key"
{
    DataClassification = SystemMetadata;

    fields { field(1; Ref; Decimal) { TableRelation = "DKV Parent".Dc; } }
    keys { key(PK; Ref) { Clustered = true; } }
}

table 74926 "DKV Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ref; Decimal) { TableRelation = "DKV Parent".Dc; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 74927 "DKV Pair Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Id; Integer) { }
    }
    keys { key(PK; Dc, Id) { Clustered = true; } }
}

table 74911 "DKV Pair Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ref; Decimal) { TableRelation = "DKV Pair Parent".Dc; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 74930 "DKV Single Import"
{
    UseRequestPage = false;
    Direction = Import;

    schema
    {
        textelement(root)
        {
            tableelement(Item; "DKV Single")
            {
                XmlName = 'row';
                fieldelement(Dc; Item.Dc) { }
                fieldelement(Id; Item.Id) { }
                fieldelement(Nk; Item.Nk) { }
            }
        }
    }
}

codeunit 74914 "DKV Writer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";

    local procedure Stored() S: Text
    var
        R: Record "DKV Single";
    begin
        SelectLatestVersion();
        if R.FindSet() then
            repeat
                S += StrSubstNo('(Id %1 Dc %2 Nk %3)', R.Id, V.Kind(R.Dc), V.Kind(R.Nk));
            until R.Next() = 0;
    end;

    local procedure Fresh()
    var
        R: Record "DKV Single";
    begin
        R.DeleteAll();
        R.Init();
        R.Dc := V.Parse('0.1');
        R.Nk := V.Parse('0.1');
        R.Id := 1;
        R.Insert();
    end;

    [Test]
    procedure Values_LongCutAndDiffAreDistinct()
    begin
        Observer.Observe('L=E', Format(V.L() = V.E(), 0, 9));
        Observer.Observe('E=D', Format(V.E() = V.D(), 0, 9));
        Observer.Observe('L=D', Format(V.L() = V.D(), 0, 9));
        Observer.Observe('Evaluate=L', Format(V.Parse(V.LongText()) = V.L(), 0, 9));
        Observer.Observe('Format L', Format(V.L(), 0, 9));
        Observer.Expect('L=E', 'false');
        Observer.Expect('E=D', 'false');
        Observer.Expect('L=D', 'false');
        Observer.Expect('Evaluate=L', 'true');
        Observer.Expect('Format L', '0.000000000012345679');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_FieldInNoKey_StoresCut()
    var
        R: Record "DKV Single";
    begin
        Fresh();
        R.FindFirst();
        R.Nk := V.L();
        R.Modify();
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 1 Dc 0.1 Nk cut)');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_FieldInNoKey_StoresCut()
    var
        R: Record "DKV Single";
    begin
        Fresh();
        R.ModifyAll(Nk, V.L());
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 1 Dc 0.1 Nk cut)');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OwnKey_StoresCut()
    var
        R: Record "DKV Single";
    begin
        Fresh();
        R.FindFirst();
        R.Rename(V.L());
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 1 Dc cut Nk 0.1)');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_FromTemporaryRecord_StoresCut()
    var
        Temp: Record "DKV Single" temporary;
        R: Record "DKV Single";
    begin
        R.DeleteAll();
        Temp.Dc := V.L();
        Temp.Nk := V.L();
        Temp.Id := 2;
        Temp.Insert();
        Temp.FindFirst();
        R.TransferFields(Temp);
        R.Insert();
        Observer.Observe('stored', Stored());
        Observer.Observe('temporary', V.Kind(Temp.Dc));
        Observer.Expect('stored', '(Id 2 Dc cut Nk cut)');
        Observer.Expect('temporary', 'long');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefInsert_StoresCut()
    var
        R: Record "DKV Single";
        Ref: RecordRef;
    begin
        R.DeleteAll();
        Ref.Open(Database::"DKV Single");
        Ref.Field(1).Value := V.L();
        Ref.Field(4).Value := V.L();
        Ref.Field(2).Value := 3;
        Ref.Insert();
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 3 Dc cut Nk cut)');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefModify_StoresCut()
    var
        Ref: RecordRef;
    begin
        Fresh();
        Ref.Open(Database::"DKV Single");
        Ref.FindFirst();
        Ref.Field(4).Value := V.L();
        Ref.Modify();
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 1 Dc 0.1 Nk cut)');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortImport_StoresCut()
    var
        R: Record "DKV Single";
        Blob: Record "DKV Blob";
        Import: XmlPort "DKV Single Import";
        Out: OutStream;
        Source: InStream;
    begin
        R.DeleteAll();
        Blob.Data.CreateOutStream(Out);
        Out.WriteText('<root><row><Dc>' + V.LongText() + '</Dc><Id>4</Id><Nk>' + V.LongText() + '</Nk></row></root>');
        Blob.Data.CreateInStream(Source);
        Import.SetSource(Source);
        Import.Import();
        Observer.Observe('stored', Stored());
        Observer.Expect('stored', '(Id 4 Dc cut Nk cut)');
        Observer.Verify();
    end;

    // Holds 1: the variable keeps L after Insert. 2: it keeps D. 3: it was read back from the database.
    local procedure Cascade(Holds: Integer; NewValue: Decimal)
    var
        Parent: Record "DKV Parent";
        Stored: Record "DKV Parent";
        InKey: Record "DKV Child In Key";
        Child: Record "DKV Child";
    begin
        Parent.DeleteAll();
        InKey.DeleteAll();
        Child.DeleteAll();
        Parent.Init();
        if Holds = 2 then
            Parent.Dc := V.D()
        else
            Parent.Dc := V.L();
        Parent.Insert();
        InKey.Ref := V.L();
        InKey.Insert();
        Child.Id := 1;
        Child.Ref := V.L();
        Child.Insert();
        if Holds = 3 then begin
            SelectLatestVersion();
            Parent.FindFirst();
        end;
        Observer.Observe('held', V.Kind(Parent.Dc));
        Observer.Observe('rename', Format(Parent.Rename(NewValue), 0, 9));
        SelectLatestVersion();
        Stored.FindFirst();
        Observer.Observe('parent', V.Kind(Stored.Dc));
        InKey.Reset();
        InKey.FindFirst();
        Observer.Observe('child in key', V.Kind(InKey.Ref));
        Child.Reset();
        Child.FindFirst();
        Observer.Observe('child not in key', V.Kind(Child.Ref));
    end;

    [Test]
    procedure RenameCascade_VariableLong_NewShort()
    begin
        Cascade(1, V.Parse('0.9'));
        ExpectCascade('long', '0.9');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCascade_VariableDiff_NewShort()
    begin
        Cascade(2, V.Parse('0.9'));
        ExpectCascade('diff', '0.9');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCascade_VariableReadBack_NewShort()
    begin
        Cascade(3, V.Parse('0.9'));
        ExpectCascade('cut', '0.9');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCascade_VariableLong_NewLong()
    begin
        Cascade(1, V.L2());
        ExpectCascade('long', 'cut2');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCascade_VariableReadBack_NewLong()
    begin
        Cascade(3, V.L2());
        ExpectCascade('cut', 'cut2');
        Observer.Verify();
    end;

    local procedure ExpectCascade(Held: Text; NewStored: Text)
    begin
        Observer.Expect('held', Held);
        Observer.Expect('rename', 'true');
        Observer.Expect('parent', NewStored);
        Observer.Expect('child in key', NewStored);
        Observer.Expect('child not in key', NewStored);
    end;

    [Test]
    procedure RenameCascade_TwoFieldParentKey_NewLong()
    var
        Parent: Record "DKV Pair Parent";
        Stored: Record "DKV Pair Parent";
        Child: Record "DKV Pair Child";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Parent.Dc := V.L();
        Parent.Id := 1;
        Parent.Insert();
        Child.Id := 1;
        Child.Ref := V.L();
        Child.Insert();
        Observer.Observe('held', V.Kind(Parent.Dc));
        Observer.Observe('rename', Format(Parent.Rename(V.L2(), 1), 0, 9));
        SelectLatestVersion();
        Stored.FindFirst();
        Child.Reset();
        Child.FindFirst();
        Observer.Observe('parent', V.Kind(Stored.Dc));
        Observer.Observe('child', V.Kind(Child.Ref));
        Observer.Expect('held', 'long');
        Observer.Expect('rename', 'true');
        Observer.Expect('parent', 'cut2');
        Observer.Expect('child', 'cut2');
        Observer.Verify();
    end;
}
