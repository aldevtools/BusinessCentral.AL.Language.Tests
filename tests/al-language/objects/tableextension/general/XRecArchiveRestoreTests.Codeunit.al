// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecArchiveRestoreObjects.al (80933 - 80941)
// Probe (al-runner issue 6924): xRec in the insert triggers of a table and its extension when a restore from an archive inserts a line and one
//   of these triggers inserts a second line of the same table. The cells vary, for the outer Insert(true), how the record was filled (Init and
//   TransferFields, only TransferFields, Init and assignments, all in a loop on one variable; a new variable per row); the trigger that runs the
//   inner statement; the procedures between that trigger and the inner Insert(true) (procedures of the extension, of another table and of
//   codeunits, or none); how the inner record was filled; and whether the table's OnInsert calls LockTable on Rec, as the OnInsert of Base
//   Application table 37 Sales Line does (it then runs for the outer and for the inner line).
//   Two archive rows are restored, so the loop variable is used again after a nested insert.
//   A log line is 'd<0 outer, 1 inner> <trigger> R=<Rec> X=<xRec>', a record is 'Line No.,From Archive,From Inner,From Trigger'. The outer
//   record sets From Archive and never From Inner; the inner record sets From Inner and, after Init, not From Archive; the table's OnInsert sets
//   From Trigger after its line. TI is the table's OnInsert, EBI, EI and EAI the extension's OnBeforeInsert, OnInsert and OnAfterInsert.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three, with and without LockTable: in every insert trigger, outer and inner, xRec is
//   the buffer of the trigger's own record at its Insert(true) call, whatever stands between the two statements. It does not take over a field
//   that the table's OnInsert sets later (From Trigger). In the OnValidate of the inner record's field xRec is the record before that Validate.
// Not measured: the outer statement in a field's OnValidate (XRecNestedValidateTests.Codeunit.al), a temporary record, an inner Modify, Delete or
//   Rename (XRecVarTransferTests.Codeunit.al has them behind codeunit procedures), an event subscriber between the two statements.
// BC versions: 27, 28, 29

