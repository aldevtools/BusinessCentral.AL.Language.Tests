// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures: the app under test of the probe SbrReleaseDocumentTests.al (al-runner issue 12978): the subscriber codeunits 52082 - 52089 of Release
//   Purchase Document (415), Release Sales Document (414) and Format Address (365). Their ids are below those of XApp A (52101 - 52108).
// Tags: first letter D = dependency app (XApp A), A = the app under test; second letter I = the publisher by object id, N = by name; then
//   SkipOnMissingLicense and SkipOnMissingPermission, T = true, F = false.
// The codeunits are written from the highest id to the lowest, so that the order by id and the order in the source differ.
// BC versions: 27 - 29

// local object: the subscriber attributes of these codeunits are what the test checks.
codeunit 52089 "LT SBR App Name TT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', true, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('ANTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', true, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('ANTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', true, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('ANTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', true, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('ANTT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('ANTT');
    end;
}

codeunit 52088 "LT SBR App Id TT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', true, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('AITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', true, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('AITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', true, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('AITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', true, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('AITT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('AITT');
    end;
}

codeunit 52087 "LT SBR App Name FT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', false, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('ANFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', false, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('ANFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', false, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('ANFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('ANFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('ANFT');
    end;
}

codeunit 52086 "LT SBR App Id FT"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', false, true)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('AIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', false, true)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('AIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', false, true)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('AIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', false, true)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('AIFT');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, true)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('AIFT');
    end;
}

codeunit 52085 "LT SBR App Name TF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', true, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('ANTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', true, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('ANTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', true, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('ANTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', true, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('ANTF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('ANTF');
    end;
}

codeunit 52084 "LT SBR App Id TF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', true, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('AITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', true, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('AITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', true, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('AITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', true, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('AITF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('AITF');
    end;
}

codeunit 52083 "LT SBR App Name FF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', false, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('ANFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnAfterReleasePurchaseDoc', '', false, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('ANFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnBeforeReopenSalesDoc', '', false, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('ANFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('ANFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('ANFF');
    end;
}

codeunit 52082 "LT SBR App Id FF"
{
    var
        Log: Codeunit "LT SBR Log";

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnBeforeReopenPurchaseDoc', '', false, false)]
    local procedure BeforeReopenPurchase()
    begin
        Log.Add('AIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 415, 'OnAfterReleasePurchaseDoc', '', false, false)]
    local procedure AfterReleasePurchase()
    begin
        Log.Add('AIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnBeforeReopenSalesDoc', '', false, false)]
    local procedure BeforeReopenSales()
    begin
        Log.Add('AIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 414, 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure AfterReleaseSales()
    begin
        Log.Add('AIFF');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure BeforeFormatAddr()
    begin
        Log.Add('AIFF');
    end;
}
