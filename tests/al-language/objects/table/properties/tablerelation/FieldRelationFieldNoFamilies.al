// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "MD RelFam XA Target", "MD RelFam XA Temporary", "MD RelFam XA Pending",
//   "MD RelFam XA Two Keys", "MD RelFam XA Other" and "MD RelFam XA Host" (79962..79967, XApp A, RelationFamiliesXa.al); "MD RelFam XB Internal"
//   and the table extension "MD RelFam XB Host Ext" (79968 and 79969, XApp B, RelationFamiliesXb.al). Own objects 88340..88351: the related
//   table 88340, the source tables 88341..88349, the table extension 88350 and the test codeunit 88351.
// Object ids: XApp A tables 79962..79967; XApp B table 79968 and tableextension 79969 (its fields 79968 and 79969); this app tables
//   88340..88349, tableextension 88350, codeunit 88351.
// local object: the source fields, their TableRelation, the app of the source table, of the field and of the related table, and the type, key,
//   state and properties of both tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table and no field, in
//   combinations of facts that no cell has measured together: each fact alone is measured in FieldRelationFieldNo*.al of this folder (corpus
//   pull requests 2274, 2287, 2291 and 2324).
// Each test reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// PREDICTED, not measured yet; the expected values are the predictions: the related table and 0, and, where this app's modify() adds a relation
//   to a field that has one, the base relation's table and 0. No cell here is conditional (the siblings read 0/0 for those).
// Cells (81), by the name of the test FieldTable_<Group>_<Cell>:
//   OtherState    a related table of another app than the source that is temporary or ObsoleteState = Pending (XApp A), plain and with one
//                 const where(); an Internal one (XApp B) in the only cross-app shape that compiles: XApp B's table extension of XApp A's table
//                 relates to B's own Internal table. Ground: the same states within one app (2287).
//   FieldState    a field with Enabled = false or ObsoleteState = Pending with a const where(), onto this app and onto XApp A, and plain onto
//                 XApp A. Ground: the states without a where() within one app (2287).
//   Length        Code[10], Code[2048] and Text[100] onto XApp A's Code[20] key, plain and with a const where(). Ground: the lengths within one
//                 app and Code[10] and Text[50] onto Base Application (1750, 2274).
//   FlowFilter    a FlowFilter outside the key with a where() of each kind onto XApp A. Ground: a FlowFilter without a where() (2274).
//   UnreadWhere   where(Name = filter('<>''')), the form al-runner 10396 does not read, at Code[10] and Code[20], onto this app and XApp A.
//   WhereOwn, WhereOther  where() with one, two and four conditions of one kind (const, filter or field), Code[20] onto Code[20], onto this
//                 app and onto XApp A. Ground: one condition onto another app, two to six mixed within one app (2274, 2287, 2324).
//   KeyShape      source keys (Code[20], Integer) (CI) and (Integer, Code[20]) (IC); the Code field inside the key (InKey, its own table each)
//                 or outside it (OutOfKey), with and without NotBlank, onto XApp A's one-field key and its key (Code[20], Integer). Ground:
//                 these source keys onto tables of this app (1546, 1688, 1745).
//   ModifyABAB, ModifyAAAB  modify() across apps. The four letters are the apps of the source table, the related table, the field and the
//                 modify(), with a = XApp A and b = this app: abab relates XApp A's field to this app's table, aaab to XApp A's own
//                 "MD RelFam XA Other"; both modify() blocks are this app's. Gives: the field has no relation (Code[20], Code[10],
//                 Code[2048], Text[100], and Code[20] with a const and a field where()). Adds: the field relates to "MD RelFam XA Target"
//                 (the four lengths, and Code[20] with a modify() that has a const where()). Ground: modify() of a Base Application field
//                 by this app (2291) and with a where() within one app (2324).
// Nothing is written and no row is read but those of the Field table.
// Not measured:
//   - a TableRelation from this app onto an Internal table of XApp A or B: another app cannot name it (OwnersAndMoves, corpus pull request
//     2372, says the same; the compile in CI is to confirm it for this layout);
//   - conditional relations in these combinations; a relation that names a field; FlowFields;
//   - modify() of a field of another app by a third app (abcb, abcc), and modify() by XApp B; two modify() blocks of one field;
//   - where() with three or with five or more conditions of one kind; mixed kinds onto another app;
//   - source keys of other types than these two, and keys of three or more fields, onto another app.
// BC versions: 27, 28, 29 by CI

