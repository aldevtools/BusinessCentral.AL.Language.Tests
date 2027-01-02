// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84053, 84054, 84055 (OVSE *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, per value type.
codeunit 84054 "OVSE Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSE Pub", 'Scalars', '', false, false)]
    local procedure OnScalars(var T: Text; var C: Code[20]; var I: Integer; var B: BigInteger; var D: Decimal; var Bo: Boolean)
    begin
        T += 'new';
        C := 'NEW';
        I := 2;
        B := 2;
        D := 2.5;
        Bo := true;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSE Pub", 'Others', '', false, false)]
    local procedure OnOthers(var Da: Date; var Ti: Time; var Dt: DateTime; var Du: Duration; var G: Guid; var E: Enum "OVSE Color")
    begin
        Da := DMY2Date(2, 2, 2022);
        Ti := 020202T;
        Dt := CreateDateTime(DMY2Date(2, 2, 2022), 020202T);
        Du := 2000;
        Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        E := E::Blue;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSE Pub", 'Objects', '', false, false)]
    local procedure OnObjects(var R: Record "OVSE Row"; var J: JsonObject; var L: List of [Integer]; var V: Variant)
    begin
        R.Txt := 'new';
        J.Add('new', 1);
        L.Add(2);
        V := 2;
        Error('boom');
    end;
}
