// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app H4 of the implied Application dependency probe (al-runner issues 10121 and 10149, review matrix of al-runner PR 10138).
// Role: declares System Application, Base Application and A, no `application`; its id is below Base Application's id
// Read by tests/al-language-implied-app/ImpliedAppTests.al: the order of the subscribers of one event across the apps
//   (Subscribers_BaseApp*_Order, Subscribers_CorpusAppEvent_Order). Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62830 "IA H4 Order Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Doc. Management", 'OnAfterTableSignFactor', '', false, false)]
    local procedure OnAfterTableSignFactor(TableNo: Integer; var Sign: Integer)
    var
        Buffer: Codeunit WhseEmplLocationBuffer;
    begin
        Buffer.SetWarehouseEmployeeLocationFilter(Buffer.GetWarehouseEmployeeLocationFilter() + 'H4=' + Format(Sign) + ';');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Employee", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertWarehouseEmployee(var Rec: Record "Warehouse Employee"; RunTrigger: Boolean)
    var
        Buffer: Codeunit WhseEmplLocationBuffer;
    begin
        Buffer.SetWarehouseEmployeeLocationFilter(Buffer.GetWarehouseEmployeeLocationFilter() + 'H4;');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPong', '', false, false)]
    local procedure OnPong(var Log: Text)
    begin
        Log += 'H4;';
    end;
}
