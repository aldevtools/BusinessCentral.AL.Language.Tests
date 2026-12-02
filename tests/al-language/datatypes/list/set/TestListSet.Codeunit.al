// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 56255 "Test List Set"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.Set(Index, Value) ───────────────────────────────────────────────

    [Test]
    procedure List_Set_UpdatesValue()
    var
        L: List of [Text];
    begin
        Initialize();
        L.Add('old');
        L.Set(1, 'new');
        Assert.AreEqual('new', L.Get(1), 'Get(1) must return ''new'' after Set(1, ''new'')');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
