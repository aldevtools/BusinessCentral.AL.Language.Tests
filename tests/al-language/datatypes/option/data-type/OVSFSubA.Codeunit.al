// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84051, 84056, 84057, 84058, 84059, 84060, 84061, 84062, 84063 (OVSF *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, more types, publishers and paths.
codeunit 84059 "OVSF Sub A"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Values', '', false, false)]
    local procedure OnValues(var Ch: Char; var By: Byte; var Df: DateFormula; var Ri: RecordId; var Op: Option; var A: array[2] of Integer)
    var
        R: Record "OVSF Row";
    begin
        Ch := 'n';
        By := 2;
        Evaluate(Df, '<2D>');
        R.Id := 2;
        Ri := R.RecordId();
        Op := 2;
        A[2] := 2;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Assigned', '', false, false)]
    local procedure OnAssigned(var R: Record "OVSF Row"; var J: JsonObject; var L: List of [Integer]; var Dc: Dictionary of [Integer, Integer]; var Tb: TextBuilder; var Rr: RecordRef)
    var
        R2: Record "OVSF Row";
        J2: JsonObject;
        L2: List of [Integer];
        D2: Dictionary of [Integer, Integer];
        Tb2: TextBuilder;
        Rr2: RecordRef;
    begin
        R2.Txt := 'new';
        R := R2;
        J2.Add('new', 1);
        J := J2;
        L2.Add(2);
        L2.Add(3);
        L := L2;
        D2.Add(1, 1);
        D2.Add(2, 2);
        Dc := D2;
        Tb2.Append('new');
        Tb := Tb2;
        Rr2.Open(Database::"OVSF Row");
        Rr2.Field(1).Value := 2;
        Rr := Rr2;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Instances', '', false, false)]
    local procedure OnInstances(var Sh: Interface "OVSF Shape"; var Cu: Codeunit "OVSF One"; var X: XmlDocument)
    var
        Two: Codeunit "OVSF Two";
        Cu2: Codeunit "OVSF One";
        X2: XmlDocument;
    begin
        Sh := Two;
        Cu2.SetHeld(2);
        Cu := Cu2;
        XmlDocument.ReadFrom('<new/>', X2);
        X := X2;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Plain', '', false, false)]
    local procedure OnPlain(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Isolated', '', false, false)]
    local procedure OnIsolated(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Business', '', false, false)]
    local procedure OnBusiness(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Internal', '', false, false)]
    local procedure OnInternal(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Table, Database::"OVSF Row", 'OnTable', '', false, false)]
    local procedure OnTable(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVSF Page", 'OnPage', '', false, false)]
    local procedure OnPage(Mode: Text; var T: Text; var I: Integer)
    begin
        Act('a', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Nested', '', false, false)]
    local procedure OnNested(Mode: Text; var T: Text; var I: Integer)
    var
        Pub: Codeunit "OVSF Pub";
    begin
        T += 'n';
        I += 100;
        if Mode = 'event' then
            Pub.Plain('ab', T, I);
        Act('p', 'p', T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'ByValue', '', false, false)]
    local procedure OnByValue(T: Text; var I: Integer)
    begin
        T += 'v';
        I += 1;
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Table, Database::"OVSF Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record "OVSF Row"; RunTrigger: Boolean)
    begin
        Rec.Txt := 'new';
        Error('boom');
    end;

    [EventSubscriber(ObjectType::Table, Database::"OVSF Row", 'OnBeforeValidateEvent', 'Num', false, false)]
    local procedure OnBeforeValidateNum(var Rec: Record "OVSF Row"; var xRec: Record "OVSF Row"; CurrFieldNo: Integer)
    begin
        Rec.Txt := 'new';
        Error('boom');
    end;

    procedure Act(Who: Text; Mode: Text; var T: Text; var I: Integer)
    begin
        T += Who;
        I += 1;
        if Mode.Contains(Who) then
            Error('boom ' + Who);
    end;
}
