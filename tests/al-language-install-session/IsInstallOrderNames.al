// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
// Scope: in-scope
// Fixtures for IsInstallClockTests.al (al-runner pull request 11291): the order in which the install subscribers of one codeunit run.
// Their names differ in case, digits, `_`, a space, `-` and an umlaut, and they are declared in neither order.

table 79270 "LT ISC Order"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Company; Text[30]) { }
        field(3; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 79274 "LT ISC Names"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure b1()
    begin
        Add('b1');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure B2()
    begin
        Add('B2');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure "a b"()
    begin
        Add('a b');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure a9()
    begin
        Add('a9');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure _x()
    begin
        Add('_x');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure a10()
    begin
        Add('a10');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure "Ä"()
    begin
        Add('Ä');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure Z()
    begin
        Add('Z');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure ab()
    begin
        Add('ab');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure "a-b"()
    begin
        Add('a-b');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure aB2()
    begin
        Add('aB2');
    end;

    local procedure Add(Tag: Text)
    var
        Log: Record "LT ISC Order";
    begin
        Log.Company := CopyStr(CompanyName(), 1, MaxStrLen(Log.Company));
        Log.Tag := CopyStr(Tag, 1, MaxStrLen(Log.Tag));
        if Log.Insert() then;
    end;
}
