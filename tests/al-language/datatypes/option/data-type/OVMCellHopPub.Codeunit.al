// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 89121 "OVM Cell Hop Pub"
{
    [IntegrationEvent(false, false)]
    procedure PlainEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure BusinessEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [InternalEvent(false)]
    procedure InternalEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure SenderEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure IsolatedEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure SecondEvent(var Value: Option First,Second,Third; var Other: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;
}
