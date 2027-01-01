// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "LT PEN A Row" (99660, XApp A, PaXaOps.al), "MD RelFam XA Target"
//   (79962, XApp A, RelationFamiliesXa.al) and "LOF XA Row" (86534, XApp A, LofXaLongList.al). Own objects 67913..67917: same-app
//   related tables 67913..67915, source table 67916 and test codeunit 67917.
// Object ids: this app tables 67913..67916, codeunit 67917.
// local object: the source FlowFields, their unconditional no-field TableRelation, and the same-app related tables' primary key shapes
//   are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a FlowField with an unconditional TableRelation that
//   names a table and no field, across same-app (aaa-) and cross-app (aba-) targets, source types/lengths, primary key types and one
//   where() condition (const, filter, field) -- the FlowField combinations left out of FieldRelationFieldNoFamilies.al (corpus PR 2396).
// Each test reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// Cells (36), by the name of the test FieldTable_<Group>_<Cell>:
//   Code10Key   Code[10] FlowField onto a Code[10] primary key (this app 67913 and XApp A 99660), plain and with one const/filter/field where().
//   Code20Key   Code[20] FlowField onto a Code[20] primary key (this app 67914 and XApp A 79962), plain and with one const/filter/field where().
//   Lengths     Code[10], Code[2048] and Text[100] FlowFields onto a Code[20] primary key (this app 67914 and XApp A 79962), plain and with one const where().
//   IntKey      Integer FlowField onto an Integer primary key (this app 67915 and XApp A 86534), plain and with one const/filter/field where().
// Nothing is written and no row is read but those of the Field table.
// Not measured:
//   - FlowFields inside table extensions or with modify();
//   - FlowFields onto composite keys, temporary/obsolete/internal related tables, or conditional relations;
//   - where() with two or more conditions on a FlowField.
// BC versions: 27, 28, 29

