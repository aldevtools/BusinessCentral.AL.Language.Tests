// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Publishers of the ESX cells (al-runner issues 8557 and 11631): a table and a card page, each with an extension in this same app that declares
// events. The subscribers and the tests are in the main app: tests/al-language/events/general/ExtensionEventSubscriberOtherApp.al.

table 85161 "XA ESX Rec"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 85162 "XA ESX Card"
{
    PageType = Card;
    SourceTable = "XA ESX Rec";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

tableextension 85163 "XA ESX Rec Ext" extends "XA ESX Rec"
{
    [IntegrationEvent(false, false)]
    local procedure OnEsxLocal(Id: Integer; Txt: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnEsxInternal(Id: Integer; Txt: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEsxPublic(Id: Integer; Txt: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEsxSender(Id: Integer; Txt: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnEsxBusiness(Id: Integer; Txt: Text)
    begin
    end;
}

pageextension 85164 "XA ESX Card Ext" extends "XA ESX Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnEsxCardLocal(Id: Integer; Txt: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    internal procedure OnEsxCardInternal(Id: Integer; Txt: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEsxCardPublic(Id: Integer; Txt: Text)
    begin
    end;
}
