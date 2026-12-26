// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setfilter-method
// Scope: in-scope. FieldRef.SetFilter with a filter text on a FieldRef that holds no field: never assigned and after Clear.
//   Pinned already: SetFilter('A') and SetFilter('') in both states (datatypes/fieldref/setrange/LTFrUUnassignedFilters.Codeunit.al,
//   Unassigned_SetFilter_GetFilter_Range and Cleared_Filter_Members), SetFilter('') after Clear (FieldRefUnassignedEnumCount.al),
//   SetFilter('>%1', 1) never assigned (PnD05_UnassignedFieldRef.al, Unassigned_OtherMembers_B) and SetRange in both states.
//   New here are the texts of al-runner issue 7964: a range, an operator, and a placeholder with another value, in both states.
// Fixtures used: Probe Observer (codeunit 69160); own objects table 82998 "FRT Row", codeunit 82998 "FieldRef Unassigned FilterText"
// Probe: al-runner issue 7964 (does the filter text change what BC does for SetFilter on an unassigned FieldRef?).
// MEASURED in run 50664926318, the same on BC 27.5, 28.5 and 29.0, as predicted: each text, '1..5', '<>0' and '%1' with the value 5, raises
//   'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.' with code NotInitialized, never assigned and after Clear,
//   as SetFilter('') does after Clear (FieldRefUnassignedEnumCount.al). Control: the same three on an assigned FieldRef to an
//   Integer field give GetFilter '1..5', '<>0' and '5'.
// Cells (one test per state): NeverAssigned (three texts), Cleared (three texts), Assigned (control, three texts).
// BC versions: 27, 28, 29 by CI
table 82998 "FRT Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82998 "FieldRef Unassigned FilterText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        NotInitializedTxt: Label 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.', Locked = true;

    [TryFunction]
    local procedure TrySetFilter(var FRef: FieldRef; Text: Text)
    begin
        case Text of
            'range':
                FRef.SetFilter('1..5');
            'notzero':
                FRef.SetFilter('<>0');
            'placeholder':
                FRef.SetFilter('%1', 5);
        end;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; var FRef: FieldRef; Text: Text)
    begin
        ClearLastError();
        if TrySetFilter(FRef, Text) then
            Observer.Observe(Text, 'ok:' + FRef.GetFilter())
        else
            Observer.ObserveError(Text);
    end;

    local procedure ExpectNotInitialized(var Observer: Codeunit "Probe Observer"; Text: Text)
    begin
        Observer.Expect(Text + '|text', NotInitializedTxt);
        Observer.Expect(Text + '|code', 'NotInitialized');
    end;

    // CLAIM: on a FieldRef never assigned, SetFilter('1..5'), SetFilter('<>0') and SetFilter('%1', 5) each raise the NotInitialized
    // error (measured).
    [Test]
    procedure FieldRef_SetFilterText_NeverAssigned_RaisesNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        FRef: FieldRef;
    begin
        Run(Observer, FRef, 'range');
        Run(Observer, FRef, 'notzero');
        Run(Observer, FRef, 'placeholder');
        ExpectNotInitialized(Observer, 'range');
        ExpectNotInitialized(Observer, 'notzero');
        ExpectNotInitialized(Observer, 'placeholder');
        Observer.Verify();
    end;

    // CLAIM: on a FieldRef cleared by Clear after it held field Qty, the same three texts each raise the NotInitialized error
    // (measured).
    [Test]
    procedure FieldRef_SetFilterText_Cleared_RaisesNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        RecRef.Open(Database::"FRT Row");
        FRef := RecRef.Field(2);
        Clear(FRef);
        Run(Observer, FRef, 'range');
        Run(Observer, FRef, 'notzero');
        Run(Observer, FRef, 'placeholder');
        ExpectNotInitialized(Observer, 'range');
        ExpectNotInitialized(Observer, 'notzero');
        ExpectNotInitialized(Observer, 'placeholder');
        Observer.Verify();
    end;

    // CLAIM: control: on a FieldRef to the Integer field Qty, the same three texts set the filter: GetFilter reads 1..5, <>0 and 5
    // (measured).
    [Test]
    procedure FieldRef_SetFilterText_Assigned_SetsTheFilter()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        RecRef.Open(Database::"FRT Row");
        FRef := RecRef.Field(2);
        Run(Observer, FRef, 'range');
        Run(Observer, FRef, 'notzero');
        Run(Observer, FRef, 'placeholder');
        Observer.Expect('range', 'ok:1..5');
        Observer.Expect('notzero', 'ok:<>0');
        Observer.Expect('placeholder', 'ok:5');
        Observer.Verify();
    end;
}
