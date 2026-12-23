// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects: BlankRowRouteObjects.al
// The trigger log of every case of "BLPR Tests" that reaches First(). Letters: G/C/N = OnAfterGetRecord/OnAfterGetCurrRecord/OnNewRecord of the
// host page (g/c/n of the part), F<Which><answer> = OnFindRecord, X<Steps>><moved> = OnNextRecord, each followed by the row's Id;
// '|' marks the start of the steps and the start of First().
// Probe: al-runner issue 11168; measured on BC 28.5 with a standalone app and by the corpus CI matrix (27.5, 28.5, 29.0).
// Seven logs differ by version: 27.5 and 29.0 run OnNewRecord and OnAfterGetCurrRecord of the blank record once more than 28.5.
codeunit 52615 "BLPR Log Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "BLPR Log";
        B: Codeunit "BLPR Fill B";
        PendingSteps: Text;
        ShownId: Text;
        Trail: Text;
        RowCount: Integer;
        FirstAnswer: Boolean;

    [Test]
    procedure HostWithPart_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with a ListPart, InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunHostWithPart('V');
        Assert.AreEqual('N0 C0 n0 c0 n0 c0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure HostWithPart_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with a ListPart, InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunHostWithPart('A');
        Assert.AreEqual('N0 C0 n0 c0 n0 c0 | G3 G3 G2 G1 G3 G3 C3 n0 c0 n0 c0 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure HostWithPart_PartFieldFills_TriggerLog()
    // CLAIM: a Worksheet with a ListPart, InsertAllowed = false, OpenEdit; a field OnValidate of the part inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunHostWithPart('p');
        Assert.AreEqual('N0 C0 n0 c0 n0 c0 | G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure HostWithPart_PartActionFills_TriggerLog()
    // CLAIM: a Worksheet with a ListPart, InsertAllowed = false, OpenEdit; an action of the part inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunHostWithPart('q');
        Assert.AreEqual('N0 C0 n0 c0 n0 c0 | n0 c0 n0 c0 G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure HostWithPart_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with a ListPart, InsertAllowed = false, OpenEdit; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunHostWithPart('T');
        Assert.AreEqual('N0 C0 n0 c0 n0 c0 | |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Modal_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false run with RunModal and a ModalPageHandler; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunModal('V');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Modal_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false run with RunModal and a ModalPageHandler; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunModal('A');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Modal_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false run with RunModal and a ModalPageHandler; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunModal('T');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalOnFindHandler')]
    procedure ModalOnFind_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with OnFindRecord and OnNextRecord run with RunModal and a ModalPageHandler; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunModalOnFind('V');
        Assert.AreEqual('F=>No F=><No N0 C0 | F=Yes G1 C1 F=Yes G1 C1 G2 F=Yes G2 C2 G3 F=Yes G3 C3 |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalOnFindHandler')]
    procedure ModalOnFind_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with OnFindRecord and OnNextRecord run with RunModal and a ModalPageHandler; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunModalOnFind('A');
        Assert.AreEqual('F=>No F=><No N0 C0 | G3 F=><Yes G3 X1>0 X-1>-1 G2 X-1>-1 G1 X-1>0 G3 F=Yes G3 C3 | G1 F=Yes G1 C1', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('ModalOnFindHandler')]
    procedure ModalOnFind_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with OnFindRecord and OnNextRecord run with RunModal and a ModalPageHandler; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunModalOnFind('T');
        Assert.AreEqual('F=>No F=><No N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OpenView_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenView; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunOpenView('V');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure OpenView_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenView; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunOpenView('A');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure OpenView_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenView; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunOpenView('T');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure InsertAllowed_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = true and a non-editable Id column; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunInsertAllowed('V');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure InsertAllowed_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = true and a non-editable Id column; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunInsertAllowed('A');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure InsertAllowed_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = true and a non-editable Id column; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunInsertAllowed('T');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Temporary_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary and InsertAllowed = false; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunTemporary('V');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Temporary_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary and InsertAllowed = false; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunTemporary('A');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Temporary_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary and InsertAllowed = false; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunTemporary('T');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure TemporaryInsertAllowed_FieldFills_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary, InsertAllowed = true and a non-editable Id column; a field OnValidate inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunTemporaryInsertAllowed('V');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure TemporaryInsertAllowed_ActionFills_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary, InsertAllowed = true and a non-editable Id column; an action inserts 3 rows into Rec, then First(): the trigger log.
    begin
        Initialize();
        RunTemporaryInsertAllowed('A');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure TemporaryInsertAllowed_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with SourceTableTemporary, InsertAllowed = true and a non-editable Id column; the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunTemporaryInsertAllowed('T');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Calls_FieldFills_FailedFieldCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then a field OnValidate raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Ve');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G1 |', Trail, 'log');
    end;

    [Test]
    procedure Calls_FieldFills_FailedActionCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then an action raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Vf');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G1 G1 | N0 C0', Trail, 'log');
    end;

    [Test]
    procedure Calls_ActionFills_FailedFieldCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then a field OnValidate raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Ae');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | N0 C0', Trail, 'log');
