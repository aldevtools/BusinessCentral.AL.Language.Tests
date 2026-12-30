// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method
// Scope: in-scope
// local object: tables 69145 "RRA Head", 69146 "RRA Child", codeunits 69147 "RRA Log", 69148 "RRA Export",
// 69149 "RRA Calls", reports 69149 "RRA Report" and 69151 "RRA Own Proc" (RraObjects.al)
//
// What SetAutoCalcFields of a Blob and of a FlowField does after the record is handed over. The source
// record filters Name<>first and stands on B. HasValue is true for stored Blob content with or without
// a calculation, so the Blob text shows whether the Blob was calculated.

codeunit 69151 "RRA AutoCalc Handoff Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Calls: Codeunit "RRA Calls";

    local procedure Check(Expected: Text; AutoSet: Integer; Path: Integer)
    begin
        Assert.AreEqual(Expected, Calls.Run(AutoSet, Path), 'record after the hand-over');
    end;

    local procedure Filtered(): Text
    begin
        exit('F=Name: <>first V=VERSION(1) SORTING(Field1) WHERE(Field2=1(<>first))');
    end;

    local procedure Bare(): Text
    begin
        exit('F= V=VERSION(1) SORTING(Field1)');
    end;

    // After a by-value hand-over FindFirst and Next calculate nothing.
    local procedure BareWalk(): Text
    begin
        exit(Bare() + ' first[A h=1/1 t=/ e=0 s=0] next[B h=1/1 t=/ e=0 s=0]');
    end;

    [Test]
    procedure SameVariableCalculatesBlobOnEveryFind()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 0);
    end;

    [Test]
    procedure ByValueWithoutAutoCalcFields()
    begin
        Check('[B h=1/1 t=/ e=0 s=0]' + BareWalk(), 0, 1);
    end;

    [Test]
    procedure ByValueKeepsBlobBufferAndDropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 1);
    end;

    [Test]
    procedure ByValueKeepsFlowFieldBufferAndDropsAutoCalc()
    begin
        Check('[B h=1/1 t=/ e=2 s=0]' + BareWalk(), 2, 1);
    end;

    [Test]
    procedure ByValueKeepsTwoBlobsAndTwoFlowFields()
    begin
        Check('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 1);
    end;

    [Test]
    procedure ThreeByValueHopsKeepTheBuffer()
    begin
        Check('[B h=1/1 t=note B/ e=2 s=0]' + BareWalk(), 3, 2);
    end;

    [Test]
    procedure VariantSetTableCalculatesBlob()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 3);
    end;

    [Test]
    procedure VariantSetTableCalculatesFlowField()
    begin
        Check('[B h=1/1 t=/ e=2 s=0]' + Filtered() + ' first[B h=1/1 t=/ e=2 s=0] next[C h=1/1 t=/ e=3 s=0]', 2, 3);
    end;

    [Test]
    procedure VariantSetTableCalculatesBlobAndFlowField()
    begin
        Check('[B h=1/1 t=note B/ e=2 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=2 s=0] next[C h=1/1 t=note C/ e=3 s=0]', 3, 3);
    end;

    [Test]
    procedure VariantAfterThreeByValueHopsHasNoAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=2 s=0]' + BareWalk(), 3, 4);
    end;

    [Test]
    procedure RecordRefOfAVariantKeepsFiltersAndAutoCalc()
    begin
        Check('[B h=1 e=2]' + Filtered() + ' first[B h=1 e=2] next[C h=1 e=3]', 4, 5);
    end;

    [Test]
    procedure VarRecordGetTableSetTableCalculatesBlob()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 6);
    end;

    [Test]
    procedure AssignmentDropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 7);
    end;

    [Test]
    procedure CopyKeepsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 8);
    end;

    [Test]
    procedure ReportDataItemWithoutAutoCalcFields()
    begin
        Check('direct[B h=1/1 t=/ e=0 s=0]' + BareWalk() + ' var[B h=1/1 t=/ e=0 s=0]' + Filtered() +
          ' first[B h=1/1 t=/ e=0 s=0] next[C h=1/1 t=/ e=0 s=0]', 0, 9);
    end;

    [Test]
    procedure ReportDataItemHandsOverBlobAutoCalc()
    begin
        Check('direct[B h=1/1 t=note B/ e=0 s=0]' + BareWalk() + ' var[B h=1/1 t=note B/ e=0 s=0]' + Filtered() +
          ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 9);
    end;

    [Test]
    procedure ReportDataItemHandsOverFlowFieldAutoCalc()
    begin
        Check('direct[B h=1/1 t=/ e=2 s=0]' + BareWalk() + ' var[B h=1/1 t=/ e=2 s=0]' + Filtered() +
          ' first[B h=1/1 t=/ e=2 s=0] next[C h=1/1 t=/ e=3 s=0]', 2, 9);
    end;

    [Test]
    procedure ByValueDropsCallerKeyAndDirection()
    begin
        Check('[C h=1/1 t=note C/ e=0 s=0]' + BareWalk(), 1, 10);
    end;

    [Test]
    procedure VariantSetTableKeepsCallerKeyAndDirection()
    begin
        Check('[C h=1/1 t=note C/ e=0 s=0]F=Name: <>first V=VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field2=1(<>first))' +
          ' first[C h=1/1 t=note C/ e=0 s=0] next[B h=1/1 t=note B/ e=0 s=0]', 1, 11);
    end;

    [Test]
    procedure ByValueCopyKeepsUnsavedBlobUntilFind()
    begin
        Check('[B h=1/1 t=unsaved/ e=0 s=0]' + BareWalk(), 1, 12);
    end;

    [Test]
    procedure VariantSetTableKeepsUnsavedBlobUntilFind()
    begin
        Check('[B h=1/1 t=unsaved/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 13);
    end;

    [Test]
    procedure ByValueDropsMarkedOnly()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 14);
    end;

    [Test]
    procedure RecordFromAVariantDropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 15);
    end;

    [Test]
    procedure GetTableSetTableAfterByValueHopHasNoAutoCalc()
    begin
        Check('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 16);
    end;

    [Test]
    procedure SetTableReplacesTargetAutoCalcWithNone()
    begin
        Check('[B h=1/1 t=/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=/ e=0 s=0] next[C h=1/1 t=/ e=0 s=0]', 0, 17);
    end;

    [Test]
    procedure SetTableReplacesTargetAutoCalcWithSourceBlob()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + Filtered() + ' first[B h=1/1 t=note B/ e=0 s=0] next[C h=1/1 t=note C/ e=0 s=0]', 1, 17);
    end;

    [Test]
    procedure TemporaryRecordByValueAfterAutoCalcNone()
    begin
        Check('[B h=0/0 t=/ e=2 s=20]' + BareWalk(), 0, 18);
    end;

    [Test]
    procedure TemporaryRecordByValueDropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 18);
    end;

    // The report's own procedure takes the record by value (report 69151 "RRA Own Proc").

    local procedure CheckOwn(Expected: Text; AutoSet: Integer; State: Integer)
    begin
        Assert.AreEqual(Expected, Calls.OwnProc(AutoSet, State), 'record in the report procedure');
    end;

    [Test]
    procedure ReportProcedureDropsBlobAutoCalc()
    begin
        CheckOwn('[A h=1/1 t=note A/ e=0 s=0]' + BareWalk(), 1, 0);
    end;

    [Test]
    procedure ReportProcedureDropsBlobAutoCalcAndFilter()
    begin
        CheckOwn('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 2);
    end;

    [Test]
    procedure ReportProcedureDropsBlobAutoCalcFilterAndMarks()
    begin
        CheckOwn('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 3);
    end;

    [Test]
    procedure ReportProcedureDropsFlowFieldAutoCalc()
    begin
        CheckOwn('[A h=1/1 t=/ e=1 s=0]' + BareWalk(), 2, 0);
    end;

    [Test]
    procedure ReportProcedureDropsFlowFieldAutoCalcAndFilter()
    begin
        CheckOwn('[B h=1/1 t=/ e=2 s=0]' + BareWalk(), 2, 2);
    end;

    [Test]
    procedure ReportProcedureDropsFlowFieldAutoCalcFilterAndMarks()
    begin
        CheckOwn('[B h=1/1 t=/ e=2 s=0]' + BareWalk(), 2, 3);
    end;

    [Test]
    procedure ReportProcedureDropsAllAutoCalc()
    begin
        CheckOwn('[A h=1/1 t=note A/two A e=1 s=10]' + BareWalk(), 4, 0);
    end;

    [Test]
    procedure ReportProcedureDropsAllAutoCalcAndFilter()
    begin
        CheckOwn('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 2);
    end;

    [Test]
    procedure ReportProcedureDropsAllAutoCalcFilterAndMarks()
    begin
        CheckOwn('[B h=1/1 t=note B/two B e=2 s=20]' + BareWalk(), 4, 3);
    end;

    // A temporary caller with marks, MarkedOnly and a descending field.

    local procedure CheckTemporaryMarked(Expected: Text; AutoSet: Integer)
    begin
        Assert.AreEqual(Expected, Calls.TemporaryMarkedByValue(AutoSet), 'temporary record handed over by value');
    end;

    [Test]
    procedure TemporaryMarkedByValueKeepsBlobOnly()
    begin
        CheckTemporaryMarked('[C h=1/1 t=note C/ e=0 s=0]' + BareWalk(), 1);
    end;

    [Test]
    procedure TemporaryMarkedByValueKeepsFlowFieldOnly()
    begin
        CheckTemporaryMarked('[C h=1/1 t=/ e=3 s=0]' + BareWalk(), 2);
    end;

    [Test]
    procedure TemporaryMarkedByValueKeepsAllFields()
    begin
        CheckTemporaryMarked('[C h=1/1 t=note C/two C e=3 s=30]' + BareWalk(), 4);
    end;

    // RecordRef.SetTable with a temporary record as source, target or both.

    local procedure CheckSetTable(Expected: Text; Side: Integer; AutoSet: Integer; OwnAutoCalc: Boolean)
    begin
        Assert.AreEqual(Expected, Calls.SetTableTemporary(Side, AutoSet, OwnAutoCalc), 'target of SetTable');
    end;

    // What the three source/target shapes give, one per source SetAutoCalcFields.
    local procedure BlobWalk(): Text
    begin
        exit('[A h=1/1 t=note A/ e=0 s=0]' + Bare() + ' first[A h=1/1 t=note A/ e=0 s=0] next[B h=1/1 t=note B/ e=0 s=0]');
    end;

    local procedure FlowFieldWalk(): Text
    begin
        exit('[A h=1/1 t=/ e=1 s=0]' + Bare() + ' first[A h=1/1 t=/ e=1 s=0] next[B h=1/1 t=/ e=2 s=0]');
    end;

    local procedure AllFieldsWalk(): Text
    begin
        exit('[A h=1/1 t=note A/two A e=1 s=10]' + Bare() + ' first[A h=1/1 t=note A/two A e=1 s=10] next[B h=1/1 t=note B/two B e=2 s=20]');
    end;

    [Test]
    procedure SetTableTemporarySourceCarriesBlobAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 1, 1, false);
    end;

    [Test]
    procedure SetTableTemporarySourceBlobReplacesTargetAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 1, 1, true);
    end;

    [Test]
    procedure SetTableTemporarySourceCarriesFlowFieldAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 1, 2, false);
    end;

    [Test]
    procedure SetTableTemporarySourceFlowFieldReplacesTargetAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 1, 2, true);
    end;

    [Test]
    procedure SetTableTemporarySourceCarriesAllAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 1, 4, false);
    end;

    [Test]
    procedure SetTableTemporarySourceAllFieldsReplaceTargetAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 1, 4, true);
    end;

    [Test]
    procedure SetTableTemporaryTargetTakesBlobAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 2, 1, false);
    end;

    [Test]
    procedure SetTableTemporaryTargetBlobReplacesItsAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 2, 1, true);
    end;

    [Test]
    procedure SetTableTemporaryTargetTakesFlowFieldAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 2, 2, false);
    end;

    [Test]
    procedure SetTableTemporaryTargetFlowFieldReplacesItsAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 2, 2, true);
    end;

    [Test]
    procedure SetTableTemporaryTargetTakesAllAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 2, 4, false);
    end;

    [Test]
    procedure SetTableTemporaryTargetAllFieldsReplaceItsAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 2, 4, true);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesCarryBlobAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 3, 1, false);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesBlobReplacesTargetAutoCalc()
    begin
        CheckSetTable(BlobWalk(), 3, 1, true);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesCarryFlowFieldAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 3, 2, false);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesFlowFieldReplacesTargetAutoCalc()
    begin
        CheckSetTable(FlowFieldWalk(), 3, 2, true);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesCarryAllAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 3, 4, false);
    end;

    [Test]
    procedure SetTableTemporaryBothSidesAllFieldsReplaceTargetAutoCalc()
    begin
        CheckSetTable(AllFieldsWalk(), 3, 4, true);
    end;

    // RecordRef.SetTable(Target, true) between two temporary records.

    [Test]
    procedure SetTableShareTableDropsSourceAutoCalc()
    begin
        Assert.AreEqual('[A h=1/1 t=note A/ e=0 s=0]' + BareWalk(), Calls.SetTableShared(1, false), 'target of SetTable');
    end;

    [Test]
    procedure SetTableShareTableDropsTargetAutoCalc()
    begin
        Assert.AreEqual('[A h=1/1 t=/ e=0 s=0]' + BareWalk(), Calls.SetTableShared(0, true), 'target of SetTable');
    end;

    [Test]
    procedure SetTableShareTableDropsBothAutoCalcs()
    begin
        Assert.AreEqual('[A h=1/1 t=/ e=1 s=0]' + BareWalk(), Calls.SetTableShared(2, true), 'target of SetTable');
    end;

    // A temporary caller by value.

    [Test]
    procedure TemporaryMarkedByValueWithoutMarkedOnlyKeepsBuffer()
    begin
        Assert.AreEqual('[A h=1/1 t=/ e=1 s=0]' + BareWalk(), Calls.TemporaryByValue(2, 1), 'temporary record handed over by value');
    end;

    [Test]
    procedure TemporarySetLoadFieldsByValueKeepsBuffer()
    begin
        Assert.AreEqual('[A h=1/1 t=note A/ e=0 s=0]' + BareWalk(), Calls.TemporaryByValue(1, 2), 'temporary record handed over by value');
    end;

    // A caller that filters in another filter group, and the report's own procedure.

    [Test]
    procedure ByValueUnderFilterGroup2DropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 19);
    end;

    [Test]
    procedure ByValueUnderFilterGroup10DropsAutoCalc()
    begin
        Check('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 20);
    end;

    [Test]
    procedure ReportProcedureDropsBlobAutoCalcAndGroup3Filter()
    begin
        CheckOwn('[B h=1/1 t=note B/ e=0 s=0]' + BareWalk(), 1, 1);
    end;
}