table 67913 "MD RelFlow Target Code10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Tag; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 67914 "MD RelFlow Target Code20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Tag; Code[20]) { }
        field(3; ValCode10; Code[10]) { }
        field(4; ValCode20; Code[20]) { }
        field(5; ValCode2048; Code[2048]) { }
        field(6; ValText100; Text[100]) { }
        field(7; ValInt; Integer) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 67915 "MD RelFlow Target Int"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 67916 "MD RelFlow Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; FilterCode; Code[20]) { }
        field(3; FilterText; Text[30]) { }

        // Code10Key: Code[10] FlowField onto Code[10] PK (same app and XApp A), plain and one where().
        field(10; Code10OwnPlain; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code10";
            Editable = false;
        }
        field(11; Code10OwnWhereConst; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code10" where(Tag = const('A'));
            Editable = false;
        }
        field(12; Code10OwnWhereFilter; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code10" where(Tag = filter('A*'));
            Editable = false;
        }
        field(13; Code10OwnWhereField; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code10" where(Tag = field(FilterCode));
            Editable = false;
        }
        field(14; Code10OtherPlain; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "LT PEN A Row";
            Editable = false;
        }
        field(15; Code10OtherWhereConst; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "LT PEN A Row" where(Val = const('A'));
            Editable = false;
        }
        field(16; Code10OtherWhereFilter; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "LT PEN A Row" where(Val = filter('A*'));
            Editable = false;
        }
        field(17; Code10OtherWhereField; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "LT PEN A Row" where(Val = field(FilterText));
            Editable = false;
        }

        // Code20Key: Code[20] FlowField onto Code[20] PK (same app and XApp A), plain and one where().
        field(20; Code20OwnPlain; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20";
            Editable = false;
        }
        field(21; Code20OwnWhereConst; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = const('A'));
            Editable = false;
        }
        field(22; Code20OwnWhereFilter; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = filter('A*'));
            Editable = false;
        }
        field(23; Code20OwnWhereField; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = field(FilterCode));
            Editable = false;
        }
        field(24; Code20OtherPlain; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target";
            Editable = false;
        }
        field(25; Code20OtherWhereConst; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
            Editable = false;
        }
        field(26; Code20OtherWhereFilter; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'));
            Editable = false;
        }
        field(27; Code20OtherWhereField; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode20 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = field(FilterCode));
            Editable = false;
        }

        // Lengths: Code[10], Code[2048] and Text[100] FlowFields onto Code[20] PK (same app and XApp A), plain and const where().
        field(30; LenCode10OwnPlain; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20";
            Editable = false;
        }
        field(31; LenCode10OwnWhereConst; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = const('A'));
            Editable = false;
        }
        field(32; LenCode10OtherPlain; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target";
            Editable = false;
        }
        field(33; LenCode10OtherWhereConst; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode10 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
            Editable = false;
        }
        field(34; LenCode2048OwnPlain; Code[2048])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode2048 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20";
            Editable = false;
        }
        field(35; LenCode2048OwnWhereConst; Code[2048])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode2048 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = const('A'));
            Editable = false;
        }
        field(36; LenCode2048OtherPlain; Code[2048])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode2048 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target";
            Editable = false;
        }
        field(37; LenCode2048OtherWhereConst; Code[2048])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValCode2048 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
            Editable = false;
        }
        field(38; LenText100OwnPlain; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValText100 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20";
            Editable = false;
        }
        field(39; LenText100OwnWhereConst; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValText100 where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Code20" where(Tag = const('A'));
            Editable = false;
        }
        field(40; LenText100OtherPlain; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValText100 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target";
            Editable = false;
        }
        field(41; LenText100OtherWhereConst; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValText100 where("Code" = field("No.")));
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
            Editable = false;
        }

        // IntKey: Integer FlowField onto Integer PK (same app and XApp A), plain and one where().
        field(50; IntOwnPlain; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Int";
            Editable = false;
        }
        field(51; IntOwnWhereConst; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Int" where(Tag = const('A'));
            Editable = false;
        }
        field(52; IntOwnWhereFilter; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Int" where(Tag = filter('A*'));
            Editable = false;
        }
        field(53; IntOwnWhereField; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "MD RelFlow Target Int" where(Tag = field(FilterCode));
            Editable = false;
        }
        field(54; IntOtherPlain; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "LOF XA Row";
            Editable = false;
        }
        field(55; IntOtherWhereConst; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "LOF XA Row" where(Name = const('A'));
            Editable = false;
        }
        field(56; IntOtherWhereFilter; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "LOF XA Row" where(Name = filter('A*'));
            Editable = false;
        }
        field(57; IntOtherWhereField; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("MD RelFlow Target Code20".ValInt where("Code" = field("No.")));
            TableRelation = "LOF XA Row" where(Name = field(FilterText));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 67917 "MD RelFlow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field, as RelationTableNo/RelationFieldNo; "no row": Get found none.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(TableNo, FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code10" (this app, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_ownplain', Database::"MD RelFlow Source", 10);
        Observer.Expect('code10key_ownplain', '67913/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code10" where(Tag = const('A')) (this app, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_ownwhereconst', Database::"MD RelFlow Source", 11);
        Observer.Expect('code10key_ownwhereconst', '67913/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code10" where(Tag = filter('A*')) (this app, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OwnWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_ownwherefilter', Database::"MD RelFlow Source", 12);
        Observer.Expect('code10key_ownwherefilter', '67913/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code10" where(Tag = field(FilterCode)) (this app, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OwnWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_ownwherefield', Database::"MD RelFlow Source", 13);
        Observer.Expect('code10key_ownwherefield', '67913/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "LT PEN A Row" (XApp A, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_otherplain', Database::"MD RelFlow Source", 14);
        Observer.Expect('code10key_otherplain', '99660/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "LT PEN A Row" where(Val = const('A')) (XApp A, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_otherwhereconst', Database::"MD RelFlow Source", 15);
        Observer.Expect('code10key_otherwhereconst', '99660/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "LT PEN A Row" where(Val = filter('A*')) (XApp A, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OtherWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_otherwherefilter', Database::"MD RelFlow Source", 16);
        Observer.Expect('code10key_otherwherefilter', '99660/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "LT PEN A Row" where(Val = field(FilterText)) (XApp A, key Code[10]).
    [Test]
    procedure FieldTable_Code10Key_OtherWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code10key_otherwherefield', Database::"MD RelFlow Source", 17);
        Observer.Expect('code10key_otherwherefield', '99660/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFlow Target Code20" (this app, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_ownplain', Database::"MD RelFlow Source", 20);
        Observer.Expect('code20key_ownplain', '67914/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = const('A')) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_ownwhereconst', Database::"MD RelFlow Source", 21);
        Observer.Expect('code20key_ownwhereconst', '67914/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = filter('A*')) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OwnWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_ownwherefilter', Database::"MD RelFlow Source", 22);
        Observer.Expect('code20key_ownwherefilter', '67914/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = field(FilterCode)) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OwnWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_ownwherefield', Database::"MD RelFlow Source", 23);
        Observer.Expect('code20key_ownwherefield', '67914/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_otherplain', Database::"MD RelFlow Source", 24);
        Observer.Expect('code20key_otherplain', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_otherwhereconst', Database::"MD RelFlow Source", 25);
        Observer.Expect('code20key_otherwhereconst', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = filter('A*')) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OtherWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_otherwherefilter', Database::"MD RelFlow Source", 26);
        Observer.Expect('code20key_otherwherefilter', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = field(FilterCode)) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Code20Key_OtherWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20key_otherwherefield', Database::"MD RelFlow Source", 27);
        Observer.Expect('code20key_otherwherefield', '79962/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code20" (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code10OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code10ownplain', Database::"MD RelFlow Source", 30);
        Observer.Expect('lengths_code10ownplain', '67914/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = const('A')) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code10OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code10ownwhereconst', Database::"MD RelFlow Source", 31);
        Observer.Expect('lengths_code10ownwhereconst', '67914/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code10OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code10otherplain', Database::"MD RelFlow Source", 32);
        Observer.Expect('lengths_code10otherplain', '79962/0');
        Observer.Verify();
    end;

    // Code[10] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code10OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code10otherwhereconst', Database::"MD RelFlow Source", 33);
        Observer.Expect('lengths_code10otherwhereconst', '79962/0');
        Observer.Verify();
    end;

    // Code[2048] FlowField, TableRelation = "MD RelFlow Target Code20" (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code2048OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code2048ownplain', Database::"MD RelFlow Source", 34);
        Observer.Expect('lengths_code2048ownplain', '67914/0');
        Observer.Verify();
    end;

    // Code[2048] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = const('A')) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code2048OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code2048ownwhereconst', Database::"MD RelFlow Source", 35);
        Observer.Expect('lengths_code2048ownwhereconst', '67914/0');
        Observer.Verify();
    end;

    // Code[2048] FlowField, TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code2048OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code2048otherplain', Database::"MD RelFlow Source", 36);
        Observer.Expect('lengths_code2048otherplain', '79962/0');
        Observer.Verify();
    end;

    // Code[2048] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Code2048OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_code2048otherwhereconst', Database::"MD RelFlow Source", 37);
        Observer.Expect('lengths_code2048otherwhereconst', '79962/0');
        Observer.Verify();
    end;

    // Text[100] FlowField, TableRelation = "MD RelFlow Target Code20" (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Text100OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_text100ownplain', Database::"MD RelFlow Source", 38);
        Observer.Expect('lengths_text100ownplain', '67914/0');
        Observer.Verify();
    end;

    // Text[100] FlowField, TableRelation = "MD RelFlow Target Code20" where(Tag = const('A')) (this app, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Text100OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_text100ownwhereconst', Database::"MD RelFlow Source", 39);
        Observer.Expect('lengths_text100ownwhereconst', '67914/0');
        Observer.Verify();
    end;

    // Text[100] FlowField, TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Text100OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_text100otherplain', Database::"MD RelFlow Source", 40);
        Observer.Expect('lengths_text100otherplain', '79962/0');
        Observer.Verify();
    end;

    // Text[100] FlowField, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]).
    [Test]
    procedure FieldTable_Lengths_Text100OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lengths_text100otherwhereconst', Database::"MD RelFlow Source", 41);
        Observer.Expect('lengths_text100otherwhereconst', '79962/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "MD RelFlow Target Int" (this app, key Integer).
    [Test]
    procedure FieldTable_IntKey_OwnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_ownplain', Database::"MD RelFlow Source", 50);
        Observer.Expect('intkey_ownplain', '67915/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "MD RelFlow Target Int" where(Tag = const('A')) (this app, key Integer).
    [Test]
    procedure FieldTable_IntKey_OwnWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_ownwhereconst', Database::"MD RelFlow Source", 51);
        Observer.Expect('intkey_ownwhereconst', '67915/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "MD RelFlow Target Int" where(Tag = filter('A*')) (this app, key Integer).
    [Test]
    procedure FieldTable_IntKey_OwnWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_ownwherefilter', Database::"MD RelFlow Source", 52);
        Observer.Expect('intkey_ownwherefilter', '67915/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "MD RelFlow Target Int" where(Tag = field(FilterCode)) (this app, key Integer).
    [Test]
    procedure FieldTable_IntKey_OwnWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_ownwherefield', Database::"MD RelFlow Source", 53);
        Observer.Expect('intkey_ownwherefield', '67915/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "LOF XA Row" (XApp A, key Integer).
    [Test]
    procedure FieldTable_IntKey_OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_otherplain', Database::"MD RelFlow Source", 54);
        Observer.Expect('intkey_otherplain', '86534/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "LOF XA Row" where(Name = const('A')) (XApp A, key Integer).
    [Test]
    procedure FieldTable_IntKey_OtherWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_otherwhereconst', Database::"MD RelFlow Source", 55);
        Observer.Expect('intkey_otherwhereconst', '86534/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "LOF XA Row" where(Name = filter('A*')) (XApp A, key Integer).
    [Test]
    procedure FieldTable_IntKey_OtherWhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_otherwherefilter', Database::"MD RelFlow Source", 56);
        Observer.Expect('intkey_otherwherefilter', '86534/0');
        Observer.Verify();
    end;

    // Integer FlowField, TableRelation = "LOF XA Row" where(Name = field(FilterText)) (XApp A, key Integer).
    [Test]
    procedure FieldTable_IntKey_OtherWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'intkey_otherwherefield', Database::"MD RelFlow Source", 57);
        Observer.Expect('intkey_otherwherefield', '86534/0');
        Observer.Verify();
    end;
}