#endif
    end;

    [Test]
    procedure Calls_ActionFills_FailedActionCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then an action raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Af');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 G3 | N0 C0', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 G3 | N0 C0 N0 C0', Trail, 'log');
#endif
    end;

    [Test]
    procedure Calls_FieldFills_FailedFieldCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then a field OnValidate raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VeT');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G1 |', Trail, 'log');
    end;

    [Test]
    procedure Calls_FieldFills_FailedActionCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then an action raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VfT');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G1 G1 | G1 G2 G3 G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Calls_ActionFills_FailedFieldCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then a field OnValidate raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('AeT');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Calls_ActionFills_FailedActionCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then an action raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('AfT');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 G3 | G1 G1 C1 G1 G2 G3 G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Calls_TestInserts_FailedFieldCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; the test inserts 3 rows, then a field OnValidate raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Te');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Calls_TestInserts_FailedActionCall_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; the test inserts 3 rows, then an action raises an error (asserterror), then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Tf');
        Assert.AreEqual('N0 C0 | G0 | N0 C0', Trail, 'log');
    end;

    [Test]
    procedure Calls_FailedFieldCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('eT');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Calls_FailedActionCall_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action raises an error (asserterror), then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('fT');
        Assert.AreEqual('N0 C0 | | G1 G2 G3 G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Calls_FieldFills_TestDeletes_IdleAction_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then the test deletes the rows, then an action with an empty OnAction runs, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VDO');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 N0 C0 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 N0 C0 N0 C0 |', Trail, 'log');
#endif
    end;

    [Test]
    procedure Calls_ActionFills_TestDeletes_IdleAction_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then the test deletes the rows, then an action with an empty OnAction runs, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('ADO');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 N0 C0 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 N0 C0 N0 C0 |', Trail, 'log');
#endif
    end;

    [Test]
    procedure Calls_FieldFills_TestDeletes_IdleAction_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then the test deletes the rows, then an action with an empty OnAction runs, then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VDOT');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 N0 C0 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 N0 C0 N0 C0 |', Trail, 'log');
#endif
    end;

    [Test]
    procedure Calls_ActionFills_TestDeletes_IdleAction_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then the test deletes the rows, then an action with an empty OnAction runs, then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('ADOT');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 N0 C0 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 N0 C0 N0 C0 |', Trail, 'log');
