// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-recordlevellocking-method
// Scope: in-scope
// Fixtures used: tables 72200-72201, codeunit 72209 (P92Objects.al), Probe Observer
// Probe: written against BC 29 (draft, measured later by the lead).
// Facts: RecordRef.RecordLevelLocking, ReadConsistency, SecurityFiltering get and set (RecordRef and Record side by side)
// BC versions: 29 (27 and 28 by CI)

codeunit 56672 "LT P92 Locking ReadConsistency"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadConsistency_Tables()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
    begin
        RecRef.Open(72200);
        Observer.Observe('item', Format(RecRef.ReadConsistency()));
        Observer.Observe('item_record', Format(Item.ReadConsistency()));
        RecRef.Close();
        RecRef.Open(72200, true);
        Observer.Observe('item_temp', Format(RecRef.ReadConsistency()));
        RecRef.Close();
        Observer.Expect('item', 'No');
        Observer.Expect('item_record', 'No');
        Observer.Expect('item_temp', 'No');
        Observer.Verify();
    end;
}