table 88340 "MD RelFam Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; F1; Code[20]) { }
        field(3; F2; Code[20]) { }
        field(4; F3; Code[20]) { }
        field(5; F4; Code[20]) { }
        field(6; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 88341 "MD RelFam Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; G1; Code[20]) { }
        field(3; G2; Code[20]) { }
        field(4; G3; Code[20]) { }
        field(5; G4; Code[20]) { }
        // A related table of XApp A that is temporary or obsolete.
        field(10; TemporaryPlain; Code[20])
        {
            TableRelation = "MD RelFam XA Temporary";
        }
        field(11; TemporaryWhere; Code[20])
        {
            TableRelation = "MD RelFam XA Temporary" where(F1 = const('A'));
        }
        field(12; PendingPlain; Code[20])
        {
            TableRelation = "MD RelFam XA Pending";
        }
        field(13; PendingWhere; Code[20])
        {
            TableRelation = "MD RelFam XA Pending" where(F1 = const('A'));
        }
        // A field that is not enabled or obsolete, with a where(), onto this app and onto XApp A.
        field(20; DisabledOwnWhere; Code[20])
        {
            Enabled = false;
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(21; DisabledOtherWhere; Code[20])
        {
            Enabled = false;
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(22; DisabledOther; Code[20])
        {
            Enabled = false;
            TableRelation = "MD RelFam XA Target";
        }
        field(23; PendingOwnWhere; Code[20])
        {
            ObsoleteState = Pending;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(24; PendingOtherWhere; Code[20])
        {
            ObsoleteState = Pending;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(25; PendingOther; Code[20])
        {
            ObsoleteState = Pending;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
            TableRelation = "MD RelFam XA Target";
        }
        // Source lengths onto the Code[20] key of XApp A.
        field(30; Code10; Code[10])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(31; Code2048; Code[2048])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(32; Text100; Text[100])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(33; Code10Where; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(34; Code2048Where; Code[2048])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(35; Text100Where; Text[100])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        // A FlowFilter outside the key, with a where(), onto XApp A.
        field(40; FlowFilterWhereConst; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(41; FlowFilterWhereFilter; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'));
        }
        field(42; FlowFilterWhereField; Code[20])
        {
            FieldClass = FlowFilter;
            TableRelation = "MD RelFam XA Target" where(F1 = field(G1));
        }
        // The unread where: filter('<>''').
        field(50; UnreadOwnCode10; Code[10])
        {
            TableRelation = "MD RelFam Target" where(Name = filter('<>'''));
        }
        field(51; UnreadOwnCode20; Code[20])
        {
            TableRelation = "MD RelFam Target" where(Name = filter('<>'''));
        }
        field(52; UnreadOtherCode10; Code[10])
        {
            TableRelation = "MD RelFam XA Target" where(Name = filter('<>'''));
        }
        field(53; UnreadOtherCode20; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(Name = filter('<>'''));
        }
        // where() with one, two and four conditions of each kind, onto this app.
        field(60; WhereOwnConst1; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        field(61; WhereOwnConst2; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'), F2 = const('A'));
        }
        field(62; WhereOwnConst4; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'), F2 = const('A'), F3 = const('A'), F4 = const('A'));
        }
        field(63; WhereOwnFilter1; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A*'));
        }
        field(64; WhereOwnFilter2; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A*'), F2 = filter('A*'));
        }
        field(65; WhereOwnFilter4; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = filter('A*'), F2 = filter('A*'), F3 = filter('A*'), F4 = filter('A*'));
        }
        field(66; WhereOwnField1; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = field(G1));
        }
        field(67; WhereOwnField2; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = field(G1), F2 = field(G2));
        }
        field(68; WhereOwnField4; Code[20])
        {
            TableRelation = "MD RelFam Target" where(F1 = field(G1), F2 = field(G2), F3 = field(G3), F4 = field(G4));
        }
        // where() with one, two and four conditions of each kind, onto XApp A.
        field(70; WhereOtherConst1; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'));
        }
        field(71; WhereOtherConst2; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'), F2 = const('A'));
        }
        field(72; WhereOtherConst4; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = const('A'), F2 = const('A'), F3 = const('A'), F4 = const('A'));
        }
        field(73; WhereOtherFilter1; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'));
        }
        field(74; WhereOtherFilter2; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'), F2 = filter('A*'));
        }
        field(75; WhereOtherFilter4; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'), F2 = filter('A*'), F3 = filter('A*'), F4 = filter('A*'));
        }
        field(76; WhereOtherField1; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = field(G1));
        }
        field(77; WhereOtherField2; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = field(G1), F2 = field(G2));
        }
        field(78; WhereOtherField4; Code[20])
        {
            TableRelation = "MD RelFam XA Target" where(F1 = field(G1), F2 = field(G2), F3 = field(G3), F4 = field(G4));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 88342 "MD RelFam CI One"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(2; "Line No."; Integer) { }
        // Outside the key.
        field(10; OutOne; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(11; OutTwo; Code[20])
        {
            TableRelation = "MD RelFam XA Two Keys";
        }
        field(12; OutOneNB; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(13; OutTwoNB; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Two Keys";
        }
    }

    keys
    {
        key(PK; "Code", "Line No.") { Clustered = true; }
    }
}

table 88343 "MD RelFam CI Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20])
        {
            TableRelation = "MD RelFam XA Two Keys";
        }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Code", "Line No.") { Clustered = true; }
    }
}

table 88344 "MD RelFam CI OneNB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Code", "Line No.") { Clustered = true; }
    }
}

