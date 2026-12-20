// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecLoadFieldsObjects.al (89157-89159)
// Probe (al-runner issue 6924): what Rec and xRec hold (key, a loaded field, an unloaded field) in the insert and delete triggers of a
//   table extension and in the table's own OnInsert and OnDelete when the record variable has SetLoadFields before the statement:
//   SetLoadFields(A) or SetLoadFields(B) or none (control), then Init and assigns and Insert(true); Get or FindFirst and Delete(true);
//   Get or FindFirst, key assigned, Insert(true); Init with only the key and Insert(true) or Delete(true); AddLoadFields after SetLoadFields.
//   A second variable O modifies the stored row between the Get and the statement (cells GetOtherMod).
//   Each trigger logs Rec and xRec read inline and read by value in a codeunit. The test then reads the record variable and the stored row.
//   Row OLD (A = stA, B = stB) exists before every test.
// Facts: SetLoadFields makes no difference to what the triggers see. In every insert and delete trigger, inline and by value, xRec equals
//   Rec and holds the buffer at the call, loaded and unloaded fields alike (Rec and xRec read the unloaded field B with the value the
//   buffer or the stored row has, not blank), and the key is the key at the call (NEW after a key assignment, also after Get).
//   The unloaded field is loaded from the database when it is read: when the other variable changed B in the stored row after the Get,
//   Rec and xRec show the changed B (chgB), also on Insert(true) with a new key. When the loaded field A changed in the stored row, reading
//   B in the first trigger raises error code InconsistentRead (cells GetOtherModA): no trigger line is logged.
//   Measured in a standalone app and the same on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 89160 "LT XRL LoadFields Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRL Log";

    local procedure Start()
    var
        Row: Record "LT XRL Row";
    begin
        Row.DeleteAll();
        Row.K := 'OLD';
        Row.A := 'stA';
        Row.B := 'stB';
        Row.Insert(false);
        Log.Reset();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer"; RowKey: Code[20])
    var
        S: Record "LT XRL Row";
    begin
        if S.Get(RowKey) then
            Observer.Observe('stored ' + RowKey, S.A + '/' + S.B)
        else
            Observer.Observe('stored ' + RowKey, 'none');
    end;

    [Test]
    procedure Ins_LoadA_Init()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Init();
        T.K := 'NEW';
        T.A := 'bufA';
        T.B := 'bufB';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('rec after', 'NEW/bufA/bufB');
        Observer.Expect('stored NEW', 'bufA/bufB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadB_Init()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(B);
        T.Init();
        T.K := 'NEW';
        T.A := 'bufA';
        T.B := 'bufB';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('rec after', 'NEW/bufA/bufB');
        Observer.Expect('stored NEW', 'bufA/bufB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_None_Init()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Init();
        T.K := 'NEW';
        T.A := 'bufA';
        T.B := 'bufB';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('rec after', 'NEW/bufA/bufB');
        Observer.Expect('stored NEW', 'bufA/bufB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_KeyOnly()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Init();
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW// X=NEW//');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW// X=NEW//');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW// X=NEW//');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW// X=NEW//');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW// X=NEW//');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW// X=NEW//');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW// X=NEW//');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW// X=NEW//');
        Observer.Expect('rec after', 'NEW//');
        Observer.Expect('stored NEW', '/');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_NoInit()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.K := 'NEW';
        T.A := 'bufA';
        T.B := 'bufB';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('rec after', 'NEW/bufA/bufB');
        Observer.Expect('stored NEW', 'bufA/bufB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadB_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(B);
        T.Get('OLD');
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_None_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Get('OLD');
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_GetAssign()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.K := 'NEW';
        T.A := 'bufA';
        T.B := 'bufB';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/bufA/bufB X=NEW/bufA/bufB');
        Observer.Expect('rec after', 'NEW/bufA/bufB');
        Observer.Expect('stored NEW', 'bufA/bufB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_FindFirst()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.FindFirst();
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_AddB_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.AddLoadFields(B);
        T.Get('OLD');
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadB_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(B);
        T.Get('OLD');
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_None_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Get('OLD');
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_FindFirst()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.FindFirst();
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_GetAssignB()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.B := 'bufB';
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/bufB X=OLD/stA/bufB');
        Observer.Expect('rec after', 'OLD/stA/bufB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_GetAssignA()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.A := 'bufA';
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/bufA/stB X=OLD/bufA/stB');
        Observer.Expect('rec after', 'OLD/bufA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_KeyOnly()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Init();
        T.K := 'OLD';
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD// X=OLD//');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD// X=OLD//');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD// X=OLD//');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD// X=OLD//');
        Observer.Expect('rec after', 'OLD//');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_None_KeyOnly()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Init();
        T.K := 'OLD';
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD// X=OLD//');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD// X=OLD//');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD// X=OLD//');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD// X=OLD//');
        Observer.Expect('rec after', 'OLD//');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_AddB_Get()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.AddLoadFields(B);
        T.Get('OLD');
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_GetOtherModB()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        O.Get('OLD');
        O.B := 'chgB';
        O.Modify(false);
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/chgB X=OLD/stA/chgB');
        Observer.Expect('rec after', 'OLD/stA/chgB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_GetOtherModA()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        O.Get('OLD');
        O.A := 'chgA';
        O.Modify(false);
        // 'stored OLD' is not asserted in this cell: it was not observed, and no measurement shows what the row holds after the failed Delete.
        asserterror T.Delete(true);
        Observer.ObserveError('err');
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A);
        Observer.Expect('err|text', 'The field ''A'' on table ''LT XRL Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''B''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''K=''OLD''''\    ');
        Observer.Expect('err|code', 'InconsistentRead');
        Observer.Expect('lines', '0');
        Observer.Expect('rec after', 'OLD/stA');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_GetOtherModA()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        O.Get('OLD');
        O.A := 'chgA';
        O.Modify(false);
        T.K := 'NEW';
        asserterror T.Insert(true);
        Observer.ObserveError('err');
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('err|text', 'The field ''A'' on table ''LT XRL Row'' has changed in the database between initial and JIT load. The fields causing the JIT load are: ''B''.\\The error may be transient if multiple users are editing the same record or permanent if the same user edits the record while keeping an old record.\\Identification values: ''K=''OLD''''\    ');
        Observer.Expect('err|code', 'InconsistentRead');
        Observer.Expect('lines', '0');
        Observer.Expect('rec after', 'NEW/stA');
        Observer.Expect('stored NEW', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Del_None_GetOtherModB()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Get('OLD');
        O.Get('OLD');
        O.B := 'chgB';
        O.Modify(false);
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD/stA/stB X=OLD/stA/stB');
        Observer.Expect('rec after', 'OLD/stA/stB');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LoadA_GetOtherModB()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        O.Get('OLD');
        O.B := 'chgB';
        O.Modify(false);
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/chgB X=NEW/stA/chgB');
        Observer.Expect('rec after', 'NEW/stA/chgB');
        Observer.Expect('stored NEW', 'stA/chgB');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_None_GetOtherModB()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.Get('OLD');
        O.Get('OLD');
        O.B := 'chgB';
        O.Modify(false);
        T.K := 'NEW';
        T.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'NEW');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l2', 'E.OnBeforeInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l3', 'T.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l4', 'T.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l5', 'E.OnInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l6', 'E.OnInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l7', 'E.OnAfterInsert inline R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('l8', 'E.OnAfterInsert byval R=NEW/stA/stB X=NEW/stA/stB');
        Observer.Expect('rec after', 'NEW/stA/stB');
        Observer.Expect('stored NEW', 'stA/stB');
        Observer.Verify();
    end;

    [Test]
    procedure Del_LoadA_KeyOnlyRead()
    var
        T: Record "LT XRL Row";
        O: Record "LT XRL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        T.SetLoadFields(A);
        T.Get('OLD');
        T.Init();
        T.K := 'OLD';
        T.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec after', T.K + '/' + T.A + '/' + T.B);
        ObserveStored(Observer, 'OLD');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'E.OnBeforeDelete inline R=OLD// X=OLD//');
        Observer.Expect('l2', 'E.OnBeforeDelete byval R=OLD// X=OLD//');
        Observer.Expect('l3', 'T.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l4', 'T.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l5', 'E.OnDelete inline R=OLD// X=OLD//');
        Observer.Expect('l6', 'E.OnDelete byval R=OLD// X=OLD//');
        Observer.Expect('l7', 'E.OnAfterDelete inline R=OLD// X=OLD//');
        Observer.Expect('l8', 'E.OnAfterDelete byval R=OLD// X=OLD//');
        Observer.Expect('rec after', 'OLD//');
        Observer.Expect('stored OLD', 'none');
        Observer.Verify();
    end;
}
