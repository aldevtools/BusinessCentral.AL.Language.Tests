// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecVarTransferObjects.al (86470-86476)
// Probe (al-runner issue 6924, pull request 10933): the xRec and Rec of a nested Insert, Modify, Delete and Rename on a record that
//   reaches the codeunit procedure by var: a local record of the calling procedure (L), the trigger's own Rec (R), each handed on through
//   one procedure (1) or two (2). The by-value neighbor of each (B) hands the same record by value. The host of the act is the table's own
//   trigger (T) or the extension's before (EB), on (E) or after (EA) trigger of the outer statement. The outer statement is Insert(true) of
//   NEW, Modify(true), Delete(true) or Rename of OLD (rows OLD/stored and OLD2/stored2 exist before every test). The nested statement is
//   Insert, Modify, Delete or Rename (RunTrigger true; false as a neighbor for Insert, Modify and Delete) on the same row as the outer
//   statement or on another row, run once in the second or third procedure. The procedure sets the value of the record to 'put' first.
//   Every trigger logs Rec and xRec before and after the nested act; d0 lines are the outer statement, d1 lines the nested one.
//   Cells: the extension's on trigger (E, 44 cells per outer statement, 40 for Rename) has the whole grid: the four nested statements on the same
//   and on another row, L and R, V and B, one and two procedures, RunTrigger false for Insert, Modify and Delete. The table's own
//   trigger (T) and the extension's before (EB) and after (EA) triggers have, per outer statement, 8 cells of the nested statement of
//   the outer's own kind (same and another row, L and R, V and B, one procedure) and 6 cells of the three other nested
//   statements, 2 per statement (another row, L and R, by var, one procedure, RunTrigger true): 72 of them in all. Hops 2 and RunTrigger false are
//   measured on E only.
// Facts (340 cells, measured in a standalone app, the same on BC 27.5, 28.5 and 29.0):
//   1. The triggers of a nested Insert, Modify or Delete run for the nested row with Rec = xRec = the buffer of the record at the call, whether
//      the record is a local record or the trigger's own Rec, handed on by var or by value, through one procedure or two, and whichever
//      trigger runs the nested statement: the table's own, or the extension's before, on or after trigger of Insert, Modify, Delete or Rename.
//   2. A nested Rename runs its triggers with Rec = the new key and xRec = the old key, both with the value the record held at the call.
//   3. With RunTrigger false the nested statement runs no trigger and still changes the table.
//   4. A record handed by var is the same variable in the caller: what the procedure assigns, fetches with Get or changes with Rename is
//      what the caller holds after the call. By value the caller's record is unchanged. This holds for a local record and for Rec.
//   5. After the nested act returns, Rec of the outer trigger is unchanged, except when Rec itself was handed by var: then Rec is the
//      record as the procedure left it, and the outer statement goes on with that record (a changed key inserts, modifies or deletes
//      another row; an Insert of an existing key raises DB:RecordExists).
//   6. xRec of the outer trigger after the nested act is unchanged, except after a nested Rename of the Rec handed by var: xRec is then
//      the old key with the value put.
//   7. A nested statement on a missing row (Modify, Delete or Rename of the row the outer Insert has not written yet) raises
//      DB:RecordNotFound; Insert of an existing key raises DB:RecordExists; a Modify of the row the outer Modify is changing raises
//      DB:RecordChanged. Local records, records by value and records handed through two procedures give the same outcome as one var hop.
// State: every test starts with Start() (DeleteAll, the rows OLD and OLD2, a reset log, nothing armed), so no test depends on another. Observe()
//   commits before and after the cell; when a test fails between the two commits its rows stay in the test database, and only a rerun on a
//   kept database starts with them (the next Start() clears them). The SingleInstance logs are reset by the first statement of each cell.
// BC versions: 27, 28, 29

