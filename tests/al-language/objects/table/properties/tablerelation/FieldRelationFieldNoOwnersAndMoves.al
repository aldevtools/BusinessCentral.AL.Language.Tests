// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "LT LM XA Setup" and "LT BW XA Base" (XApp A).
//   Own objects 57150..57154, 57156..57159 and 57211.
// local object: the source fields, their TableRelation, the app that declares them, and the Access and ObsoleteState of the tables are what the
//   tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of TableRelation shapes that corpus pull requests 2274, 2287,
//   2291 and 2324 do not have. A companion of the FieldRelationFieldNo*.al files in this folder.
// Each test reads one field with Record.Get on the Field table and asserts three readings (the two Moved-source tests at the end read
//   otherwise, as their comments say):
//     <cell>_reltable    Field.RelationTableNo
//     <cell>_relfield    Field.RelationFieldNo
//     <cell>_database    Database::<related table>: the number the test passes in, logged for the reader beside _reltable; it reads nothing from BC
// MEASURED by this pull request's CI run 50939259715 on BC 27.5, 28.5 and 29.0, the same on all three: the nine cells that read a
//   Field row pass as predicted; a table with ObsoleteState = Moved has no Field row (FieldTable_Move_MovedSource_HasNoFieldRow): the
//   Field table filtered on it counts 0 rows and the Get raises the error code DB:RecordNotFound
//   (FieldTable_Move_MovedSource_FieldRows).
// Cells, by the name of the test FieldTable_<Group>_<Cell>:
//   Owner     a table extension of this app adds the field to a table of XApp A, onto an Internal table of this app; the controls are onto a
//             Public table of this app and onto a table of XApp A. Predicted: the related table and 0. Ground: FieldRelationFieldNoAppCombinations.al
//             (corpus pull request 2291) for the Public target. FieldTable_Owner_Internal is the step of the OtherState Internal cells in
//             FieldRelationFieldNoFamilies.al (corpus pull request 2396), where XApp B is the extending app; the extending app decides the
//             step's result, so both are kept.
//   Conditional  the base relation names a field, the primary-key field or another one, and a table extension of this app gives the field an
//             if branch without an else with modify(); the control names no field. Predicted: the base relation's table and the field it names.
//             Ground: FieldTable_Modify_VendorThenConditional (FieldRelationFieldNoMoreShapes.al), no field named: the base table and 0.
//   Move      the related table or the source table has ObsoleteState PendingMove or Moved, with a Code[20] and a MediaSet source field.
//             The related table and 0, for the PendingMove cells. A Moved source table has no Field row. Ground: Pending and Removed tables
//             (FieldRelationFieldNoMoreShapes.al).
// The obsolete tables are named by number in the code, so that only their declarations meet the obsolete checks.
// A cell whose objects do not compile is named here after the compile, with its diagnostic, and taken out: a TableRelation onto a table
//   with ObsoleteState = Moved does not compile (AL0797 "Table '...' is moved", AL 18 on BC 27, 28 and 29), so the Code[20] and MediaSet
//   source fields onto a Moved table are not here. Onto a PendingMove table the compiler warns (AL0801) and the cells stay.
// Nothing is written and no row is read but those of the Field table.
// Not measured: an Internal table of another app (it cannot be named); a modify() by another app; a where() in these shapes.
// BC versions: 27, 28, 29 by CI

