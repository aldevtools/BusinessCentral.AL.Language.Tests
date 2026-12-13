// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-enumvaluecount-method
// Scope: in-scope. FieldRef members on a FieldRef that holds no field, the halves FieldRefUnassignedFilters.al does not have:
//   EnumValueCount never assigned and after Clear; SetFilter(''), SetRange with an Integer and GetRangeMax after Clear.
// Fixtures used: Probe Observer (codeunit 69160); own objects table 82991 "FRE Row", codeunit 82991 "FieldRef Unassigned Enum"
// local object: the control counts the members of the table's Option field, so that field's definition is what it checks.
// Probe: from al-runner issues 8255 (EnumValueCount on an unassigned FieldRef) and 7964 (SetFilter('') on one). A FieldRef
//   that was never assigned and one cleared by Clear cannot be told apart by a runtime that does not keep the difference,
//   so each member is measured in both states.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - EnumValueCount on a FieldRef never assigned, and EnumValueCount, SetFilter(''), SetRange(5) and GetRangeMax on one after
//     Clear, raise 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.' with code NotInitialized.
//   - Control: EnumValueCount of an assigned FieldRef to an Option field with three members is 3.
// BC versions: 27, 28, 29 by CI
table 82991 "FRE Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B,C; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82991 "FieldRef Unassigned Enum"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Res: Text;
        NotInitializedTxt: Label 'Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.', Locked = true;

    [TryFunction]
    local procedure TryMember(var FRef: FieldRef; Member: Text)
    begin
        Res := '';
        case Member of
            'enumvaluecount':
                Res := Format(FRef.EnumValueCount());
            'setfilter_empty':
                FRef.SetFilter('');
            'setrange_int':
                FRef.SetRange(5);
            'getrangemax':
                Res := Format(FRef.GetRangeMax());
        end;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; var FRef: FieldRef; Member: Text)
    begin
        ClearLastError();
        if TryMember(FRef, Member) then
            Observer.Observe(Member, 'ok:' + Res)
        else
            Observer.ObserveError(Member);
    end;

    [Test]
    procedure NeverAssigned_EnumValueCount()
    var
        Observer: Codeunit "Probe Observer";
        FRef: FieldRef;
    begin
        Run(Observer, FRef, 'enumvaluecount');
        Observer.Expect('enumvaluecount|text', NotInitializedTxt);
        Observer.Expect('enumvaluecount|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Cleared_EnumValueCount_EmptyFilter_IntegerRange_RangeMax()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        RecRef.Open(Database::"FRE Row", true);
        FRef := RecRef.Field(2);
        Clear(FRef);
        Run(Observer, FRef, 'enumvaluecount');
        Run(Observer, FRef, 'setfilter_empty');
        Run(Observer, FRef, 'setrange_int');
        Run(Observer, FRef, 'getrangemax');
        Observer.Expect('enumvaluecount|text', NotInitializedTxt);
        Observer.Expect('enumvaluecount|code', 'NotInitialized');
        Observer.Expect('setfilter_empty|text', NotInitializedTxt);
        Observer.Expect('setfilter_empty|code', 'NotInitialized');
        Observer.Expect('setrange_int|text', NotInitializedTxt);
        Observer.Expect('setrange_int|code', 'NotInitialized');
        Observer.Expect('getrangemax|text', NotInitializedTxt);
        Observer.Expect('getrangemax|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Assigned_EnumValueCount_Control()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        RecRef.Open(Database::"FRE Row", true);
        FRef := RecRef.Field(2);
        Run(Observer, FRef, 'enumvaluecount');
        Observer.Expect('enumvaluecount', 'ok:3');
        Observer.Verify();
    end;
}
