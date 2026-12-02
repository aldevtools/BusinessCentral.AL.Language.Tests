// Scope: in-scope

codeunit 60099 "Test Date"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Date2DMY() ───────────────────────────────────────────────────────────

    [Test]
    procedure Date_Date2DMY_ReturnsDay()
    begin
        Initialize();
        Assert.AreEqual(15, Date2DMY(20240115D, 1), 'Date2DMY(20240115D, 1) must return 15 (day component)');
    end;

    [Test]
    procedure Date_Date2DMY_ReturnsMonth()
    begin
        Initialize();
        Assert.AreEqual(1, Date2DMY(20240115D, 2), 'Date2DMY(20240115D, 2) must return 1 (month component)');
    end;

    [Test]
    procedure Date_Date2DMY_ReturnsYear()
    begin
        Initialize();
        Assert.AreEqual(2024, Date2DMY(20240115D, 3), 'Date2DMY(20240115D, 3) must return 2024 (year component)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