table 57150 "MD RelOwn Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57151 "MD RelOwn Internal"
{
    DataClassification = SystemMetadata;
    Access = Internal;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57152 "MD RelOwn Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57153 "MD RelOwn Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(10; KeyThenConditional; Code[20]) { TableRelation = "MD RelOwn Target"."Code"; }
        field(11; OtherThenConditional; Code[20]) { TableRelation = "MD RelOwn Target".Aisle; }
        field(12; TableThenConditional; Code[20]) { TableRelation = "MD RelOwn Target"; }
        field(20; ToPendingMove; Code[20]) { TableRelation = "MD RelOwn Pending Move"; }
        field(22; MediaToPendingMove; MediaSet) { TableRelation = "MD RelOwn Pending Move"; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 57154 "MD RelOwn Pending Move"
{
    DataClassification = SystemMetadata;
    ObsoleteState = PendingMove;
    ObsoleteReason = 'Moves to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}


table 57156 "MD RelOwn Pending Move Source"
{
    DataClassification = SystemMetadata;
    ObsoleteState = PendingMove;
    ObsoleteReason = 'Moves to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
        field(10; ToTarget; Code[20]) { TableRelation = "MD RelOwn Target"; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57157 "MD RelOwn Moved Source"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Aisle; Code[20]) { }
        field(10; ToTarget; Code[20]) { TableRelation = "MD RelOwn Target"; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 57158 "MD RelOwn Base Ext" extends "MD RelOwn Base"
{
    fields
    {
        modify(KeyThenConditional) { TableRelation = if (Kind = const(A)) "MD RelOwn Other"; }
        modify(OtherThenConditional) { TableRelation = if (Kind = const(A)) "MD RelOwn Other"; }
        modify(TableThenConditional) { TableRelation = if (Kind = const(A)) "MD RelOwn Other"; }
    }
}

tableextension 57159 "MD RelOwn XApp A Ext" extends "LT LM XA Setup"
{
    fields
    {
        field(57150; "MD RelOwn Internal"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelOwn Internal";
        }
        field(57151; "MD RelOwn Public"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelOwn Target";
        }
        field(57152; "MD RelOwn Host"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LT BW XA Base";
        }
    }
}

codeunit 57211 "MD RelOwn Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer; RelatedTableNo: Integer)
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, FieldNo);
        Observer.Observe(Cell + '_reltable', Format(FieldRec.RelationTableNo));
        Observer.Observe(Cell + '_relfield', Format(FieldRec.RelationFieldNo));
        Observer.Observe(Cell + '_database', Format(RelatedTableNo));
    end;

    // Code[20], TableRelation = "MD RelOwn Internal" (Access = Internal, this app); a field of table extension 57159 of XApp A's table.
    [Test]
    procedure FieldTable_Owner_Internal()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Internal", RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'owner_internal', Database::"LT LM XA Setup", Row.FieldNo("MD RelOwn Internal"), Database::"MD RelOwn Internal");
        Observer.Expect('owner_internal_reltable', Format(Database::"MD RelOwn Internal"));
        Observer.Expect('owner_internal_relfield', '0');
        Observer.Expect('owner_internal_database', Format(Database::"MD RelOwn Internal"));
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelOwn Target" (Public, this app); the control.
    [Test]
    procedure FieldTable_Owner_Public()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Target", RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'owner_public', Database::"LT LM XA Setup", Row.FieldNo("MD RelOwn Public"), Database::"MD RelOwn Target");
        Observer.Expect('owner_public_reltable', Format(Database::"MD RelOwn Target"));
        Observer.Expect('owner_public_relfield', '0');
        Observer.Expect('owner_public_database', Format(Database::"MD RelOwn Target"));
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT BW XA Base" (XApp A, as the source table); the control.
    [Test]
    procedure FieldTable_Owner_Host()
    // CLAIM: RelationTableNo is Database::"LT BW XA Base", RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'owner_host', Database::"LT LM XA Setup", Row.FieldNo("MD RelOwn Host"), Database::"LT BW XA Base");
        Observer.Expect('owner_host_reltable', Format(Database::"LT BW XA Base"));
        Observer.Expect('owner_host_relfield', '0');
        Observer.Expect('owner_host_database', Format(Database::"LT BW XA Base"));
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelOwn Target"."Code" (its primary-key field), then modify(): if (Kind = const(A)) "MD RelOwn Other".
    [Test]
    procedure FieldTable_Conditional_KeyField()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Target", RelationFieldNo is 1 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelOwn Base";
    begin
        ObserveRelation(Observer, 'conditional_keyfield', Database::"MD RelOwn Base", Row.FieldNo(KeyThenConditional), Database::"MD RelOwn Target");
        Observer.Expect('conditional_keyfield_reltable', Format(Database::"MD RelOwn Target"));
        Observer.Expect('conditional_keyfield_relfield', '1');
        Observer.Expect('conditional_keyfield_database', Format(Database::"MD RelOwn Target"));
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelOwn Target".Aisle (not in its key), then modify(): if (Kind = const(A)) "MD RelOwn Other".
    [Test]
    procedure FieldTable_Conditional_OtherField()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Target", RelationFieldNo is 2 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelOwn Base";
    begin
        ObserveRelation(Observer, 'conditional_otherfield', Database::"MD RelOwn Base", Row.FieldNo(OtherThenConditional), Database::"MD RelOwn Target");
        Observer.Expect('conditional_otherfield_reltable', Format(Database::"MD RelOwn Target"));
        Observer.Expect('conditional_otherfield_relfield', '2');
        Observer.Expect('conditional_otherfield_database', Format(Database::"MD RelOwn Target"));
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelOwn Target", then modify(): if (Kind = const(A)) "MD RelOwn Other"; the control.
    [Test]
    procedure FieldTable_Conditional_NoField()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Target", RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelOwn Base";
    begin
        ObserveRelation(Observer, 'conditional_nofield', Database::"MD RelOwn Base", Row.FieldNo(TableThenConditional), Database::"MD RelOwn Target");
        Observer.Expect('conditional_nofield_reltable', Format(Database::"MD RelOwn Target"));
        Observer.Expect('conditional_nofield_relfield', '0');
        Observer.Expect('conditional_nofield_database', Format(Database::"MD RelOwn Target"));
        Observer.Verify();
    end;

    // Code[20] onto a PendingMove table of this app.
    [Test]
    procedure FieldTable_Move_CodeToPendingMove()
    // CLAIM: RelationTableNo is 57154, RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelOwn Base";
    begin
        ObserveRelation(Observer, 'move_codetopendingmove', Database::"MD RelOwn Base", Row.FieldNo(ToPendingMove), 57154);
        Observer.Expect('move_codetopendingmove_reltable', Format(57154));
        Observer.Expect('move_codetopendingmove_relfield', '0');
        Observer.Expect('move_codetopendingmove_database', Format(57154));
        Observer.Verify();
    end;


    // MediaSet onto a PendingMove table of this app.
    [Test]
    procedure FieldTable_Move_MediaSetToPendingMove()
    // CLAIM: RelationTableNo is 57154, RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelOwn Base";
    begin
        ObserveRelation(Observer, 'move_mediasettopendingmove', Database::"MD RelOwn Base", Row.FieldNo(MediaToPendingMove), 57154);
        Observer.Expect('move_mediasettopendingmove_reltable', Format(57154));
        Observer.Expect('move_mediasettopendingmove_relfield', '0');
        Observer.Expect('move_mediasettopendingmove_database', Format(57154));
        Observer.Verify();
    end;


    // Code[20] of a PendingMove source table onto a live table.
    [Test]
    procedure FieldTable_Move_PendingMoveSource()
    // CLAIM: RelationTableNo is Database::"MD RelOwn Target", RelationFieldNo is 0 (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'move_pendingmovesource', 57156, 10, Database::"MD RelOwn Target");
        Observer.Expect('move_pendingmovesource_reltable', Format(Database::"MD RelOwn Target"));
        Observer.Expect('move_pendingmovesource_relfield', '0');
        Observer.Expect('move_pendingmovesource_database', Format(Database::"MD RelOwn Target"));
        Observer.Verify();
    end;

    // Code[20] of a Moved source table onto a live table. BC has no Field row for it: Record.Get on the Field table raises (this pull request's CI
    //   run 50939259715, BC 27.5, 28.5 and 29.0).
    [Test]
    procedure FieldTable_Move_MovedSource_HasNoFieldRow()
    // CLAIM: Get of the Field row of table 57157, field 10 raises
    //   "The Field does not exist. Identification fields and values: TableNo='57157',No.='10'"
    //   (measured on BC 27.5, 28.5 and 29.0).
    var
        Observer: Codeunit "Probe Observer";
        FieldRec: Record Field;
    begin
        asserterror FieldRec.Get(57157, 10);
        Observer.Observe('move_movedsource_get_text', GetLastErrorText());
        Observer.Expect('move_movedsource_get_text', 'The Field does not exist. Identification fields and values: TableNo=''57157'',No.=''10''');
        Observer.Verify();
    end;

    // The Field rows of the Moved table 57157, and the code of the error of the Get above.
    // CLAIM: the Moved table has no Field row: the filtered count is 0, and the Get raises DB:RecordNotFound.
    [Test]
    procedure FieldTable_Move_MovedSource_FieldRows()
    var
        Observer: Codeunit "Probe Observer";
        FieldRec: Record Field;
    begin
        FieldRec.SetRange(TableNo, 57157);
        Observer.Observe('move_movedsource_rows', Format(FieldRec.Count()));
        asserterror FieldRec.Get(57157, 10);
        Observer.Observe('move_movedsource_get_code', GetLastErrorCode());
        Observer.Expect('move_movedsource_rows', '0');
        Observer.Expect('move_movedsource_get_code', 'DB:RecordNotFound');
        Observer.Verify();
    end;
}
