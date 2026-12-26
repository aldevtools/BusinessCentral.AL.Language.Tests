// al-runner issue 10591: a subscriber of the table's OnBeforeValidateEvent calls a table procedure that reads xRec, in a Validate
// from the test (B1) and in one that another field's OnValidate starts (B2). xRec holds the value before the Validate.
// Values measured on BC 28.5 only.
table 88004 "LT XBE Line"
{
    DataClassification = CustomerContent;
    InherentPermissions = RIMD;
    InherentEntitlements = RIMD;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Quantity; Decimal) { }
        field(3; "Seen xRec Quantity"; Decimal) { }
        field(4; "Unit Code"; Code[10])
        {
            trigger OnValidate()
            begin
                Validate(Quantity, 7);
            end;
        }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }

    procedure ReadXRec()
    begin
        "Seen xRec Quantity" := xRec.Quantity;
    end;
}

codeunit 88005 "LT XBE Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XBE Line", 'OnBeforeValidateEvent', Quantity, false, false)]
    local procedure OnBeforeValidateQuantity(var Rec: Record "LT XBE Line"; var xRec: Record "LT XBE Line"; CurrFieldNo: Integer)
    begin
        Rec.ReadXRec();
    end;
}
