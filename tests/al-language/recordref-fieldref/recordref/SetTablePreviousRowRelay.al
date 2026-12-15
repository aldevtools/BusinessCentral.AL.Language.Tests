// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the publisher carries a var RecordRef from the table procedure to the subscriber.

codeunit 69854 "REC SetTable Relay"
{
    procedure ReadThroughEvent(Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    begin
        OnReadReference(Ref, ObservedId, Observed, ObservedView, ObservedAmount, ObservedToken);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    begin
    end;
}