#endif
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_FieldFills_RunObject_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then a RunObject action opens a Card, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Vr');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_ActionFills_RunObject_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then a RunObject action opens a Card, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Ar');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_FieldFills_TestDeletes_RunObject_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then the test deletes the rows, then a RunObject action opens a Card, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VDr');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_ActionFills_TestDeletes_RunObject_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then the test deletes the rows, then a RunObject action opens a Card, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('ADr');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 builds the blank record (N0 C0) once less here than 27.5 and 29.0.
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 |', Trail, 'log');
#else
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | N0 C0', Trail, 'log');
#endif
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_FieldFills_TestDeletes_RunObject_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a field OnValidate inserts 3 rows into Rec, then the test deletes the rows, then a RunObject action opens a Card, then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('VDrT');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_ActionFills_TestDeletes_RunObject_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; an action inserts 3 rows into Rec, then the test deletes the rows, then a RunObject action opens a Card, then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('ADrT');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_TestInserts_RunObject_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; the test inserts 3 rows, then a RunObject action opens a Card, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('Tr');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Calls_RunObject_TestInserts_TriggerLog()
    // CLAIM: a Worksheet with InsertAllowed = false, OpenEdit; a RunObject action opens a Card, then the test inserts 3 rows, then First(): the trigger log.
    begin
        Initialize();
        RunCalls('rT');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_FieldFillsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Vin');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_FieldFillsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Vout');
        Assert.AreEqual('N0 C0 | G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_ActionFillsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Ain');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_ActionFillsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Aout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_TestInsertsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Tin');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_TestInsertsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Tout');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageGrp_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Grp, 1); the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageGrp(false, 'Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_FieldFillsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Vin');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_FieldFillsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Vout');
        Assert.AreEqual('N0 C0 | G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_ActionFillsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Ain');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_ActionFillsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Aout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_TestInsertsInside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Tin');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_TestInsertsOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Tout');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure OnOpenPageCode_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: OnOpenPage does Rec.SetRange(Cd, 'A'); the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunOnOpenPageCode(false, 'Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_FieldFillsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Vin');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_FieldFillsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Vout');
        Assert.AreEqual('N0 C0 | G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_ActionFillsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Ain');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_ActionFillsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Aout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_TestInsertsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Tin');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_TestInsertsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Tout');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewGrp_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Grp = const(1)); the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewGrp(false, 'Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_FieldFillsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Vin');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_FieldFillsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Vout');
        Assert.AreEqual('N0 C0 | G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_ActionFillsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Ain');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_ActionFillsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Aout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_TestInsertsInside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Tin');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_TestInsertsOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Tout');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure SourceTableViewCode_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: SourceTableView = where(Cd = const('A')); the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunSourceTableViewCode(false, 'Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_FieldFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Vin');
        Assert.AreEqual('N0 C0 | N0 C0 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_FieldFillsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Vout');
        Assert.AreEqual('N0 C0 | N0 C0 G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Vmix');
        Assert.AreEqual('N0 C0 | N0 C0 G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_ActionFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Ain');
        Assert.AreEqual('N0 C0 | N0 C0 G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_ActionFillsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Aout');
        Assert.AreEqual('N0 C0 | N0 C0 N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Amix');
        Assert.AreEqual('N0 C0 | N0 C0 G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_TestInsertsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Tin');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_TestInsertsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Tout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterGrp_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Grp = 1, then the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltI,Tmix');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_FieldFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Vin');
        Assert.AreEqual('N0 C0 | N0 C0 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_FieldFillsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then a field OnValidate inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Vout');
        Assert.AreEqual('N0 C0 | N0 C0 G1 G2 G3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Vmix');
        Assert.AreEqual('N0 C0 | N0 C0 G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_ActionFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Ain');
        Assert.AreEqual('N0 C0 | N0 C0 G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_ActionFillsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Aout');
        Assert.AreEqual('N0 C0 | N0 C0 N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Amix');
        Assert.AreEqual('N0 C0 | N0 C0 G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_TestInsertsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Tin');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_TestInsertsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then the test inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Tout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_PageFilterCode_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; the test sets the page filter Cd = A, then the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'FltC,Tmix');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_ActionFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI,Ain');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G1 G3 G3 C3 | G1 G1 C1', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_ActionFillsOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then an action inserts 3 rows outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI,Aout');
        Assert.AreEqual('N0 C0 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI,Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI,Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI,Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeCode_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Cd, 'A'), then an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetC,Amix');
        Assert.AreEqual('N0 C0 | G3 G3 G2 G3 G3 C3 | G2 G2 C2', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeCode_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Cd, 'A'), then the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetC,Tmix');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeCode_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Cd, 'A'), then a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetC,Vmix');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeAndFill_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1) and inserts 3 rows, the first outside, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetFillI');
        Assert.AreEqual('N0 C0 | G1 G2 G2 C2 G2 C2 G3 G3 C3 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_SetRangeGrp_TriggerLog()
    // CLAIM: a Worksheet without filters at open; a field OnValidate does Rec.SetRange(Grp, 1), then First(): the trigger log.
    begin
        Initialize();
        RunFilter(false, 'SetI');
        Assert.AreEqual('N0 C0 | |', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_FieldFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then a field OnValidate inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Vin');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 G4 C4 G4 C4 G5 G5 C5 G6 G6 C6 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_ActionFillsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then an action inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Ain');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 G6 G6 G5 G4 G6 G6 C6 | G4 G4 C4', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_TestInsertsInside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then the test inserts 3 rows inside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Tin');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_FieldFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then a field OnValidate inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Vmix');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 G4 G5 G5 C5 G5 C5 G6 G6 C6 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_ActionFillsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then an action inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Amix');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 G6 G6 G5 G6 G6 C6 | G5 G5 C5', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_TestInsertsFirstOutside_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then the test inserts 3 rows, the first outside the filter, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI,Tmix');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 |', Trail, 'log');
    end;

    [Test]
    procedure Filter_AfterRowsOutside_PageFilterGrp_TriggerLog()
    // CLAIM: a Worksheet without filters at open; 3 rows outside the filter exist before the open; the test sets the page filter Grp = 1, then First(): the trigger log.
    begin
        Initialize();
        RunFilter(true, 'FltI');
        Assert.AreEqual('G1 G2 G3 G1 G1 C1 | N0 C0 |', Trail, 'log');
    end;

    local procedure StepsHostWithPart(var P: TestPage "BLPR Host"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
                'p':
                    P.Sub.PHdr.SetValue('x');
                'q':
                    P.Sub.PFill.Invoke();
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunHostWithPart(Steps: Text)
    var
        P: TestPage "BLPR Host";
    begin
        P.OpenEdit();
        StepsHostWithPart(P, Steps);
    end;

    local procedure StepsModal(var P: TestPage "BLPR Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunModal(Steps: Text)
    begin
        PendingSteps := Steps;
        Page.RunModal(Page::"BLPR Ws");
    end;

    [ModalPageHandler]
    procedure ModalHandler(var P: TestPage "BLPR Ws")
    begin
        StepsModal(P, PendingSteps);
    end;

    local procedure StepsModalOnFind(var P: TestPage "BLPR Find Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunModalOnFind(Steps: Text)
    begin
        PendingSteps := Steps;
        Page.RunModal(Page::"BLPR Find Ws");
    end;

    [ModalPageHandler]
    procedure ModalOnFindHandler(var P: TestPage "BLPR Find Ws")
    begin
        StepsModalOnFind(P, PendingSteps);
    end;

    local procedure StepsOpenView(var P: TestPage "BLPR Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunOpenView(Steps: Text)
    var
        P: TestPage "BLPR Ws";
    begin
        P.OpenView();
        StepsOpenView(P, Steps);
    end;

    local procedure StepsInsertAllowed(var P: TestPage "BLPR Insert Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunInsertAllowed(Steps: Text)
    var
        P: TestPage "BLPR Insert Ws";
    begin
        P.OpenEdit();
        StepsInsertAllowed(P, Steps);
    end;

    local procedure StepsTemporary(var P: TestPage "BLPR Temp Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunTemporary(Steps: Text)
    var
        P: TestPage "BLPR Temp Ws";
    begin
        P.OpenEdit();
        StepsTemporary(P, Steps);
    end;

    local procedure StepsTemporaryInsertAllowed(var P: TestPage "BLPR Insert Temp Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'T':
                    Log.Fill(R);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunTemporaryInsertAllowed(Steps: Text)
    var
        P: TestPage "BLPR Insert Temp Ws";
    begin
        P.OpenEdit();
        StepsTemporaryInsertAllowed(P, Steps);
    end;

    local procedure StepsCalls(var P: TestPage "BLPR Fail Ws"; Steps: Text)
    var
        R: Record "BLPR Row";
        I: Integer;
    begin
        Log.Add('|');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'V':
                    P.Hdr.SetValue('x');
                'A':
                    P.Fill.Invoke();
                'O':
                    P.Idle.Invoke();
                'T':
                    Log.Fill(R);
                'D':
                    R.DeleteAll();
                'e':
                    asserterror P.Err.SetValue('x');
                'f':
                    asserterror P.ErrAct.Invoke();
                'r':
                    P.RunObj.Invoke();
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunCalls(Steps: Text)
    var
        P: TestPage "BLPR Fail Ws";
    begin
        P.OpenEdit();
        StepsCalls(P, Steps);
    end;

    local procedure StepsOnOpenPageGrp(var P: TestPage "BLPR Open Grp"; Steps: Text)
    var
        R: Record "BLPR Row B";
        Token: Text;
    begin
        Log.Add('|');
        foreach Token in Steps.Split(',') do
            case Token of
                'Vin':
                    P.Vin.SetValue('x');
                'Ain':
                    P.Ain.Invoke();
                'Tin':
                    B.Fill(R, 1);
                'Vout':
                    P.Vout.SetValue('x');
                'Aout':
                    P.Aout.Invoke();
                'Tout':
                    B.Fill(R, 2);
                'Vmix':
                    P.Vmix.SetValue('x');
                'Amix':
                    P.Amix.Invoke();
                'Tmix':
                    B.Fill(R, 3);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunOnOpenPageGrp(Pre: Boolean; Steps: Text)
    var
        P: TestPage "BLPR Open Grp";
        R: Record "BLPR Row B";
    begin
        if Pre then
            B.Fill(R, 2);
        P.OpenEdit();
        StepsOnOpenPageGrp(P, Steps);
    end;

    local procedure StepsOnOpenPageCode(var P: TestPage "BLPR Open Code"; Steps: Text)
    var
        R: Record "BLPR Row B";
        Token: Text;
    begin
        Log.Add('|');
        foreach Token in Steps.Split(',') do
            case Token of
                'Vin':
                    P.Vin.SetValue('x');
                'Ain':
                    P.Ain.Invoke();
                'Tin':
                    B.Fill(R, 1);
                'Vout':
                    P.Vout.SetValue('x');
                'Aout':
                    P.Aout.Invoke();
                'Tout':
                    B.Fill(R, 2);
                'Vmix':
                    P.Vmix.SetValue('x');
                'Amix':
                    P.Amix.Invoke();
                'Tmix':
                    B.Fill(R, 3);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunOnOpenPageCode(Pre: Boolean; Steps: Text)
    var
        P: TestPage "BLPR Open Code";
        R: Record "BLPR Row B";
    begin
        if Pre then
            B.Fill(R, 2);
        P.OpenEdit();
        StepsOnOpenPageCode(P, Steps);
    end;

    local procedure StepsSourceTableViewGrp(var P: TestPage "BLPR View Grp"; Steps: Text)
    var
        R: Record "BLPR Row B";
        Token: Text;
    begin
        Log.Add('|');
        foreach Token in Steps.Split(',') do
            case Token of
                'Vin':
                    P.Vin.SetValue('x');
                'Ain':
                    P.Ain.Invoke();
                'Tin':
                    B.Fill(R, 1);
                'Vout':
                    P.Vout.SetValue('x');
                'Aout':
                    P.Aout.Invoke();
                'Tout':
                    B.Fill(R, 2);
                'Vmix':
                    P.Vmix.SetValue('x');
                'Amix':
                    P.Amix.Invoke();
                'Tmix':
                    B.Fill(R, 3);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunSourceTableViewGrp(Pre: Boolean; Steps: Text)
    var
        P: TestPage "BLPR View Grp";
        R: Record "BLPR Row B";
    begin
        if Pre then
            B.Fill(R, 2);
        P.OpenEdit();
        StepsSourceTableViewGrp(P, Steps);
    end;

    local procedure StepsSourceTableViewCode(var P: TestPage "BLPR View Code"; Steps: Text)
    var
        R: Record "BLPR Row B";
        Token: Text;
    begin
        Log.Add('|');
        foreach Token in Steps.Split(',') do
            case Token of
                'Vin':
                    P.Vin.SetValue('x');
                'Ain':
                    P.Ain.Invoke();
                'Tin':
                    B.Fill(R, 1);
                'Vout':
                    P.Vout.SetValue('x');
                'Aout':
                    P.Aout.Invoke();
                'Tout':
                    B.Fill(R, 2);
                'Vmix':
                    P.Vmix.SetValue('x');
                'Amix':
                    P.Amix.Invoke();
                'Tmix':
                    B.Fill(R, 3);
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunSourceTableViewCode(Pre: Boolean; Steps: Text)
    var
        P: TestPage "BLPR View Code";
        R: Record "BLPR Row B";
    begin
        if Pre then
            B.Fill(R, 2);
        P.OpenEdit();
        StepsSourceTableViewCode(P, Steps);
    end;

    local procedure StepsFilter(var P: TestPage "BLPR Plain Ws"; Steps: Text)
    var
        R: Record "BLPR Row B";
        Token: Text;
    begin
        Log.Add('|');
        foreach Token in Steps.Split(',') do
            case Token of
                'Vin':
                    P.Vin.SetValue('x');
                'Ain':
                    P.Ain.Invoke();
                'Tin':
                    B.Fill(R, 1);
                'Vout':
                    P.Vout.SetValue('x');
                'Aout':
                    P.Aout.Invoke();
                'Tout':
                    B.Fill(R, 2);
                'Vmix':
                    P.Vmix.SetValue('x');
                'Amix':
                    P.Amix.Invoke();
                'Tmix':
                    B.Fill(R, 3);
                'FltI':
                    P.Filter.SetFilter(Grp, '1');
                'FltC':
                    P.Filter.SetFilter(Cd, 'A');
                'SetI':
                    P.SetI.SetValue('x');
                'SetC':
                    P.SetC.SetValue('x');
                'SetFillI':
                    P.SetFillI.SetValue('x');
            end;
        Log.Add('|');
        FirstAnswer := P.First();
        ShownId := P.Id.Value();
        Trail := Log.Get();
        RowCount := R.Count();
    end;

    local procedure RunFilter(Pre: Boolean; Steps: Text)
    var
        P: TestPage "BLPR Plain Ws";
        R: Record "BLPR Row B";
    begin
        if Pre then
            B.Fill(R, 2);
        P.OpenEdit();
        StepsFilter(P, Steps);
    end;

    [PageHandler]
    procedure TargetHandler(var P: TestPage "BLPR Target")
    begin
    end;

    local procedure Initialize()
    var
        R: Record "BLPR Row";
        Sub: Record "BLPR Sub Row";
        RowB: Record "BLPR Row B";
    begin
        R.DeleteAll();
        Sub.DeleteAll();
        RowB.DeleteAll();
        // A failed call (asserterror) rolls back to the last commit: commit the empty tables, or it brings back an earlier test's rows.
        Commit();
        Log.Reset();
    end;
}
