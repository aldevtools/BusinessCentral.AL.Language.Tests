// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the subscriber must call SetTable with the same typed Record to observe the copy.

codeunit 69856 "REC SetTable Reader"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC SetTable Relay", 'OnReadReference', '', false, false)]
    local procedure ReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    var
        CopyRow: Record "REC SetTable Previous Row";
    begin
        Ref.SetTable(CopyRow);
        ObservedId := CopyRow.Id;
        Observed := CopyRow.Marker;
        ObservedAmount := CopyRow.Amount;
        if CopyRow.Tag <> '' then
            ObservedToken := CopyRow.Tag
        else
            ObservedToken := CopyRow.Token;
        ObservedView := CopyRow.GetView(false);
    end;
}
