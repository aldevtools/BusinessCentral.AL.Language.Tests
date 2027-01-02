// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SbrReleaseSubs.al (52082 - 52089); XApp A tests/al-language-xapp-a/SbrReleaseXaSubs.al (52100 - 52108).
// Probe (al-runner issue 12978): subscribers that name the Base Application codeunits Release Purchase Document (415) and Release Sales Document (414)
//   by object id, in a dependency app and in the app under test, next to subscribers that name them by name, with the four pairs of
//   SkipOnMissingLicense and SkipOnMissingPermission. Format Address (365) is here with every pair too: SbiCodeunitTests.al already measures its two equal
//   pairs, and the 16 subscribers stay in one list here because the test also checks their order.
// Tags: first letter D = dependency app (XApp A), A = the app under test; second letter I = the publisher by object id, N = by name; then
//   SkipOnMissingLicense and SkipOnMissingPermission, T = true, F = false.
// The codeunits are written from the highest id to the lowest, so that the order by id and the order in the source differ.
// Expected: every subscriber is called once; XApp A before the app under test, whose codeunit ids are lower; inside one app by codeunit id.
//   The values of BC 28 are those of the issue; the CI matrix measures 27.5, 28.5 and 29.0.
// Not in this file: a subscriber the user may not execute, and a missing license.
// BC versions: 27 - 29

codeunit 52110 "LT SBR Release Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SBR Log";

    [Test]
    procedure Purchase_BeforeReopen_AllSubscribersOnce()
    // CLAIM: Reopen of an open document raises OnBeforeReopenPurchaseDoc to the 16 subscribers once each, by id and by name, with every pair of Skip flags: XApp A first, then by codeunit id.
    var
        Header: Record "Purchase Header";
        ReleasePurchase: Codeunit "Release Purchase Document";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Start();
        ReleasePurchase.Reopen(Header);
        Observer.Observe('calls', Log.Take());
        Observer.Expect('calls', AllSubscribers());
        Observer.Verify();
    end;

    [Test]
    procedure Purchase_AfterRelease_AllSubscribersOnce()
    // CLAIM: Release Purchase Document raises OnAfterReleasePurchaseDoc to the 16 subscribers once each, by id and by name, with every pair of Skip flags: XApp A first, then by codeunit id. The document is released.
    var
        Header: Record "Purchase Header";
        Line: Record "Purchase Line";
        Vendor: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Vendor."No." := 'LTSBR';
        Vendor.Insert(false);
        Header."Document Type" := Header."Document Type"::Invoice;
        Header."No." := 'LTSBR';
        Header."Buy-from Vendor No." := Vendor."No.";
        Header."Pay-to Vendor No." := Vendor."No.";
        Header."Posting Date" := WorkDate();
        Header."Document Date" := WorkDate();
        Header.Insert(false);
        Line."Document Type" := Header."Document Type";
        Line."Document No." := Header."No.";
        Line."Line No." := 10000;
        Line.Type := Line.Type::"G/L Account";
        Line.Quantity := 1;
        Line.Insert(false);
        Log.Start();
        // An error in the release leaves the log on for the rest of the session. That changes no result: Start() clears the text.
        Codeunit.Run(Codeunit::"Release Purchase Document", Header);
        Observer.Observe('calls', Log.Take());
        Observer.Observe('released', Format(Header.Status = Header.Status::Released, 0, 9));
        Observer.Expect('calls', AllSubscribers());
        Observer.Expect('released', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Sales_BeforeReopen_AllSubscribersOnce()
    // CLAIM: Reopen of an open document raises OnBeforeReopenSalesDoc to the 16 subscribers once each, by id and by name, with every pair of Skip flags: XApp A first, then by codeunit id.
    var
        Header: Record "Sales Header";
        ReleaseSales: Codeunit "Release Sales Document";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Start();
        ReleaseSales.Reopen(Header);
        Observer.Observe('calls', Log.Take());
        Observer.Expect('calls', AllSubscribers());
        Observer.Verify();
    end;

    [Test]
    procedure Sales_AfterRelease_AllSubscribersOnce()
    // CLAIM: Release Sales Document raises OnAfterReleaseSalesDoc to the 16 subscribers once each, by id and by name, with every pair of Skip flags: XApp A first, then by codeunit id. The document is released.
    var
        Header: Record "Sales Header";
        Line: Record "Sales Line";
        Customer: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Customer."No." := 'LTSBR';
        Customer.Insert(false);
        Header."Document Type" := Header."Document Type"::Invoice;
        Header."No." := 'LTSBR';
        Header."Sell-to Customer No." := Customer."No.";
        Header."Bill-to Customer No." := Customer."No.";
        Header."Posting Date" := WorkDate();
        Header."Document Date" := WorkDate();
        Header.Insert(false);
        Line."Document Type" := Header."Document Type";
        Line."Document No." := Header."No.";
        Line."Line No." := 10000;
        Line.Type := Line.Type::"G/L Account";
        Line.Quantity := 1;
        Line.Insert(false);
        Log.Start();
        // An error in the release leaves the log on for the rest of the session. That changes no result: Start() clears the text.
        Codeunit.Run(Codeunit::"Release Sales Document", Header);
        Observer.Observe('calls', Log.Take());
        Observer.Observe('released', Format(Header.Status = Header.Status::Released, 0, 9));
        Observer.Expect('calls', AllSubscribers());
        Observer.Expect('released', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure FormatAddress_Before_AllSubscribersOnce()
    // CLAIM: FormatAddr raises OnBeforeFormatAddr to the 16 subscribers once each, by id and by name, with every pair of Skip flags: XApp A first, then by codeunit id.
    var
        FormatAddress: Codeunit "Format Address";
        Observer: Codeunit "Probe Observer";
        Address: array[8] of Text[100];
    begin
        Log.Start();
        FormatAddress.FormatAddr(Address, 'Name', '', '', 'Street', '', 'City', '1', '', '');
        Observer.Observe('calls', Log.Take());
        Observer.Expect('calls', AllSubscribers());
        Observer.Verify();
    end;

    local procedure AllSubscribers(): Text
    begin
        exit('DIFF;DNFF;DITF;DNTF;DIFT;DNFT;DITT;DNTT;AIFF;ANFF;AITF;ANTF;AIFT;ANFT;AITT;ANTT;');
    end;
}