// local object: the test codeunit of the objects in XRecVarTransferObjects.al.
codeunit 86476 "LT XRV Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRV Log";
        Setup: Codeunit "LT XRV Setup";

    local procedure Start()
    var
        Row: Record "LT XRV Row";
    begin
        Row.DeleteAll();
        Row.K := 'OLD';
        Row.V := 'stored';
        Row.Insert(false);
        Row.K := 'OLD2';
        Row.V := 'stored2';
        Row.Insert(false);
        Log.Reset();
        Setup.Arm('', 0, false, false, 0, 0, false, false, '');
    end;

    local procedure Observe(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XRV Row";
        Ok: Boolean;
        Rows: Text;
        i: Integer;
    begin
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT XRV Outer");
        Observer.Observe('ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('err');
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        if Row.FindSet() then
            repeat
                Rows += Row.K + '/' + Row.V + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Row.DeleteAll();
        Commit();
    end;

    [Test]
    procedure TI_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before NEW/inner');
        Observer.Expect('l5', 'd1 M in NEW/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 M out NEW/put');
        Observer.Expect('l15', 'd1 N after NEW/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before NEW/inner');
        Observer.Expect('l5', 'd1 M in NEW/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 M out NEW/put');
        Observer.Expect('l15', 'd1 N after NEW/inner');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/inner');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before NEW/inner');
        Observer.Expect('l5', 'd1 M in NEW/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 M out NEW/put');
        Observer.Expect('l15', 'd1 R after NEW/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=IN/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before NEW/inner');
        Observer.Expect('l5', 'd1 M in NEW/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 M out NEW/put');
        Observer.Expect('l15', 'd1 R after NEW/inner');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/inner');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before NEW/inner');
        Observer.Expect('l3', 'd1 M in NEW/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 M out NEW/put');
        Observer.Expect('l13', 'd1 N after NEW/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before NEW/inner');
        Observer.Expect('l3', 'd1 M in NEW/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 M out NEW/put');
        Observer.Expect('l13', 'd1 N after NEW/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before NEW/inner');
        Observer.Expect('l3', 'd1 M in NEW/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 M out NEW/put');
        Observer.Expect('l13', 'd1 R after NEW/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=IN/put X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=IN/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before NEW/inner');
        Observer.Expect('l3', 'd1 M in NEW/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 M out NEW/put');
        Observer.Expect('l13', 'd1 R after NEW/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 N after NEW/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 N after NEW/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 R after NEW/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 R after NEW/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before NEW/inner');
        Observer.Expect('l9', 'd1 M in NEW/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l18', 'd1 M out NEW/put');
        Observer.Expect('l19', 'd1 N after NEW/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before NEW/inner');
        Observer.Expect('l9', 'd1 M in NEW/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l18', 'd1 M out NEW/put');
        Observer.Expect('l19', 'd1 N after NEW/inner');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/inner');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, true, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before NEW/inner');
        Observer.Expect('l9', 'd1 M in NEW/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l18', 'd1 M out NEW/put');
        Observer.Expect('l19', 'd1 R after NEW/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, true, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, false, 1, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before NEW/inner');
        Observer.Expect('l9', 'd1 M in NEW/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l18', 'd1 M out NEW/put');
        Observer.Expect('l19', 'd1 R after NEW/inner');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, false, 1, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/inner');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L2V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 2, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 N after NEW/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L2V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 2, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L2B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 2, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 N after NEW/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L2B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 2, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R2V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 2, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 R after NEW/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R2V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 2, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R2B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 2, 1, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=NEW/put X=NEW/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=NEW/put X=NEW/put');
        Observer.Expect('l16', 'd1 M out NEW/put');
        Observer.Expect('l17', 'd1 R after NEW/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R2B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 2, 1, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 2, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 2, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 2, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 2, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/inner');
        Observer.Expect('l7', 'd1 M in NEW/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnModify R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 3, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/');
        Observer.Expect('l7', 'd1 M in NEW/');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 3, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/');
        Observer.Expect('l7', 'd1 M in NEW/');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 3, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/buf');
        Observer.Expect('l7', 'd1 M in NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 3, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/buf');
        Observer.Expect('l7', 'd1 M in NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=NEW/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=NEW/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=NEW/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 4, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/');
        Observer.Expect('l7', 'd1 M in NEW/');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 4, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before NEW/');
        Observer.Expect('l7', 'd1 M in NEW/');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 4, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/buf');
        Observer.Expect('l7', 'd1 M in NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 4, false, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before NEW/buf');
        Observer.Expect('l7', 'd1 M in NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=NEW/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=NEW/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=NEW/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=NEW/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD/inner');
        Observer.Expect('l5', 'd1 M in OLD/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 N after OLD/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD/inner');
        Observer.Expect('l5', 'd1 M in OLD/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 N after OLD/inner');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/inner');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD/inner');
        Observer.Expect('l5', 'd1 M in OLD/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 R after OLD/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD/inner');
        Observer.Expect('l5', 'd1 M in OLD/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 R after OLD/inner');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/inner');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD/inner');
        Observer.Expect('l3', 'd1 M in OLD/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 N after OLD/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD/inner');
        Observer.Expect('l3', 'd1 M in OLD/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 N after OLD/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD/inner');
        Observer.Expect('l3', 'd1 M in OLD/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 R after OLD/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD/inner');
        Observer.Expect('l3', 'd1 M in OLD/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 R after OLD/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/inner');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD/inner');
        Observer.Expect('l9', 'd1 M in OLD/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l18', 'd1 M out OLD/put');
        Observer.Expect('l19', 'd1 N after OLD/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD/inner');
        Observer.Expect('l9', 'd1 M in OLD/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l18', 'd1 M out OLD/put');
        Observer.Expect('l19', 'd1 N after OLD/inner');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/inner');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD/inner');
        Observer.Expect('l9', 'd1 M in OLD/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l18', 'd1 M out OLD/put');
        Observer.Expect('l19', 'd1 R after OLD/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD/inner');
        Observer.Expect('l9', 'd1 M in OLD/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l18', 'd1 M out OLD/put');
        Observer.Expect('l19', 'd1 R after OLD/inner');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/inner');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L2V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 2, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L2V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 2, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L2B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 2, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L2B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 2, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R2V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 2, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R2V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 2, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R2B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 2, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R2B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 2, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/inner');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD/put');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD/put');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD/stored');
        Observer.Expect('l5', 'd1 M in OLD/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 N after OLD/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD/stored');
        Observer.Expect('l5', 'd1 M in OLD/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 N after OLD/stored');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/stored2');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD/buf');
        Observer.Expect('l5', 'd1 M in OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 R after OLD/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD/buf');
        Observer.Expect('l5', 'd1 M in OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out OLD/put');
        Observer.Expect('l15', 'd1 R after OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/stored2');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD/stored');
        Observer.Expect('l3', 'd1 M in OLD/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 N after OLD/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD/stored');
        Observer.Expect('l3', 'd1 M in OLD/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 N after OLD/stored');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD/buf');
        Observer.Expect('l3', 'd1 M in OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 R after OLD/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD/buf');
        Observer.Expect('l3', 'd1 M in OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out OLD/put');
        Observer.Expect('l13', 'd1 R after OLD/buf');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD/');
        Observer.Expect('l9', 'd1 M in OLD/');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD/');
        Observer.Expect('l9', 'd1 M in OLD/');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/stored2');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD/buf');
        Observer.Expect('l9', 'd1 M in OLD/buf');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD/buf');
        Observer.Expect('l9', 'd1 M in OLD/buf');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/stored2');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L2V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 2, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L2V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 2, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L2B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 2, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L2B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 2, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R2V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 2, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R2V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 2, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R2B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 2, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R2B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 2, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/put X=OLD/buf');
        Observer.Expect('rows', 'OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 R after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD/put');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD/put');
        Observer.Expect('rows', 'OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD/buf');
        Observer.Expect('l7', 'd1 M in OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD/stored');
        Observer.Expect('l5', 'd1 M in OLD/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD/stored');
        Observer.Expect('l5', 'd1 M in OLD/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after OLD2/stored2');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before REN/stored');
        Observer.Expect('l5', 'd1 M in REN/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before REN/stored');
        Observer.Expect('l5', 'd1 M in REN/stored');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after OLD2/stored2');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD/stored');
        Observer.Expect('l3', 'd1 M in OLD/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD/stored');
        Observer.Expect('l3', 'd1 M in OLD/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after OLD/stored');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before REN/stored');
        Observer.Expect('l3', 'd1 M in REN/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd0 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before REN/stored');
        Observer.Expect('l3', 'd1 M in REN/stored');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD/');
        Observer.Expect('l9', 'd1 M in OLD/');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD/');
        Observer.Expect('l9', 'd1 M in OLD/');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after OLD2/stored2');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, true, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before REN/stored');
        Observer.Expect('l9', 'd1 M in REN/stored');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=REN/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=REN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, false, 1, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before REN/stored');
        Observer.Expect('l9', 'd1 M in REN/stored');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=REN/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=REN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after REN/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, false, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after OLD2/stored2');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L2V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 2, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L2V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 2, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L2B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 2, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L2B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 2, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R2V_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 2, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R2V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 2, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R2B_RenSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 2, 4, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R2B_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 2, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 N after IN/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/inner');
        Observer.Expect('l7', 'd1 M in REN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=REN/put X=REN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=REN/put X=REN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=REN/put X=REN/put');
        Observer.Expect('l16', 'd1 M out REN/put');
        Observer.Expect('l17', 'd1 R after REN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_InsSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 1, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/inner');
        Observer.Expect('l7', 'd1 M in REN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=REN/put X=REN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=REN/put X=REN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=REN/put X=REN/put');
        Observer.Expect('l16', 'd1 M out REN/put');
        Observer.Expect('l17', 'd1 R after REN/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 M out IN/put');
        Observer.Expect('l17', 'd1 R after IN/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The changes to the LT XRV Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordChanged');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/inner');
        Observer.Expect('l7', 'd1 M in OLD/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/inner');
        Observer.Expect('l7', 'd1 M in REN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnModify R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnModify R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=REN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_ModSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 2, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/inner');
        Observer.Expect('l7', 'd1 M in REN/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnModify R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnModify R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=REN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/inner');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD/stored');
        Observer.Expect('l7', 'd1 M in OLD/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD/put X=OLD/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD/put X=OLD/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD/put X=OLD/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD/put X=OLD/put');
        Observer.Expect('l16', 'd1 M out OLD/put');
        Observer.Expect('l17', 'd1 N after OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_L1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, false, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 N after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=REN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/put');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_DelSame()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 3, false, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''REN''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before REN/stored');
        Observer.Expect('l7', 'd1 M in REN/stored');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=REN/put X=REN/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=REN/put X=REN/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=REN/put X=REN/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=REN/put X=REN/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=REN/put X=REN/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=REN/put X=REN/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ER_R1B_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ER', 4, true, false, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 M out OLD2/put');
        Observer.Expect('l17', 'd1 R after OLD2/stored2');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1V_InsOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, true, 1, 1, true, false, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 M out IN/put');
        Observer.Expect('l9', 'd1 N after IN/put');
        Observer.Expect('l10', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_L1B_InsOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, false, false, 1, 1, true, false, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 N before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 M out IN/put');
        Observer.Expect('l9', 'd1 N after IN/inner');
        Observer.Expect('l10', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1V_InsOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, true, 1, 1, true, false, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 M out IN/put');
        Observer.Expect('l9', 'd1 R after IN/put');
        Observer.Expect('l10', 'd0 E.OnInsert after R=IN/put X=NEW/buf');
        Observer.Expect('l11', 'd0 E.OnAfterInsert R=IN/put X=NEW/buf');
        Observer.Expect('l12', 'd0 E.OnAfterInsert after R=IN/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EI_R1B_InsOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1, true, false, 1, 1, true, false, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 R before IN/inner');
        Observer.Expect('l7', 'd1 M in IN/inner');
        Observer.Expect('l8', 'd1 M out IN/put');
        Observer.Expect('l9', 'd1 R after IN/inner');
        Observer.Expect('l10', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1V_ModOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, true, 1, 2, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 N after OLD2/put');
        Observer.Expect('l10', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_L1B_ModOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, false, false, 1, 2, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 N after OLD2/inner');
        Observer.Expect('l10', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1V_ModOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, true, 1, 2, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 R after OLD2/put');
        Observer.Expect('l10', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EM_R1B_ModOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EM', 2, true, false, 1, 2, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/inner');
        Observer.Expect('l7', 'd1 M in OLD2/inner');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 R after OLD2/inner');
        Observer.Expect('l10', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1V_DelOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, true, 1, 3, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 N after OLD2/put');
        Observer.Expect('l10', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_L1B_DelOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, false, false, 1, 3, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 N before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 N after OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1V_DelOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, true, 1, 3, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 R after OLD2/put');
        Observer.Expect('l10', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure ED_R1B_DelOther_NoTrig()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3, true, false, 1, 3, true, false, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 R before OLD2/stored2');
        Observer.Expect('l7', 'd1 M in OLD2/stored2');
        Observer.Expect('l8', 'd1 M out OLD2/put');
        Observer.Expect('l9', 'd1 R after OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, false, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TI_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TI', 1, true, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnInsert R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=IN/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=IN/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure TM_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 2, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnModify R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=IN/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure TD_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnDelete R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 N after IN/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before IN/inner');
        Observer.Expect('l5', 'd1 M in IN/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 M out IN/put');
        Observer.Expect('l15', 'd1 R after IN/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=IN/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=IN/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before OLD2/inner');
        Observer.Expect('l5', 'd1 M in OLD2/inner');
        Observer.Expect('l6', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 N before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 N after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure TR_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TR', 4, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd1 R before OLD2/stored2');
        Observer.Expect('l5', 'd1 M in OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 M out OLD2/put');
        Observer.Expect('l15', 'd1 R after OLD2/put');
        Observer.Expect('l16', 'd0 T.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=OLD2/put X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, false, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l17', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l18', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1, true, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd0 T.OnInsert R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd0 T.OnInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnInsert R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnInsert after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterInsert R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=IN/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=IN/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=IN/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=IN/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The LT XRV Row does not exist. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EBM_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBM', 2, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeModify after R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd0 T.OnModify R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd0 T.OnModify after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnModify R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnModify after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterModify R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=IN/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=IN/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD2/put X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l17', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l18', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd0 T.OnDelete R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd0 T.OnDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd0 E.OnDelete R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd0 E.OnDelete after R=IN/put X=OLD2/put');
        Observer.Expect('l19', 'd0 E.OnAfterDelete R=IN/put X=OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 N after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''IN''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before IN/inner');
        Observer.Expect('l3', 'd1 M in IN/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 M out IN/put');
        Observer.Expect('l13', 'd1 R after IN/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=IN/put X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=IN/put X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=IN/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=IN/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=IN/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'The record in table LT XRV Row already exists. Identification fields and values: K=''OLD2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('lines', '18');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before OLD2/inner');
        Observer.Expect('l3', 'd1 M in OLD2/inner');
        Observer.Expect('l4', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD/stored;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 N before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 N after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EBR_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBR', 4, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd1 R before OLD2/stored2');
        Observer.Expect('l3', 'd1 M in OLD2/stored2');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 M out OLD2/put');
        Observer.Expect('l13', 'd1 R after OLD2/put');
        Observer.Expect('l14', 'd0 E.OnBeforeRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l15', 'd0 T.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l16', 'd0 T.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l17', 'd0 E.OnRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l18', 'd0 E.OnRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('l19', 'd0 E.OnAfterRename R=OLD2/put X=OLD/stored');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, true, 1, 2, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, true, 1, 3, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=OLD2/put X=NEW/buf');
        Observer.Expect('rows', 'NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, false, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1, true, true, 1, 4, true, true, 'NEW');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterInsert after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;NEW/buf;OLD/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EAM_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAM', 2, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnModify after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterModify R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterModify after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;OLD/buf;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD/buf');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD2/put X=OLD/buf');
        Observer.Expect('rows', 'OLD2/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_L1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, false, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_R1V_RenOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3, true, true, 1, 4, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeRename R=IN/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeRename after R=IN/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnRename R=IN/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnRename after R=IN/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterRename R=IN/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterRename after R=IN/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterDelete after R=IN/put X=OLD2/put');
        Observer.Expect('rows', 'IN/put;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 N after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1V_InsOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, true, 1, 1, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before IN/inner');
        Observer.Expect('l9', 'd1 M in IN/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeInsert R=IN/put X=IN/put');
        Observer.Expect('l11', 'd1 E.OnBeforeInsert after R=IN/put X=IN/put');
        Observer.Expect('l12', 'd1 T.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l13', 'd1 T.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l14', 'd1 E.OnInsert R=IN/put X=IN/put');
        Observer.Expect('l15', 'd1 E.OnInsert after R=IN/put X=IN/put');
        Observer.Expect('l16', 'd1 E.OnAfterInsert R=IN/put X=IN/put');
        Observer.Expect('l17', 'd1 E.OnAfterInsert after R=IN/put X=IN/put');
        Observer.Expect('l18', 'd1 M out IN/put');
        Observer.Expect('l19', 'd1 R after IN/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=IN/put X=OLD/stored');
        Observer.Expect('rows', 'IN/put;OLD2/stored2;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1V_ModOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, true, 1, 2, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before OLD2/inner');
        Observer.Expect('l9', 'd1 M in OLD2/inner');
        Observer.Expect('l10', 'd1 E.OnBeforeModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterModify R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterModify after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'OLD2/put;REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_L1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, false, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 N before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 N after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=REN/stored X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;

    [Test]
    procedure EAR_R1V_DelOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAR', 4, true, true, 1, 3, true, true, 'OLD');
        Observe(Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 E.OnBeforeRename R=REN/stored X=OLD/stored');
        Observer.Expect('l2', 'd0 E.OnBeforeRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l3', 'd0 T.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l4', 'd0 T.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l5', 'd0 E.OnRename R=REN/stored X=OLD/stored');
        Observer.Expect('l6', 'd0 E.OnRename after R=REN/stored X=OLD/stored');
        Observer.Expect('l7', 'd0 E.OnAfterRename R=REN/stored X=OLD/stored');
        Observer.Expect('l8', 'd1 R before OLD2/stored2');
        Observer.Expect('l9', 'd1 M in OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnBeforeDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l11', 'd1 E.OnBeforeDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l12', 'd1 T.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l13', 'd1 T.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l14', 'd1 E.OnDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l15', 'd1 E.OnDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l16', 'd1 E.OnAfterDelete R=OLD2/put X=OLD2/put');
        Observer.Expect('l17', 'd1 E.OnAfterDelete after R=OLD2/put X=OLD2/put');
        Observer.Expect('l18', 'd1 M out OLD2/put');
        Observer.Expect('l19', 'd1 R after OLD2/put');
        Observer.Expect('l20', 'd0 E.OnAfterRename after R=OLD2/put X=OLD/stored');
        Observer.Expect('rows', 'REN/stored;');
        Observer.Verify();
    end;
}
