codeunit 56993 "Test Arithmetic Contra General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure IncStr_NinetyNine_ExpandsWidth()
    var
        Result: Code[100];
    begin
        // Act
        Result := IncStr('99');

        // Assert
        Assert.AreEqual('100', Result, 'IncStr("99") must expand width: 99 → 100');
    end;

    [Test]
    procedure IncStr_AlphaNinetyNine_ExpandsWidth()
    var
        Result: Code[100];
    begin
        // Act
        Result := IncStr('A99');

        // Assert
        Assert.AreEqual('A100', Result, 'IncStr("A99") must expand width: A99 → A100');
    end;

    [Test]
    procedure IncStr_LeadingZeros_Preserved()
    var
        Result: Code[100];
    begin
        // Act
        Result := IncStr('009');

        // Assert
        Assert.AreEqual('010', Result, 'IncStr("009") must preserve leading zero width: 009 → 010');
    end;

    trigger OnRun()
    begin
        Cleanup.Initialize();
    end;
}
