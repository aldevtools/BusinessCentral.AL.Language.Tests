// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: the empty Media field supplies the ID to the subscriber.
table 68536 "REC Empty Media Source"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Integer) { }
        field(2; Picture; Media) { }
        field(4; Pictures; MediaSet) { }
        field(3; Checked; Boolean) { }
    }

    keys
    {
        key(PK; Entry) { Clustered = true; }
    }

    [IntegrationEvent(false, false)]
    local procedure OnReadPicture(var Source: Record "REC Empty Media Source")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCheckPicture(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure CheckPicture(var Seen: Boolean)
    begin
        OnCheckPicture(Rec, Seen);
    end;

    procedure AutoWrite()
    begin
        OnAutoWrite(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAutoWrite(var Source: Record "REC Empty Media Source")
    begin
    end;

    procedure CheckAbsent(var Seen: Boolean)
    begin
        OnCheckAbsent(Rec, Seen);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCheckAbsent(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure SingleRead(var Seen: Boolean)
    begin
        OnSingleRead(Rec, Seen);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSingleRead(var Source: Record "REC Empty Media Source"; var Seen: Boolean)
    begin
    end;

    procedure ReadPicture()
    begin
        OnReadPicture(Rec);
    end;
}
