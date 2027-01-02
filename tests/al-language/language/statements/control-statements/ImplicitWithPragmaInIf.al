// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-deprecating-with-statements-overview
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none of the shared tables (a page with a pragma in front of it is under test)
// BC versions: 27.5+
//
// Area: `#pragma implicitwith` inside #if blocks, before a page whose own procedure has the name of a procedure of its source
// table: disable, enable and restore in an inactive block, disable in an active one, restore in an active #else.

#if LTNOTDEFINED
#pragma implicitwith disable
#endif
// local object: a page is the caller under test
page 94744 "LT ImplIf Page 1"
{
    SourceTable = "LT ImplWith Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

#if not LTNOTDEFINED
#pragma implicitwith disable
#endif
// local object: a page is the caller under test
page 94745 "LT ImplIf Page 2"
{
    SourceTable = "LT ImplWith Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

#if LTNOTDEFINED
#pragma implicitwith enable
#endif
// local object: a page is the caller under test
page 94746 "LT ImplIf Page 3"
{
    SourceTable = "LT ImplWith Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

#if LTNOTDEFINED
#pragma implicitwith restore
#endif
// local object: a page is the caller under test
page 94747 "LT ImplIf Page 4"
{
    SourceTable = "LT ImplWith Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

#if LTNOTDEFINED
#else
#pragma implicitwith restore
#endif
// local object: a page is the caller under test
page 94748 "LT ImplIf Page 5"
{
    SourceTable = "LT ImplWith Row";

    procedure Ask(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;
}

codeunit 94744 "LT ImplIf Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ImplicitWithPragma_DisableInInactiveBlock_RunsTheTables()
    // CLAIM: a `disable` in an inactive #if block does not count.
    var
        Caller: Page "LT ImplIf Page 1";
    begin
        Initialize();

        Assert.AreEqual('table', Caller.Ask(), 'DisableInInactiveBlock');
    end;

    [Test]
    procedure ImplicitWithPragma_DisableInActiveBlock_RunsTheOwn()
    // CLAIM: a `disable` in an active #if block counts.
    var
        Caller: Page "LT ImplIf Page 2";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask(), 'DisableInActiveBlock');
    end;

    [Test]
    procedure ImplicitWithPragma_EnableInInactiveBlock_RunsTheOwn()
    // CLAIM: an `enable` in an inactive #if block does not count after a `disable`.
    var
        Caller: Page "LT ImplIf Page 3";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask(), 'EnableInInactiveBlock');
    end;

    [Test]
    procedure ImplicitWithPragma_RestoreInInactiveBlock_RunsTheOwn()
    // CLAIM: a `restore` in an inactive #if block does not count after a `disable`.
    var
        Caller: Page "LT ImplIf Page 4";
    begin
        Initialize();

        Assert.AreEqual('own', Caller.Ask(), 'RestoreInInactiveBlock');
    end;

    [Test]
    procedure ImplicitWithPragma_RestoreInActiveElse_RunsTheTables()
    // CLAIM: a `restore` in the active #else of a block counts.
    var
        Caller: Page "LT ImplIf Page 5";
    begin
        Initialize();

        Assert.AreEqual('table', Caller.Ask(), 'RestoreInActiveElse');
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    var
        Assert: Codeunit Assert;
}
