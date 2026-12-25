// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 89103 "OVM Cell WP"
{
    [BusinessEvent(false)]
    procedure B1(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure E1(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure E2(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure E3(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure SM(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure AM(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure SMM(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;

}