codeunit 80942 "LT XAR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XAR Log";
        Setup: Codeunit "LT XAR Setup";
        Restore: Codeunit "LT XAR Restore";

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 2, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 2, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_ExtCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 2, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_ExtCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 2, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_CuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 3, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_CuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 3, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_CuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 3, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_CuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 3, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 4, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 4, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_ExtTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 4, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_ExtTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 4, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Tab_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Tab_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_Tab_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_Tab_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Ext_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 6, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Ext_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 6, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_Ext_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 6, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_Ext_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 6, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Trigger_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through no procedure (the statement stands in the trigger): in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 7, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Trigger_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through no procedure (the statement stands in the trigger): in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 7, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_Trigger_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through no procedure (the statement stands in the trigger): in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 7, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_Trigger_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through no procedure (the statement stands in the trigger): in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 7, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Cu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through one codeunit procedure: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 8, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Cu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through one codeunit procedure: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 8, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitAssign_EI_Cu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and field assignments in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through one codeunit procedure: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 8, 1, false);
        Restore.Restore(3);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_Cu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through one codeunit procedure: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 8, 1, false);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_TI_TabCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the table's OnInsert through a procedure of the table, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('TI', 1, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 TI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l17', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd0 TI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_TI_TabCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the table's OnInsert through a procedure of the table, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('TI', 1, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 TI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l17', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd0 TI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EBI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnBeforeInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EBI', 1, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd1 Handle R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l4', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l5', 'd1 EBI after R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd0 EBI after R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l10', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd1 Handle R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 EBI after R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EBI after R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l22', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EBI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnBeforeInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EBI', 1, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd1 Handle R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l4', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l5', 'd1 EBI after R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd0 EBI after R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l10', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 EBI after R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EBI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EAI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnAfterInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EAI', 1, 1, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l6', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l7', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd1 EAI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l12', 'd0 EAI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l18', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l19', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd1 EAI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l24', 'd0 EAI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EAI_ExtCuTabCu_InitValidate_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnAfterInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EAI', 1, 1, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l6', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l7', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd1 EAI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l12', 'd0 EAI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l17', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l18', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l19', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd1 EAI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l24', 'd0 EAI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_InitAssign_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and assignments, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 2, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Tab_InitAssign_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and assignments, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 2, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l5', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l10', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l12', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l14', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l15', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l16', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l17', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l18', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l20', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtCuTabCu_InitAssign_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and assignments, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 2, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Tab_InitAssign_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and assignments, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 2, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l5', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l10', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l12', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l15', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l16', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l17', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l18', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l20', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_CopyRec_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by a copy of the Rec of the outer trigger, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 3, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l6', 'd1 TI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l7', 'd1 EI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l8', 'd1 EI after R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l9', 'd1 EAI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 EBI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l17', 'd1 TI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l18', 'd1 EI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l19', 'd1 EI after R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l20', 'd1 EAI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,arch1,tax,trg|20000,arch2,,trg|20001,arch2,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Tab_CopyRec_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by a copy of the Rec of the outer trigger, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 3, false);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 EBI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l5', 'd1 TI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l6', 'd1 EI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l7', 'd1 EI after R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l8', 'd1 EAI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l9', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l10', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l12', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l14', 'd1 EBI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l15', 'd1 TI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l16', 'd1 EI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l17', 'd1 EI after R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l18', 'd1 EAI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l19', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l20', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,arch1,tax,trg|20000,arch2,,trg|20001,arch2,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtCuTabCu_CopyRec_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by a copy of the Rec of the outer trigger, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 3, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l6', 'd1 TI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l7', 'd1 EI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l8', 'd1 EI after R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l9', 'd1 EAI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 EBI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l17', 'd1 TI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l18', 'd1 EI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l19', 'd1 EI after R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l20', 'd1 EAI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,arch1,tax,trg|20000,arch2,,trg|20001,arch2,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_Tab_CopyRec_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by a copy of the Rec of the outer trigger, inserted from the extension's OnInsert through a procedure of another table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 3, false);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 EBI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l5', 'd1 TI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l6', 'd1 EI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l7', 'd1 EI after R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l8', 'd1 EAI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l9', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l10', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l12', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l13', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd1 EBI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l15', 'd1 TI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l16', 'd1 EI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l17', 'd1 EI after R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l18', 'd1 EAI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l19', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l20', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,arch1,tax,trg|20000,arch2,,trg|20001,arch2,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 2, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_CuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 3, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 4, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Tab_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of another table, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 5, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Ext_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 6, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Trigger_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through no procedure (the statement stands in the trigger), with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 7, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_Cu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through one codeunit procedure, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 8, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopTransfer_EI_ExtCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by TransferFields without Init in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, true);
        Restore.Restore(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,trg');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure FreshInitTransfer_EI_ExtCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields on a new local variable per row, inner record by Init and Validate of each field, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 1, true);
        Restore.Restore(4);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l6', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l18', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_InitAssign_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and assignments, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 2, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EI_ExtCuTabCu_CopyRec_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by a copy of the Rec of the outer trigger, inserted from the extension's OnInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EI', 1, 3, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 EBI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l6', 'd1 TI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l7', 'd1 EI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l8', 'd1 EI after R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l9', 'd1 EAI R=10001,arch1,tax,trg X=10001,arch1,tax,trg');
        Observer.Expect('l10', 'd0 EI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l13', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 EBI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l17', 'd1 TI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l18', 'd1 EI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l19', 'd1 EI after R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l20', 'd1 EAI R=20001,arch2,tax,trg X=20001,arch2,tax,trg');
        Observer.Expect('l21', 'd0 EI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l22', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,arch1,tax,trg|20000,arch2,,trg|20001,arch2,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_TI_TabCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the table's OnInsert through a procedure of the table, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('TI', 1, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l5', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 TI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd0 TI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l17', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 TI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd0 TI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EBI_ExtCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnBeforeInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EBI', 1, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd1 Handle R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l4', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l5', 'd1 EBI after R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l6', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l7', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l8', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l9', 'd0 EBI after R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l10', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l11', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l12', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd1 Handle R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l16', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l17', 'd1 EBI after R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l18', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l19', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l20', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l21', 'd0 EBI after R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l22', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l23', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l24', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    [Test]
    procedure LoopInitTransfer_EAI_ExtCuTabCu_InitValidate_LockTable_XRecIsOwnBuffer()
    // CLAIM: outer record filled by Init and TransferFields in a loop on one variable, inner record by Init and Validate of each field, inserted from the extension's OnAfterInsert through a procedure of the table extension, a codeunit, a procedure of another table and a codeunit, with LockTable on Rec in the OnInsert of the table: in every insert trigger xRec is the buffer of the trigger's own record at its Insert(true) call; in the OnValidate of From Inner xRec is the inner record as it was before the Validate; the codeunit that gets Rec by var and xRec by value from the outer trigger reads the same two records as that trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Setup.Set('EAI', 1, 1, true);
        Restore.Restore(1);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'd0 EBI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l2', 'd0 TI R=10000,arch1,, X=10000,arch1,,');
        Observer.Expect('l3', 'd0 EI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l4', 'd0 EAI R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l5', 'd1 Handle R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l6', 'd1 Validate B R=10001,,tax, X=10001,,,');
        Observer.Expect('l7', 'd1 EBI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l8', 'd1 TI R=10001,,tax, X=10001,,tax,');
        Observer.Expect('l9', 'd1 EI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l10', 'd1 EAI R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l11', 'd1 EAI after R=10001,,tax,trg X=10001,,tax,');
        Observer.Expect('l12', 'd0 EAI after R=10000,arch1,,trg X=10000,arch1,,');
        Observer.Expect('l13', 'd0 EBI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l14', 'd0 TI R=20000,arch2,, X=20000,arch2,,');
        Observer.Expect('l15', 'd0 EI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l16', 'd0 EAI R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l17', 'd1 Handle R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('l18', 'd1 Validate B R=20001,,tax, X=20001,,,');
        Observer.Expect('l19', 'd1 EBI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l20', 'd1 TI R=20001,,tax, X=20001,,tax,');
        Observer.Expect('l21', 'd1 EI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l22', 'd1 EAI R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l23', 'd1 EAI after R=20001,,tax,trg X=20001,,tax,');
        Observer.Expect('l24', 'd0 EAI after R=20000,arch2,,trg X=20000,arch2,,');
        Observer.Expect('stored', '10000,arch1,,trg|10001,,tax,trg|20000,arch2,,trg|20001,,tax,trg');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        L: Record "LT XAR Line";
        Arch: Record "LT XAR Archive";
        Tax: Record "LT XAR Tax";
    begin
        L.DeleteAll(false);
        Arch.DeleteAll(false);
        Tax.DeleteAll(false);
        AddArchive(10000, 'arch1');
        AddArchive(20000, 'arch2');
        Setup.Set('', 0, 0, false);
        Log.Reset();
    end;

    local procedure AddArchive(LineNo: Integer; Value: Text[30])
    var
        Arch: Record "LT XAR Archive";
    begin
        Arch."Line No." := LineNo;
        Arch."From Archive" := Value;
        Arch.Insert(false);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        L: Record "LT XAR Line";
        Stored: Text;
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        if L.FindSet() then
            repeat
                if Stored <> '' then
                    Stored += '|';
                Stored += Log.Show(L);
            until L.Next() = 0;
        Observer.Observe('stored', Stored);
    end;
}
