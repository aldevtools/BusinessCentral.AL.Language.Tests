// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecNestedValidateObjects.al (76934-76944)
// Probe (al-runner issues 10948 and 6924): what xRec holds in the insert triggers when
//   (a) a subscriber of an integration event raised by the table's OnInsert calls one record method on the var Rec (none, FieldNo,
//       FieldName, FieldCaption, TableCaption, TableName, IsTemporary, RecordId, HasFilter, GetPosition), also with Rec.Validate
//       in the extension's OnInsert (none, FieldNo, FieldCaption); and
//   (b) a field Validate on one row runs Insert(true) of another row of the same table on a local variable, from ten hosts, with
//       the outer row stored or not.
// Each log line is a tag, Rec and xRec as K/Val/Qty. Tags: EB, E, EA = the extension's OnBeforeInsert, OnInsert, OnAfterInsert;
//   T, T after = the table's OnInsert before and after its event; S = the subscriber; V.Val = the OnValidate of Val; FV = the
//   OnValidate of Qty; XBV, XAV = the extension's OnBeforeValidate and OnAfterValidate of Qty; XFV = the extension's own field.
// Facts: (a) xRec = Rec = the buffer at the Insert(true) call in every trigger, whichever of these methods ran. (b) the triggers of
//   the nested insert see Rec = xRec = the inner buffer, and the outer Validate's Rec and xRec are unchanged after it.
// Not measured: record methods other than those above; a nested Modify or Delete under a field Validate; a nested Insert(false);
//   a temporary record or the Validate's own Rec as the inserted variable; BC 27 and 29 until the pull request's CI run.
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 76942 "LT XNV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XNV Log";
        Setup: Codeunit "LT XNV Setup";

    local procedure Start()
    var
        Row: Record "LT XNV Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.K := 'OUT';
        Row.Val := 'stored';
        Row.Insert();
        Log.Reset();
        Setup.Reset();
    end;

    local procedure Touch(Mode: Integer; InExt: Boolean)
    var
        Row: Record "LT XNV Row";
    begin
        Start();
        Setup.SetTouch(Mode, InExt);
        Row.Init();
        Row.K := 'NEW';
        Row.Val := 'buf';
        Row.Qty := 5;
        Row.Insert(true);
    end;

    local procedure NestStored(Host: Text)
    var
        Row: Record "LT XNV Row";
    begin
        Start();
        Row.Get('OUT');
        Setup.Arm(Host);
        Row.Validate(Qty, 7);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    // CLAIM: after a subscriber calls no record method on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure NoMethodOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(0, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l4', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls FieldNo on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure FieldNoOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(1, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S FieldNo=3');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls FieldName on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure FieldNameOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(2, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S FieldName=Qty');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls FieldCaption on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure FieldCaptionOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(3, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S FieldCaption=Quantity Caption');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls TableCaption on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure TableCaptionOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(4, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S TableCaption=LT XNV Row');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls TableName on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure TableNameOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(5, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S TableName=LT XNV Row');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls IsTemporary on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure IsTemporaryOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(6, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S IsTemporary=No');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls RecordId on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure RecordIdOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(7, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S RecordId=LT XNV Row: NEW');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls HasFilter on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure HasFilterOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(8, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S HasFilter=No');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls GetPosition on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every insert trigger.
    [Test]
    procedure GetPositionOnRec_InsertTriggerXRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(9, false);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S GetPosition=Field1=0(NEW)');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls no record method on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every later insert trigger and in the field OnValidate that the extension's OnInsert runs.
    [Test]
    procedure NoMethodOnRec_ValidateInExtOnInsert_XRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(0, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l4', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'V.Val R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls FieldNo on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every later insert trigger and in the field OnValidate that the extension's OnInsert runs.
    [Test]
    procedure FieldNoOnRec_ValidateInExtOnInsert_XRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(1, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S FieldNo=3');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'V.Val R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l7', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: after a subscriber calls FieldCaption on the var Rec during OnInsert, xRec = Rec = the buffer at the Insert(true) call in every later insert trigger and in the field OnValidate that the extension's OnInsert runs.
    [Test]
    procedure FieldCaptionOnRec_ValidateInExtOnInsert_XRecIsBufferAtCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Touch(3, true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'EB R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l2', 'T R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l3', 'S FieldCaption=Quantity Caption');
        Observer.Expect('l4', 'T after R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l5', 'E R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l6', 'V.Val R=NEW/buf/5 X=NEW/buf/5');
        Observer.Expect('l7', 'EA R=NEW/buf/5 X=NEW/buf/5');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the statement is in the table's field OnValidate), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromTableValidate_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('DIR');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the OnValidate calls a codeunit procedure that inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromCodeunit_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('CU');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the OnValidate calls a table procedure unqualified), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromTableProc_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('TAB');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the OnValidate calls a table procedure on Rec), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromTableProcOnRec_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('TABREC');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (a subscriber calls an extension procedure on the var Rec), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromExtProc_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('EXT');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (an integration event subscriber inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromSubscriber_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('SUB');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (subscriber, extension procedure, codeunit, second table, codeunit), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromProcedureChain_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('CHAIN');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the extension's OnBeforeValidate of the base field inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromExtOnBeforeValidate_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('XBV');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'XBV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'XBV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l7', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l8', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the extension's OnAfterValidate of the base field inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromExtOnAfterValidate_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NestStored('XAV');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'FV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l2', 'FV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l3', 'XAV R=OUT/stored/7 X=OUT/stored/0');
        Observer.Expect('l4', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l7', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l8', 'XAV after R=OUT/stored/7 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of a stored row (the OnValidate of the extension's own field inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromExtFieldValidate_StoredOuter_InnerXRecIsInnerBuffer()
    var
        Row: Record "LT XNV Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Row.Get('OUT');
        Setup.Arm('XFV');
        Row.Validate(XQty, 7);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'XFV R=OUT/stored/0 X=OUT/stored/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'XFV after R=OUT/stored/0 X=OUT/stored/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of an unstored row (the OnValidate calls a codeunit procedure that inserts), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromCodeunit_UnstoredOuter_InnerXRecIsInnerBuffer()
    var
        Row: Record "LT XNV Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Row.Init();
        Row.K := 'OUT2';
        Row.Val := 'obuf';
        Setup.Arm('CU');
        Row.Validate(Qty, 7);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT2/obuf/7 X=OUT2/obuf/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT2/obuf/7 X=OUT2/obuf/0');
        Observer.Verify();
    end;

    // CLAIM: under Validate of a field of an unstored row (subscriber, extension procedure, codeunit, second table, codeunit), xRec = Rec = the inner buffer in the four insert triggers of the nested Insert(true), and the outer trigger keeps its own Rec and xRec.
    [Test]
    procedure NestedInsertFromProcedureChain_UnstoredOuter_InnerXRecIsInnerBuffer()
    var
        Row: Record "LT XNV Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Row.Init();
        Row.K := 'OUT2';
        Row.Val := 'obuf';
        Setup.Arm('CHAIN');
        Row.Validate(Qty, 7);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'FV R=OUT2/obuf/7 X=OUT2/obuf/0');
        Observer.Expect('l2', 'EB R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l3', 'T R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l4', 'E R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l5', 'EA R=NEW/buf/0 X=NEW/buf/0');
        Observer.Expect('l6', 'FV after R=OUT2/obuf/7 X=OUT2/obuf/0');
        Observer.Verify();
    end;
}
