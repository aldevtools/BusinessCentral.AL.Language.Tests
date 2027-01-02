// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures: XApp A of the probe tests/al-language/events/subscriber-by-id/SbrReleaseDocumentTests.al (al-runner issue 12978): the log "LT SBR Log"
//   (52100) and the subscriber codeunits 52101 - 52108 of Release Purchase Document (415), Release Sales Document (414) and Format Address (365).
// Tags: first letter D = dependency app (XApp A), A = the app under test; second letter I = the publisher by object id, N = by name; then
//   SkipOnMissingLicense and SkipOnMissingPermission, T = true, F = false.
// The codeunits are written from the highest id to the lowest, so that the order by id and the order in the source differ.
// BC versions: 27 - 29

// local object: the subscriber attributes of these codeunits are what the test checks, and the log notes the calls.
// singleinstance-shared-on-purpose: every subscriber of both apps notes into it, the one test codeunit reads it. It notes only between Start and
//   Take, so the subscribers stay silent for every other test.
codeunit 52100 "LT SBR Log"
{
    SingleInstance = true;

    var
        Active: Boolean;
        Calls: Text;

    procedure Start()
    begin
        Calls := '';
        Active := true;
    end;

    procedure Add(Tag: Text)
    begin
        if Active then
            Calls += Tag + ';';
    end;

    procedure Take(): Text
    begin
        Active := false;
        exit(Calls);
    end;
}

codeunit 52108 "LT SBR XA Name TT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', true, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DNTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', true, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DNTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', true, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DNTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', true, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DNTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DNTT');
    end;
}

codeunit 52107 "LT SBR XA Id TT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', true, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', true, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', true, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', true, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DITT');
    end;
}

codeunit 52106 "LT SBR XA Name FT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', false, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DNFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', false, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DNFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', false, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DNFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DNFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DNFT');
    end;
}

codeunit 52105 "LT SBR XA Id FT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', false, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', false, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', false, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', false, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DIFT');
    end;
}

codeunit 52104 "LT SBR XA Name TF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', true, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DNTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', true, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DNTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', true, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DNTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', true, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DNTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DNTF');
    end;
}

codeunit 52103 "LT SBR XA Id TF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', true, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', true, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', true, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', true, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DITF');
    end;
}

codeunit 52102 "LT SBR XA Name FF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', false, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DNFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', false, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DNFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', false, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DNFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DNFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DNFF');
    end;
}

codeunit 52101 "LT SBR XA Id FF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', false, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('DIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', false, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('DIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', false, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('DIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('DIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('DIFF');
    end;
}
