// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 74971, log 74972, test codeunit 74973; writer QD: table 86510, manual subscriber codeunits 86511 and 86512 (ModifyAll over a row that has the value, with and without modify subscribers)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Modify() on a record with no field changed: whether SystemRowVersion changes (in the variable after the call and when the row is read again), whether the OnModify trigger runs, and whether xRec equals Rec in it; Modify(true), Modify(false) and ModifyAll with the same value; Modify with one field changed. Row versions are compared with each other, never asserted as numbers. ModifyAll with the same value is asserted for its trace only: whether it changes the row version differs between the local container (unchanged) and the CI container (changed), so the row version is not asserted for it.
// Writer QF: tables 86647 (no trigger) and 86648 (OnModify trigger), with no modify-event subscriber declared anywhere; tests QF_* in 74973.
//   Result: ModifyAll(Qty, 5, false) writes in bulk: the row that already had Qty 5 gets a new SystemModifiedAt and SystemRowVersion on both
//   tables, and the OnModify trigger does not run.
// BC versions: 29 (27 and 28 by CI)

table 74971 "LT MW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        L: Codeunit "LT MW Log";
    begin
        L.Add('OnModify rec=' + Rec.Name + '/' + Format(Rec.Qty) + ' xrec=' + xRec.Name + '/' + Format(xRec.Qty));
    end;
}

codeunit 74972 "LT MW Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

codeunit 74973 "LT Modify Without Change"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT MW Row";
        Other: Record "LT MW Row";
    begin
        Row.DeleteAll();
        Row.Id := 1; Row.Name := 'one'; Row.Qty := 5; Row.Insert();
        Other.Id := 2; Other.Name := 'two'; Other.Qty := 6; Other.Insert();
    end;

    local procedure Version(Id: Integer): BigInteger
    var
        Row: Record "LT MW Row";
    begin
        Row.Get(Id);
        exit(Row.SystemRowVersion);
    end;

    [Test]
    procedure Modify_NoFieldChanged_RowVersionAndTrigger()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        L.Take();
        Row.Get(1);
        Row.Modify();
        Observer.Observe('db_version_same', Format(Version(1) = Before));
        Observer.Observe('db_version_greater', Format(Version(1) > Before));
        Observer.Observe('var_version_same', Format(Row.SystemRowVersion = Before));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_same', 'Yes');
        Observer.Expect('db_version_greater', 'No');
        Observer.Expect('var_version_same', 'Yes');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RunTriggerTrue_NoFieldChanged()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        L.Take();
        Row.Get(1);
        Row.Modify(true);
        Observer.Observe('db_version_same', Format(Version(1) = Before));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_same', 'Yes');
        Observer.Expect('trace', 'OnModify rec=one/5 xrec=one/5;');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RunTriggerFalse_NoFieldChanged()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        L.Take();
        Row.Get(1);
        Row.Modify(false);
        Observer.Observe('db_version_same', Format(Version(1) = Before));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_same', 'Yes');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_FieldAssignedSameValue()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        L.Take();
        Row.Get(1);
        Row.Name := 'one';
        Row.Qty := 5;
        Row.Modify();
        Observer.Observe('db_version_same', Format(Version(1) = Before));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_same', 'Yes');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_OneFieldChanged()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Other: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        Other := Version(2);
        L.Take();
        Row.Get(1);
        Row.Qty := 7;
        Row.Modify();
        Observer.Observe('db_version_same', Format(Version(1) = Before));
        Observer.Observe('db_version_greater', Format(Version(1) > Before));
        Observer.Observe('var_version_equals_db', Format(Row.SystemRowVersion = Version(1)));
        Observer.Observe('other_row_same', Format(Version(2) = Other));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_same', 'No');
        Observer.Expect('db_version_greater', 'Yes');
        Observer.Expect('var_version_equals_db', 'Yes');
        Observer.Expect('other_row_same', 'Yes');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_TwiceWithoutChange_AfterRealChange()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Changed: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.Get(1);
        Row.Qty := 7;
        Row.Modify();
        Changed := Version(1);
        L.Take();
        Row.Modify();
        Observer.Observe('second_modify_same', Format(Version(1) = Changed));
        Row.Get(1);
        Row.Modify();
        Observer.Observe('reread_modify_same', Format(Version(1) = Changed));
        Observer.Observe('trace', L.Take());
        Observer.Expect('second_modify_same', 'Yes');
        Observer.Expect('reread_modify_same', 'Yes');
        Observer.Expect('trace', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_RunTriggerTrue_OneFieldChanged()
    var
        Row: Record "LT MW Row";
        L: Codeunit "LT MW Log";
        Before: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Before := Version(1);
        L.Take();
        Row.Get(1);
        Row.Qty := 7;
        Row.Modify(true);
        Observer.Observe('db_version_greater', Format(Version(1) > Before));
        Observer.Observe('trace', L.Take());
        Observer.Expect('db_version_greater', 'Yes');
        Observer.Expect('trace', 'OnModify rec=one/7 xrec=one/7;');
        Observer.Verify();
    end;
}

table 86510 "LT QD MW Sub Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 86511 "LT QD MW After Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT QD MW Sub Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "LT QD MW Sub Row"; var xRec: Record "LT QD MW Sub Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT MW Log";
    begin
        L.Add('after ' + Format(Rec.Id) + ' rec=' + Format(Rec.Qty) + ' xrec=' + Format(xRec.Qty));
    end;
}

codeunit 86512 "LT QD MW Before Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT QD MW Sub Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT QD MW Sub Row"; var xRec: Record "LT QD MW Sub Row"; RunTrigger: Boolean)
    var
        L: Codeunit "LT MW Log";
    begin
        L.Add('before ' + Format(Rec.Id) + ' rec=' + Format(Rec.Qty) + ' xrec=' + Format(xRec.Qty));
    end;
}

table 86647 "LT QF MW Plain Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 86648 "LT QF MW Trg Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    var
        L: Codeunit "LT MW Log";
    begin
        L.Add('OnModify ' + Format(Rec.Id));
    end;
}
