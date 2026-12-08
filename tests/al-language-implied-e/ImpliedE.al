// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app E of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: the form of corpus fixture Login E: `platform` and `application` 27.0.0.0, System Application + one corpus app (A).
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62765 "IA E Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPing', '', false, false)]
    local procedure OnPing(var Log: Text)
    begin
        Log += 'E;';
    end;
}

codeunit 62766 "IA E Use"
{
    procedure UseBase(): Text
    var
        CompanyInformation: Record "Company Information";
    begin
        exit(Format(CompanyInformation.TableCaption()));
    end;
}

// Subscribers of al-runner issue 10149 (order of one event's subscribers against Base Application's own subscriber):
//   Item Tracking Doc. Management.OnAfterTableSignFactor (Base Application's Asm. Item Tracking Mgt. sets Sign
//   to -1 for Posted Assembly Line), the
//   OnAfterInsertEvent of table Warehouse Employee (Base Application's WhseEmplLocationBuffer clears its filter text), and
//   the event OnPong of fixture A. Each subscriber appends its key to the filter text of the SingleInstance codeunit
//   WhseEmplLocationBuffer (Base Application) or to the Log parameter, so the test reads the order.

codeunit 62768 "IA E Order Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Doc. Management", 'OnAfterTableSignFactor', '', false, false)]
    local procedure OnAfterTableSignFactor(TableNo: Integer; var Sign: Integer)
    var
        Buffer: Codeunit WhseEmplLocationBuffer;
    begin
        Buffer.SetWarehouseEmployeeLocationFilter(Buffer.GetWarehouseEmployeeLocationFilter() + 'E=' + Format(Sign) + ';');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Employee", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertWarehouseEmployee(var Rec: Record "Warehouse Employee"; RunTrigger: Boolean)
    var
        Buffer: Codeunit WhseEmplLocationBuffer;
    begin
        Buffer.SetWarehouseEmployeeLocationFilter(Buffer.GetWarehouseEmployeeLocationFilter() + 'E;');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPong', '', false, false)]
    local procedure OnPong(var Log: Text)
    begin
        Log += 'E;';
    end;
}
