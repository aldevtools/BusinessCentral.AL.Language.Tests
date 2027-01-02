// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84051, 84056, 84057, 84058, 84059, 84060, 84061, 84062, 84063 (OVSF *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, more types, publishers and paths.
codeunit 84058 "OVSF Pub"
{
    [IntegrationEvent(false, false)]
    procedure Values(var Ch: Char; var By: Byte; var Df: DateFormula; var Ri: RecordId; var Op: Option A,B,C; var A: array[2] of Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Assigned(var R: Record "OVSF Row"; var J: JsonObject; var L: List of [Integer]; var Dc: Dictionary of [Integer, Integer]; var Tb: TextBuilder; var Rr: RecordRef)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Instances(var Sh: Interface "OVSF Shape"; var Cu: Codeunit "OVSF One"; var X: XmlDocument)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Plain(Mode: Text; var T: Text; var I: Integer)
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure Isolated(Mode: Text; var T: Text; var I: Integer)
    begin
    end;

    [BusinessEvent(false)]
    procedure Business(Mode: Text; var T: Text; var I: Integer)
    begin
    end;

    [InternalEvent(false)]
    procedure Internal(Mode: Text; var T: Text; var I: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure ManualOnly(var T: Text; var I: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Nested(Mode: Text; var T: Text; var I: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure ByValue(var T: Text; var I: Integer)
    begin
    end;
}