table 88345 "MD RelFam CI TwoNB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Two Keys";
        }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Code", "Line No.") { Clustered = true; }
    }
}

table 88346 "MD RelFam IC One"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Code"; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        // Outside the key.
        field(10; OutOne; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(11; OutTwo; Code[20])
        {
            TableRelation = "MD RelFam XA Two Keys";
        }
        field(12; OutOneNB; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
        field(13; OutTwoNB; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Two Keys";
        }
    }

    keys
    {
        key(PK; "Line No.", "Code") { Clustered = true; }
    }
}

table 88347 "MD RelFam IC Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Code"; Code[20])
        {
            TableRelation = "MD RelFam XA Two Keys";
        }
    }

    keys
    {
        key(PK; "Line No.", "Code") { Clustered = true; }
    }
}

table 88348 "MD RelFam IC OneNB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Code"; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; "Line No.", "Code") { Clustered = true; }
    }
}

table 88349 "MD RelFam IC TwoNB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Code"; Code[20])
        {
            NotBlank = true;
            TableRelation = "MD RelFam XA Two Keys";
        }
    }

    keys
    {
        key(PK; "Line No.", "Code") { Clustered = true; }
    }
}

tableextension 88350 "MD RelFam XA Host Ext" extends "MD RelFam XA Host"
{
    fields
    {
        modify(ABAB_GivesCode20)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_GivesCode10)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_GivesCode2048)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_GivesText100)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_GivesWhereConst)
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        modify(ABAB_GivesWhereField)
        {
            TableRelation = "MD RelFam Target" where(F1 = field(Grp));
        }
        modify(ABAB_AddsCode20)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_AddsCode10)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_AddsCode2048)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_AddsText100)
        {
            TableRelation = "MD RelFam Target";
        }
        modify(ABAB_AddsWhereConst)
        {
            TableRelation = "MD RelFam Target" where(F1 = const('A'));
        }
        modify(AAAB_GivesCode20)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_GivesCode10)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_GivesCode2048)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_GivesText100)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_GivesWhereConst)
        {
            TableRelation = "MD RelFam XA Other" where(F1 = const('A'));
        }
        modify(AAAB_GivesWhereField)
        {
            TableRelation = "MD RelFam XA Other" where(F1 = field(Grp));
        }
        modify(AAAB_AddsCode20)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_AddsCode10)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_AddsCode2048)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_AddsText100)
        {
            TableRelation = "MD RelFam XA Other";
        }
        modify(AAAB_AddsWhereConst)
        {
            TableRelation = "MD RelFam XA Other" where(F1 = const('A'));
        }
    }
}

