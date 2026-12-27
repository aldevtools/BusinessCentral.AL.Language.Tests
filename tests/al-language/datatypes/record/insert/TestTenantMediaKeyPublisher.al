// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: isolate custom publishers and trigger events from the media reader.
table 68572 "REC Key Publisher"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Entry; Integer) { }
        field(2; Note; Integer) { }
    }
    keys { key(PK; Entry) { Clustered = true; } }

    procedure RaiseExplicitGuid()
    begin
        OnExplicitGuid(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnExplicitGuid(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseSubscriberHelper()
    begin
        OnSubscriberHelper(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSubscriberHelper(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseBusiness()
    begin
        OnBusiness(Rec);
    end;

    [BusinessEvent(false)]
    local procedure OnBusiness(var Source: Record "REC Key Publisher")
    begin
    end;

    procedure RaiseSkipFlags()
    begin
        OnSkipFlags(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSkipFlags(var Source: Record "REC Key Publisher")
    begin
    end;
}
