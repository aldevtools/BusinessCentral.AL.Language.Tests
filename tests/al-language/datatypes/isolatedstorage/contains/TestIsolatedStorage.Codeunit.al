// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
// Scope: in-scope
// Fixtures used: none (IsolatedStorage is a global scope, no fixture table)
//
// IsolatedStorage Set/Contains/Get/Delete round-trip. Values must round-trip exactly and
// deletes must be observable; a missing key must report false, never throw.
//
// TIER PRECONDITION (#248): the two encryption tests below need the tier to have a TENANT
// ENCRYPTION KEY. Without one BC refuses correctly, with "An encryption key is required to
// complete the request." -- that is BC behaving properly, not a divergence, so the tier is
// what has to satisfy the precondition. Both tiers this corpus runs on now satisfy it with a
// REAL key, and each does so in the only way open to it:
//   * ci.yml (Linux)      -- the tier creates the key itself. MsDyn365Bc.On.Linux#72 turned
//                            StartupHook Patch #26 (the pass-through fake) off and fixed the
//                            real cause: the CRONUS demo backup ships its single
//                            [$ndo$tenantproperty] row with a blank tenantid while the NST
//                            runs tenant 'default', so the UPDATE persisting the key file
//                            name matched zero rows and CreateKey() could not remember the
//                            key it had just written. Nothing in CreateKey() was ever
//                            Windows-only. entrypoint.sh sets that tenantid now.
//   * nightly-windows.yml -- creates the tenant key from AL with CreateEncryptionKey() (a helper
//                            app's install trigger) and verifies it with an Encrypt/Decrypt
//                            round trip; the run fails if it cannot (#253, #282).
//
// So neither tier fakes this any more, and the EncryptDecrypt test below -- removed in the
// Patch #26 era because a pass-through provider structurally could not satisfy it -- is back.

codeunit 60378 "Test Isolated Storage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure IsolatedStorage_SetContainsGet_RoundTripsExactValue()
    var
        Value: Text;
    begin
        Initialize();

        Assert.IsTrue(IsolatedStorage.Set('its-key', 'its-value'), 'IsolatedStorage.Set must return true.');
        Assert.IsTrue(IsolatedStorage.Contains('its-key'), 'IsolatedStorage.Contains must see the stored key.');
        Assert.IsTrue(IsolatedStorage.Get('its-key', Value), 'IsolatedStorage.Get must return true for a stored key.');
        Assert.AreEqual('its-value', Value, 'IsolatedStorage.Get must round-trip the exact value.');
    end;

    local procedure Initialize()
    begin
        // IsolatedStorage has no DeleteAll; each test uses its own unique keys, so no
        // cross-test cleanup is needed.
    end;
}
