// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the table's field trigger and its by-value Rec and xRec arguments are the behavior under test.

table 69853 "REC SetTable Previous Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Marker; Integer)
        {
            trigger OnValidate()
            begin
                VerifyPrevious(Rec, xRec);
            end;
        }
        field(3; "Group Code"; Code[10]) { }
        field(4; "Batch Code"; Code[10]) { }
        field(5; Amount; Decimal)
        {
            trigger OnValidate()
            begin
                VerifyCurrent(Rec, xRec);
            end;
        }
    }

    keys
    {
        key(PK; Id, "Group Code", "Batch Code") { Clustered = true; }
    }

    local procedure VerifyPrevious(Current: Record "REC SetTable Previous Row"; Previous: Record "REC SetTable Previous Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        Fresh: Record "REC SetTable Previous Row";
    begin
        if Current.Marker = Previous.Marker then
            Error('Expected validation to change the value.');
        if Previous.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value previous row must have a fresh view.');
        Ref.GetTable(Previous);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount);
        if (ObservedId <> Previous.Id) or (Observed <> Previous.Marker) then
            Error('Expected the transferred record to preserve the previous field values.');
        if ObservedView <> Previous.GetView(false) then
            Error('Expected the transferred record to preserve its view. Actual %1, expected %2.', ObservedView, Previous.GetView(false));
    end;

    local procedure VerifyCurrent(Current: Record "REC SetTable Previous Row"; Previous: Record "REC SetTable Previous Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        ObservedMarker: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        Fresh: Record "REC SetTable Previous Row";
    begin
        if Current.Amount = Previous.Amount then
            Error('Expected validation to change the value.');
        if Current.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value current row must have a fresh view.');
        Ref.GetTable(Current);
        Relay.ReadThroughEvent(Ref, ObservedId, ObservedMarker, ObservedView, ObservedAmount);
        if (ObservedId <> Current.Id) or (ObservedAmount <> Current.Amount) then
            Error('Expected SetTable to preserve the validated amount and current key.');
        if ObservedView <> Fresh.GetView(false) then
            Error('Expected SetTable to preserve the current copy''s fresh view.');
    end;
}
