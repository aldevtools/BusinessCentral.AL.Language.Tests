// Probe: Evaluate/Format of enums and DateFormula, InitValue of a DateFormula, Clear, CopyFilter, TableFilter,
// Format(Record) with FlowFilter / unloaded Blob, arrays of Option, ClientType and ExecutionMode members.
codeunit 56990 "Probe Type Forms Ascending"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordRef_Ascending_AffectsFindOrder()
    var
        Row: Record "Probe Ty Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        RecRef.Open(Database::"Probe Ty Row");
        Observer.Observe('defaultAscending', Format(RecRef.Ascending()));
        RecRef.Ascending(false);
        RecRef.FindFirst();
        Observer.Observe('firstDescending', Format(RecRef.Field(1).Value));
        Observer.Observe('ascendingAfter', Format(RecRef.Ascending()));
        Observer.Expect('defaultAscending', 'Yes');
        Observer.Expect('firstDescending', '2');
        Observer.Expect('ascendingAfter', 'No');
        Observer.Verify();
    end;
}
