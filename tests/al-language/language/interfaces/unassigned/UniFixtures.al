// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures of the tests about an interface variable that holds no implementation (UniUses, UniReturn, UniCopyArray,
// UniFormat in this folder).

interface "LT UNI IShape"
{
    procedure Name(): Text;
}

interface "LT UNI IOther"
{
    procedure Name(): Text;
}

interface "LT UNI IExt" extends "LT UNI IShape"
{
    procedure Extra(): Text;
}

codeunit 76040 "LT UNI A" implements "LT UNI IShape"
{
    procedure Name(): Text
    begin
        exit('a');
    end;
}

codeunit 76041 "LT UNI B" implements "LT UNI IShape"
{
    procedure Name(): Text
    begin
        exit('b');
    end;
}

codeunit 81721 "LT UNI C" implements "LT UNI IExt"
{
    procedure Name(): Text
    begin
        exit('c');
    end;

    procedure Extra(): Text
    begin
        exit('x');
    end;
}

table 81721 "LT UNI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; T; Text[250]) { }
        field(3; C; Code[250]) { }
        field(4; G; Guid) { }
        field(5; I; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// Used by "LT UNI Uses Tests" only.
codeunit 81720 "LT UNI Single Instance"
{
    SingleInstance = true;

    var
        Unassigned: Interface "LT UNI IShape";

    procedure RunUses(var Uses: Codeunit "LT UNI Uses"; var Observer: Codeunit "Probe Observer")
    begin
        Uses.Run(Observer, 'global', Unassigned, true);
    end;

    procedure Direct(var Uses: Codeunit "LT UNI Uses"; var Observer: Codeunit "Probe Observer")
    var
        T: Text;
    begin
        asserterror T := Format(Unassigned);
        Observer.ObserveError('direct.format');
        asserterror T := Format(Give());
        Observer.ObserveError('direct.formatExit');
        asserterror Give();
        Observer.ObserveError('direct.discardExit');
        asserterror Uses.Sink(Unassigned);
        Observer.ObserveError('direct.byValue');
    end;

    local procedure Give(): Interface "LT UNI IShape"
    begin
        exit(Unassigned);
    end;
}

codeunit 81713 "LT UNI Events"
{
    [IntegrationEvent(false, false)]
    procedure OnNoSubscriber(S: Interface "LT UNI IShape")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnSubscribed(S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnSubscribedByVar(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariantNone(V: Variant; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariantOmit(V: Variant; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariantUnused(V: Variant; var Ran: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariantRead(V: Variant; var Ran: Boolean; var Info: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnInterfaceOmitted(S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnVariantOmit, '', false, false)]
    local procedure VariantOmitSubscriber(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnVariantUnused, '', false, false)]
    local procedure VariantUnusedSubscriber(V: Variant; var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnVariantRead, '', false, false)]
    local procedure VariantReadSubscriber(V: Variant; var Ran: Boolean; var Info: Text)
    begin
        Ran := true;
        Info := 'cu=' + Format(V.IsCodeunit()) + ' fmt=' + Format(V);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnInterfaceOmitted, '', false, false)]
    local procedure InterfaceOmitSubscriber(var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnSubscribed, '', false, false)]
    local procedure ByValueSubscriber(S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT UNI Events", OnSubscribedByVar, '', false, false)]
    local procedure ByVarSubscriber(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;
}

codeunit 81714 "LT UNI Other"
{
    procedure Take(S: Interface "LT UNI IShape")
    begin
    end;

    procedure NoReturn(): Interface "LT UNI IShape"
    begin
    end;
}
