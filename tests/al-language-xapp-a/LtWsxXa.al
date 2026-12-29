// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-web-services
// Scope: in-scope
// Fixtures for al-language/platform/web-service-xml/LtWsxTests.al: the objects that webservices/*.xml of this app declares
// as web services, and a log of what this app's (and XApp B's) install code reads from "Tenant Web Service".
// A subscriber, not a Subtype = Install codeunit. The first write wins, so a later publish changes nothing.
// BC versions: 27 - 29

table 65019 "LT WSX Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Info; Text[1024]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 65010 "LT WSX XA Target"
{
    procedure Ping(): Text
    begin
        exit('pong');
    end;
}

codeunit 65011 "LT WSX XA Target Two"
{
    procedure Ping(): Text
    begin
        exit('two');
    end;
}

page 65010 "LT WSX XA List"
{
    PageType = List;
    SourceTable = "LT WSX Log";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

query 65010 "LT WSX XA Query"
{
    elements
    {
        dataitem(Log; "LT WSX Log")
        {
            column("Code"; "Code") { }
        }
    }
}

codeunit 65012 "LT WSX XA Seen"
{
    procedure Note(LogCode: Code[10])
    var
        Log: Record "LT WSX Log";
    begin
        if Log.Get(LogCode) then
            exit;
        Log."Code" := LogCode;
        Log.Info := CopyStr(Describe('LtWsxCu') + Describe('LtWsxShared') + Describe('LtWsxBOnly') +
            Describe('LtWsxRedeclOn') + Describe('LtWsxRedeclOff'), 1, MaxStrLen(Log.Info));
        Log.Insert();
    end;

    local procedure Describe(Name: Text[240]): Text
    var
        TenantWebService: Record "Tenant Web Service";
    begin
        if TenantWebService.Get(TenantWebService."Object Type"::Codeunit, Name) then
            exit(StrSubstNo('%1: id=%2 pub=%3; ', Name, TenantWebService."Object ID", Format(TenantWebService.Published, 0, 9)));
        exit(Name + ': none; ');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure OnInstallPerCompany()
    begin
        if Session.GetExecutionContext() = ExecutionContext::Install then
            Note('XA');
    end;
}
