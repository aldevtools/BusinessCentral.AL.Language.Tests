codeunit 56522 "Test Record Filter SetFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SetFilter_WildcardFilter_MatchesPattern()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertCodeFieldRecords(Rec, 'APPLE', 'BANANA', 'APRICOT');
        Rec.SetFilter("Code Field", 'AP*');
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(2, Count, 'SetFilter with wildcard should match patterns (APPLE and APRICOT)');
    end;

    [Test]
    procedure Record_SetFilter_PipeFilter_MatchesEither()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertCodeFieldRecords(Rec, 'A', 'B', 'C');
        Rec.SetFilter("Code Field", 'A|C');
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(2, Count, 'SetFilter with pipe operator should match either value');
    end;

    [Test]
    procedure Record_SetFilter_LessThanFilter_MatchesBelow()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertIntegerFieldRecords(Rec, 5, 10, 15);
        Rec.SetFilter("Integer Field", '<%1', 10);
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(1, Count, 'SetFilter with less than should match values below threshold');
    end;

    [Test]
    procedure Record_SetFilter_GreaterThanFilter_MatchesAbove()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertIntegerFieldRecords(Rec, 5, 10, 15);
        Rec.SetFilter("Integer Field", '>%1', 10);
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(1, Count, 'SetFilter with greater than should match values above threshold');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure InsertCodeFieldRecords(var Rec: Record "ALT Universal"; Code1: Code[20]; Code2: Code[20]; Code3: Code[20])
    var
        EntryNo: Integer;
    begin
        EntryNo := 1;
        Rec."Entry No." := EntryNo;
        Rec."Code Field" := Code1;
        Rec.Insert();

        EntryNo += 1;
        Rec."Entry No." := EntryNo;
        Rec."Code Field" := Code2;
        Rec.Insert();

        EntryNo += 1;
        Rec."Entry No." := EntryNo;
        Rec."Code Field" := Code3;
        Rec.Insert();
    end;

    local procedure InsertIntegerFieldRecords(var Rec: Record "ALT Universal"; IntVal1: Integer; IntVal2: Integer; IntVal3: Integer)
    var
        EntryNo: Integer;
    begin
        EntryNo := 1;
        Rec."Entry No." := EntryNo;
        Rec."Integer Field" := IntVal1;
        Rec.Insert();

        EntryNo += 1;
        Rec."Entry No." := EntryNo;
        Rec."Integer Field" := IntVal2;
        Rec.Insert();

        EntryNo += 1;
        Rec."Entry No." := EntryNo;
        Rec."Integer Field" := IntVal3;
        Rec.Insert();
    end;
}
