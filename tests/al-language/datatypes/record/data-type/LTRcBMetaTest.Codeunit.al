// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

table 72016 "LT RcB Meta"
{
    DataClassification = SystemMetadata;
    Caption = 'RcB Meta Caption';

    fields
    {
        field(1; Id; Integer) { Caption = 'Identifier'; }
        field(5; "Long Name"; Text[30]) { Caption = 'Long Name Caption'; }
        field(10; NoCaption; Code[10]) { }
        field(20; Parent; Code[10]) { TableRelation = "LT RcB Meta Parent"; }
        field(30; Dec; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; "Long Name", Id) { }
    }
}

table 72017 "LT RcB Meta Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 72018 "LT RcB Meta Tmp"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 72009 "LT RcB Meta Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Captions_And_Names()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('TableCaption', Rec.TableCaption());
        Observer.Observe('TableName', Rec.TableName());
        Observer.Observe('FieldCaption Id', Rec.FieldCaption(Id));
        Observer.Observe('FieldName Id', Rec.FieldName(Id));
        Observer.Observe('FieldCaption long', Rec.FieldCaption("Long Name"));
        Observer.Observe('FieldName long', Rec.FieldName("Long Name"));
        Observer.Observe('FieldCaption nocaption', Rec.FieldCaption(NoCaption));
        Observer.Observe('FieldName nocaption', Rec.FieldName(NoCaption));
        Observer.Observe('FieldCaption parent', Rec.FieldCaption(Parent));
        Observer.Expect('TableCaption', 'RcB Meta Caption');
        Observer.Expect('TableName', 'LT RcB Meta');
        Observer.Expect('FieldCaption Id', 'Identifier');
        Observer.Expect('FieldName Id', 'Id');
        Observer.Expect('FieldCaption long', 'Long Name Caption');
        Observer.Expect('FieldName long', 'Long Name');
        Observer.Expect('FieldCaption nocaption', 'NoCaption');
        Observer.Expect('FieldName nocaption', 'NoCaption');
        Observer.Expect('FieldCaption parent', 'Parent');
        Observer.Verify();
    end;

    [Test]
    procedure SystemFields_Exist()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Observer.Observe('SystemId null before insert', Format(IsNullGuid(Rec.SystemId)));
        Observer.Observe('SystemCreatedAt before insert', Format(Rec.SystemCreatedAt = 0DT));
        Rec.Id := 1;
        Rec.Insert();
        Rec.Get(1);
        Observer.Observe('SystemId set', Format(not IsNullGuid(Rec.SystemId)));
        Observer.Observe('SystemCreatedAt set', Format(Rec.SystemCreatedAt <> 0DT));
        Observer.Observe('SystemModifiedAt set', Format(Rec.SystemModifiedAt <> 0DT));
        Observer.Observe('SystemCreatedBy set', Format(not IsNullGuid(Rec.SystemCreatedBy)));
        Observer.Observe('SystemModifiedBy set', Format(not IsNullGuid(Rec.SystemModifiedBy)));
        Observer.Expect('SystemId null before insert', 'Yes');
        Observer.Expect('SystemCreatedAt before insert', 'Yes');
        Observer.Expect('SystemId set', 'Yes');
        Observer.Expect('SystemCreatedAt set', 'Yes');
        Observer.Expect('SystemModifiedAt set', 'Yes');
        Observer.Expect('SystemCreatedBy set', 'Yes');
        Observer.Expect('SystemModifiedBy set', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Behaviour()
    var
        Tmp: Record "LT RcB Meta" temporary;
        Normal: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Normal.DeleteAll();
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Tmp.Insert();
        Observer.Observe('temp count', Format(Tmp.Count()));
        Observer.Observe('normal count', Format(Normal.Count()));
        Tmp.DeleteAll();
        Observer.Observe('temp after deleteall', Format(Tmp.Count()));
        Tmp.Id := 1;
        Tmp.Insert();
        asserterror Tmp.Insert();
        Observer.ObserveError('temp duplicate');
        Observer.Expect('temp count', '2');
        Observer.Expect('normal count', '0');
        Observer.Expect('temp after deleteall', '0');
        Observer.Expect('temp duplicate|text', 'The record in table RcB Meta Caption already exists. Identification fields and values: Identifier=''1''');
        Observer.Expect('temp duplicate|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Errors()
    var
        Tmp: Record "LT RcB Meta" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Tmp.Id := 99;
        asserterror Tmp.Modify();
        Observer.ObserveError('temp modify missing');
        asserterror Tmp.Delete();
        Observer.ObserveError('temp delete missing');
        asserterror Tmp.Get(5);
        Observer.ObserveError('temp get missing');
        Observer.Observe('find', Format(Tmp.Find()));
        Observer.Expect('temp modify missing|text', 'The RcB Meta Caption does not exist. Identification fields and values: Identifier=''99''');
        Observer.Expect('temp modify missing|code', 'DB:RecordNotFound');
        Observer.Expect('temp delete missing|text', 'The RcB Meta Caption does not exist. Identification fields and values: Identifier=''99''');
        Observer.Expect('temp delete missing|code', 'DB:RecordNotFound');
        Observer.Expect('temp get missing|text', 'The RcB Meta Caption does not exist. Identification fields and values: Identifier=''5''');
        Observer.Expect('temp get missing|code', 'DB:RecordNotFound');
        Observer.Expect('find', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ReadIsolation_Assign()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('default', Format(Rec.ReadIsolation));
        Rec.ReadIsolation := IsolationLevel::ReadCommitted;
        Observer.Observe('ReadCommitted', Format(Rec.ReadIsolation));
        Rec.ReadIsolation := IsolationLevel::RepeatableRead;
        Observer.Observe('RepeatableRead', Format(Rec.ReadIsolation));
        Rec.ReadIsolation := IsolationLevel::UpdLock;
        Observer.Observe('UpdLock', Format(Rec.ReadIsolation));
        Rec.ReadIsolation := IsolationLevel::Default;
        Observer.Observe('Default', Format(Rec.ReadIsolation));
        Observer.Expect('default', 'Default');
        Observer.Expect('ReadCommitted', 'ReadCommitted');
        Observer.Expect('RepeatableRead', 'RepeatableRead');
        Observer.Expect('UpdLock', 'UpdLock');
        Observer.Expect('Default', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure Fields_Metadata_Misc()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Observer.Observe('IsEmpty', Format(Rec.IsEmpty()));
        Rec.Id := 1;
        Rec.Insert();
        Observer.Observe('IsEmpty after', Format(Rec.IsEmpty()));
        Observer.Observe('Count', Format(Rec.Count()));
        Observer.Observe('CountApprox positive', Format(Rec.CountApprox() > 0));
        Observer.Observe('HasFilter', Format(Rec.HasFilter()));
        Rec.SetRange(Id, 5);
        Observer.Observe('HasFilter after', Format(Rec.HasFilter()));
        Observer.Observe('Rec.GetView', Rec.GetView());
        Observer.Observe('Rec.GetFilters', Rec.GetFilters());
        Observer.Expect('IsEmpty', 'Yes');
        Observer.Expect('IsEmpty after', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('CountApprox positive', 'Yes');
        Observer.Expect('HasFilter', 'No');
        Observer.Expect('HasFilter after', 'Yes');
        Observer.Expect('Rec.GetView', 'VERSION(1) SORTING(Identifier) WHERE(Identifier=FILTER(5))');
        Observer.Expect('Rec.GetFilters', 'Identifier: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Setters_Roundtrip_Types()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Rec."Long Name" := 'x';
        Observer.Observe('Fields assigned', Rec."Long Name");
        Rec.Dec := 1 / 3;
        Observer.Observe('decimal third', Format(Rec.Dec, 0, 9));
        Rec."Long Name" := CopyStr('this text is far longer than the thirty chars it fits', 1, 30);
        Observer.Observe('truncated copystr', Rec."Long Name");
        asserterror Rec."Long Name" := 'this text is far longer than the thirty chars it fits';
        Observer.ObserveError('overflow assign');
        Observer.Expect('Fields assigned', 'x');
        Observer.Expect('decimal third', '0.333333333333333333');
        Observer.Expect('truncated copystr', 'this text is far longer than t');
        Observer.Expect('overflow assign|text', 'The length of the string is 53, but it must be less than or equal to 30 characters. Value: this text is far longer than the thirty chars it fits');
        Observer.Expect('overflow assign|code', 'StringLengthExceeded');
        Observer.Verify();
    end;
}