codeunit 88351 "MD RelFam Tests"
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

    // Code[20], TableRelation = "MD RelFam XA Temporary" (XApp A, TableType = Temporary). Predicted: 79963/0.
    [Test]
    procedure FieldTable_OtherState_TemporaryPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_temporaryplain', Database::"MD RelFam Source", 10);
        Observer.Expect('otherstate_temporaryplain', '79963/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Temporary" where(F1 = const('A')) (XApp A, TableType = Temporary). Predicted: 79963/0.
    [Test]
    procedure FieldTable_OtherState_TemporaryWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_temporarywhere', Database::"MD RelFam Source", 11);
        Observer.Expect('otherstate_temporarywhere', '79963/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Pending" (XApp A, ObsoleteState = Pending). Predicted: 79964/0.
    [Test]
    procedure FieldTable_OtherState_PendingPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_pendingplain', Database::"MD RelFam Source", 12);
        Observer.Expect('otherstate_pendingplain', '79964/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Pending" where(F1 = const('A')) (XApp A, ObsoleteState = Pending). Predicted: 79964/0.
    [Test]
    procedure FieldTable_OtherState_PendingWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_pendingwhere', Database::"MD RelFam Source", 13);
        Observer.Expect('otherstate_pendingwhere', '79964/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XB Internal" (XApp B, Access = Internal); a field of XApp B's table extension of "MD RelFam XA Host" (XApp A). Predicted: 79968/0.
    [Test]
    procedure FieldTable_OtherState_InternalPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_internalplain', Database::"MD RelFam XA Host", 79968);
        Observer.Expect('otherstate_internalplain', '79968/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XB Internal" where(F1 = const('A')) (XApp B, Access = Internal); a field of XApp B's table extension of "MD RelFam XA Host" (XApp A). Predicted: 79968/0.
    [Test]
    procedure FieldTable_OtherState_InternalWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'otherstate_internalwhere', Database::"MD RelFam XA Host", 79969);
        Observer.Expect('otherstate_internalwhere', '79968/0');
        Observer.Verify();
    end;

    // Code[20], Enabled = false, TableRelation = "MD RelFam Target" where(F1 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_FieldState_DisabledOwnWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_disabledownwhere', Database::"MD RelFam Source", 20);
        Observer.Expect('fieldstate_disabledownwhere', '88340/0');
        Observer.Verify();
    end;

    // Code[20], Enabled = false, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FieldState_DisabledOtherWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_disabledotherwhere', Database::"MD RelFam Source", 21);
        Observer.Expect('fieldstate_disabledotherwhere', '79962/0');
        Observer.Verify();
    end;

    // Code[20], Enabled = false, TableRelation = "MD RelFam XA Target" (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FieldState_DisabledOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_disabledother', Database::"MD RelFam Source", 22);
        Observer.Expect('fieldstate_disabledother', '79962/0');
        Observer.Verify();
    end;

    // Code[20], ObsoleteState = Pending, TableRelation = "MD RelFam Target" where(F1 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_FieldState_PendingOwnWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_pendingownwhere', Database::"MD RelFam Source", 23);
        Observer.Expect('fieldstate_pendingownwhere', '88340/0');
        Observer.Verify();
    end;

    // Code[20], ObsoleteState = Pending, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FieldState_PendingOtherWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_pendingotherwhere', Database::"MD RelFam Source", 24);
        Observer.Expect('fieldstate_pendingotherwhere', '79962/0');
        Observer.Verify();
    end;

    // Code[20], ObsoleteState = Pending, TableRelation = "MD RelFam XA Target" (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FieldState_PendingOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'fieldstate_pendingother', Database::"MD RelFam Source", 25);
        Observer.Expect('fieldstate_pendingother', '79962/0');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Code10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_code10', Database::"MD RelFam Source", 30);
        Observer.Expect('length_code10', '79962/0');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Code10Where()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_code10where', Database::"MD RelFam Source", 33);
        Observer.Expect('length_code10where', '79962/0');
        Observer.Verify();
    end;

    // Code[2048], TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Code2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_code2048', Database::"MD RelFam Source", 31);
        Observer.Expect('length_code2048', '79962/0');
        Observer.Verify();
    end;

    // Code[2048], TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Code2048Where()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_code2048where', Database::"MD RelFam Source", 34);
        Observer.Expect('length_code2048where', '79962/0');
        Observer.Verify();
    end;

    // Text[100], TableRelation = "MD RelFam XA Target" (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Text100()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_text100', Database::"MD RelFam Source", 32);
        Observer.Expect('length_text100', '79962/0');
        Observer.Verify();
    end;

    // Text[100], TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A, key Code[20]). Predicted: 79962/0.
    [Test]
    procedure FieldTable_Length_Text100Where()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'length_text100where', Database::"MD RelFam Source", 35);
        Observer.Expect('length_text100where', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowFilter, TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FlowFilter_WhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'flowfilter_whereconst', Database::"MD RelFam Source", 40);
        Observer.Expect('flowfilter_whereconst', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowFilter, TableRelation = "MD RelFam XA Target" where(F1 = filter('A*')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FlowFilter_WhereFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'flowfilter_wherefilter', Database::"MD RelFam Source", 41);
        Observer.Expect('flowfilter_wherefilter', '79962/0');
        Observer.Verify();
    end;

    // Code[20] FlowFilter, TableRelation = "MD RelFam XA Target" where(F1 = field(G1)) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_FlowFilter_WhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'flowfilter_wherefield', Database::"MD RelFam Source", 42);
        Observer.Expect('flowfilter_wherefield', '79962/0');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "MD RelFam Target" where(Name = filter('<>''')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_UnreadWhere_OwnCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'unreadwhere_owncode10', Database::"MD RelFam Source", 50);
        Observer.Expect('unreadwhere_owncode10', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(Name = filter('<>''')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_UnreadWhere_OwnCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'unreadwhere_owncode20', Database::"MD RelFam Source", 51);
        Observer.Expect('unreadwhere_owncode20', '88340/0');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "MD RelFam XA Target" where(Name = filter('<>''')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_UnreadWhere_OtherCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'unreadwhere_othercode10', Database::"MD RelFam Source", 52);
        Observer.Expect('unreadwhere_othercode10', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(Name = filter('<>''')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_UnreadWhere_OtherCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'unreadwhere_othercode20', Database::"MD RelFam Source", 53);
        Observer.Expect('unreadwhere_othercode20', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Const1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_const1', Database::"MD RelFam Source", 60);
        Observer.Expect('whereown_const1', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = const('A'), F2 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Const2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_const2', Database::"MD RelFam Source", 61);
        Observer.Expect('whereown_const2', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = const('A'), F2 = const('A'), F3 = const('A'), F4 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Const4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_const4', Database::"MD RelFam Source", 62);
        Observer.Expect('whereown_const4', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = filter('A*')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Filter1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_filter1', Database::"MD RelFam Source", 63);
        Observer.Expect('whereown_filter1', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = filter('A*'), F2 = filter('A*')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Filter2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_filter2', Database::"MD RelFam Source", 64);
        Observer.Expect('whereown_filter2', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = filter('A*'), F2 = filter('A*'), F3 = filter('A*'), F4 = filter('A*')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Filter4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_filter4', Database::"MD RelFam Source", 65);
        Observer.Expect('whereown_filter4', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = field(G1)) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Field1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_field1', Database::"MD RelFam Source", 66);
        Observer.Expect('whereown_field1', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = field(G1), F2 = field(G2)) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Field2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_field2', Database::"MD RelFam Source", 67);
        Observer.Expect('whereown_field2', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam Target" where(F1 = field(G1), F2 = field(G2), F3 = field(G3), F4 = field(G4)) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_WhereOwn_Field4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereown_field4', Database::"MD RelFam Source", 68);
        Observer.Expect('whereown_field4', '88340/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Const1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_const1', Database::"MD RelFam Source", 70);
        Observer.Expect('whereother_const1', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = const('A'), F2 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Const2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_const2', Database::"MD RelFam Source", 71);
        Observer.Expect('whereother_const2', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = const('A'), F2 = const('A'), F3 = const('A'), F4 = const('A')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Const4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_const4', Database::"MD RelFam Source", 72);
        Observer.Expect('whereother_const4', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = filter('A*')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Filter1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_filter1', Database::"MD RelFam Source", 73);
        Observer.Expect('whereother_filter1', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'), F2 = filter('A*')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Filter2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_filter2', Database::"MD RelFam Source", 74);
        Observer.Expect('whereother_filter2', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = filter('A*'), F2 = filter('A*'), F3 = filter('A*'), F4 = filter('A*')) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Filter4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_filter4', Database::"MD RelFam Source", 75);
        Observer.Expect('whereother_filter4', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = field(G1)) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Field1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_field1', Database::"MD RelFam Source", 76);
        Observer.Expect('whereother_field1', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = field(G1), F2 = field(G2)) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Field2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_field2', Database::"MD RelFam Source", 77);
        Observer.Expect('whereother_field2', '79962/0');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelFam XA Target" where(F1 = field(G1), F2 = field(G2), F3 = field(G3), F4 = field(G4)) (XApp A). Predicted: 79962/0.
    [Test]
    procedure FieldTable_WhereOther_Field4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'whereother_field4', Database::"MD RelFam Source", 78);
        Observer.Expect('whereother_field4', '79962/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Code[20], Integer), TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_CI_InKeyOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_inkeyone', Database::"MD RelFam CI One", 1);
        Observer.Expect('keyshape_ci_inkeyone', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Code[20], Integer), TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_CI_OutOfKeyOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_outofkeyone', Database::"MD RelFam CI One", 10);
        Observer.Expect('keyshape_ci_outofkeyone', '79962/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Code[20], Integer), TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_CI_InKeyTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_inkeytwo', Database::"MD RelFam CI Two", 1);
        Observer.Expect('keyshape_ci_inkeytwo', '79965/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Code[20], Integer), TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_CI_OutOfKeyTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_outofkeytwo', Database::"MD RelFam CI One", 11);
        Observer.Expect('keyshape_ci_outofkeytwo', '79965/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Code[20], Integer), NotBlank = true, TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_CI_InKeyOneNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_inkeyonenb', Database::"MD RelFam CI OneNB", 1);
        Observer.Expect('keyshape_ci_inkeyonenb', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Code[20], Integer), NotBlank = true, TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_CI_OutOfKeyOneNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_outofkeyonenb', Database::"MD RelFam CI One", 12);
        Observer.Expect('keyshape_ci_outofkeyonenb', '79962/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Code[20], Integer), NotBlank = true, TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_CI_InKeyTwoNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_inkeytwonb', Database::"MD RelFam CI TwoNB", 1);
        Observer.Expect('keyshape_ci_inkeytwonb', '79965/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Code[20], Integer), NotBlank = true, TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_CI_OutOfKeyTwoNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ci_outofkeytwonb', Database::"MD RelFam CI One", 13);
        Observer.Expect('keyshape_ci_outofkeytwonb', '79965/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Integer, Code[20]), TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_IC_InKeyOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_inkeyone', Database::"MD RelFam IC One", 2);
        Observer.Expect('keyshape_ic_inkeyone', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Integer, Code[20]), TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_IC_OutOfKeyOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_outofkeyone', Database::"MD RelFam IC One", 10);
        Observer.Expect('keyshape_ic_outofkeyone', '79962/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Integer, Code[20]), TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_IC_InKeyTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_inkeytwo', Database::"MD RelFam IC Two", 2);
        Observer.Expect('keyshape_ic_inkeytwo', '79965/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Integer, Code[20]), TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_IC_OutOfKeyTwo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_outofkeytwo', Database::"MD RelFam IC One", 11);
        Observer.Expect('keyshape_ic_outofkeytwo', '79965/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Integer, Code[20]), NotBlank = true, TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_IC_InKeyOneNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_inkeyonenb', Database::"MD RelFam IC OneNB", 2);
        Observer.Expect('keyshape_ic_inkeyonenb', '79962/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Integer, Code[20]), NotBlank = true, TableRelation = "MD RelFam XA Target" (XApp A, one key field). Predicted: 79962/0.
    [Test]
    procedure FieldTable_KeyShape_IC_OutOfKeyOneNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_outofkeyonenb', Database::"MD RelFam IC One", 12);
        Observer.Expect('keyshape_ic_outofkeyonenb', '79962/0');
        Observer.Verify();
    end;

    // Code[20] key field of source key (Integer, Code[20]), NotBlank = true, TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_IC_InKeyTwoNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_inkeytwonb', Database::"MD RelFam IC TwoNB", 2);
        Observer.Expect('keyshape_ic_inkeytwonb', '79965/0');
        Observer.Verify();
    end;

    // Code[20] outside source key (Integer, Code[20]), NotBlank = true, TableRelation = "MD RelFam XA Two Keys" (XApp A, key (Code[20], Integer)). Predicted: 79965/0.
    [Test]
    procedure FieldTable_KeyShape_IC_OutOfKeyTwoNB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'keyshape_ic_outofkeytwonb', Database::"MD RelFam IC One", 13);
        Observer.Expect('keyshape_ic_outofkeytwonb', '79965/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam Target" (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_givescode20', Database::"MD RelFam XA Host", 10);
        Observer.Expect('modifyabab_givescode20', '88340/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam Target" (this app). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyABAB_AddsCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_addscode20', Database::"MD RelFam XA Host", 50);
        Observer.Expect('modifyabab_addscode20', '79962/0');
        Observer.Verify();
    end;

    // Code[10] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam Target" (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_givescode10', Database::"MD RelFam XA Host", 11);
        Observer.Expect('modifyabab_givescode10', '88340/0');
        Observer.Verify();
    end;

    // Code[10] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam Target" (this app). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyABAB_AddsCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_addscode10', Database::"MD RelFam XA Host", 51);
        Observer.Expect('modifyabab_addscode10', '79962/0');
        Observer.Verify();
    end;

    // Code[2048] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam Target" (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesCode2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_givescode2048', Database::"MD RelFam XA Host", 12);
        Observer.Expect('modifyabab_givescode2048', '88340/0');
        Observer.Verify();
    end;

    // Code[2048] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam Target" (this app). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyABAB_AddsCode2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_addscode2048', Database::"MD RelFam XA Host", 52);
        Observer.Expect('modifyabab_addscode2048', '79962/0');
        Observer.Verify();
    end;

    // Text[100] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam Target" (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesText100()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_givestext100', Database::"MD RelFam XA Host", 13);
        Observer.Expect('modifyabab_givestext100', '88340/0');
        Observer.Verify();
    end;

    // Text[100] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam Target" (this app). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyABAB_AddsText100()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_addstext100', Database::"MD RelFam XA Host", 53);
        Observer.Expect('modifyabab_addstext100', '79962/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; modify() gives TableRelation = "MD RelFam Target" where(F1 = const('A')) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_giveswhereconst', Database::"MD RelFam XA Host", 14);
        Observer.Expect('modifyabab_giveswhereconst', '88340/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; modify() gives TableRelation = "MD RelFam Target" where(F1 = field(Grp)) (this app). Predicted: 88340/0.
    [Test]
    procedure FieldTable_ModifyABAB_GivesWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_giveswherefield', Database::"MD RelFam XA Host", 15);
        Observer.Expect('modifyabab_giveswherefield', '88340/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A with TableRelation = "MD RelFam XA Target"; modify() adds "MD RelFam Target" where(F1 = const('A')) (this app). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyABAB_AddsWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyabab_addswhereconst', Database::"MD RelFam XA Host", 54);
        Observer.Expect('modifyabab_addswhereconst', '79962/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam XA Other" (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_givescode20', Database::"MD RelFam XA Host", 20);
        Observer.Expect('modifyaaab_givescode20', '79966/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam XA Other" (XApp A). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyAAAB_AddsCode20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_addscode20', Database::"MD RelFam XA Host", 60);
        Observer.Expect('modifyaaab_addscode20', '79962/0');
        Observer.Verify();
    end;

    // Code[10] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam XA Other" (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_givescode10', Database::"MD RelFam XA Host", 21);
        Observer.Expect('modifyaaab_givescode10', '79966/0');
        Observer.Verify();
    end;

    // Code[10] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam XA Other" (XApp A). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyAAAB_AddsCode10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_addscode10', Database::"MD RelFam XA Host", 61);
        Observer.Expect('modifyaaab_addscode10', '79962/0');
        Observer.Verify();
    end;

    // Code[2048] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam XA Other" (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesCode2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_givescode2048', Database::"MD RelFam XA Host", 22);
        Observer.Expect('modifyaaab_givescode2048', '79966/0');
        Observer.Verify();
    end;

    // Code[2048] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam XA Other" (XApp A). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyAAAB_AddsCode2048()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_addscode2048', Database::"MD RelFam XA Host", 62);
        Observer.Expect('modifyaaab_addscode2048', '79962/0');
        Observer.Verify();
    end;

    // Text[100] of XApp A without a relation; this app's modify() gives TableRelation = "MD RelFam XA Other" (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesText100()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_givestext100', Database::"MD RelFam XA Host", 23);
        Observer.Expect('modifyaaab_givestext100', '79966/0');
        Observer.Verify();
    end;

    // Text[100] of XApp A with TableRelation = "MD RelFam XA Target"; this app's modify() adds "MD RelFam XA Other" (XApp A). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyAAAB_AddsText100()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_addstext100', Database::"MD RelFam XA Host", 63);
        Observer.Expect('modifyaaab_addstext100', '79962/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; modify() gives TableRelation = "MD RelFam XA Other" where(F1 = const('A')) (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_giveswhereconst', Database::"MD RelFam XA Host", 24);
        Observer.Expect('modifyaaab_giveswhereconst', '79966/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A without a relation; modify() gives TableRelation = "MD RelFam XA Other" where(F1 = field(Grp)) (XApp A). Predicted: 79966/0.
    [Test]
    procedure FieldTable_ModifyAAAB_GivesWhereField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_giveswherefield', Database::"MD RelFam XA Host", 25);
        Observer.Expect('modifyaaab_giveswherefield', '79966/0');
        Observer.Verify();
    end;

    // Code[20] of XApp A with TableRelation = "MD RelFam XA Target"; modify() adds "MD RelFam XA Other" where(F1 = const('A')) (XApp A). Predicted: the base relation. Predicted: 79962/0.
    [Test]
    procedure FieldTable_ModifyAAAB_AddsWhereConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyaaab_addswhereconst', Database::"MD RelFam XA Host", 64);
        Observer.Expect('modifyaaab_addswhereconst', '79962/0');
        Observer.Verify();
    end;
}
