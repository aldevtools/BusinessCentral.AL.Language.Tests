// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Base (60007)

codeunit 60064 "Test Record TransferFields"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_TransferFields_SameTable_CopiesAllFields()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Universal";
    begin
        Initialize();
        // Src: Entry No=1, Integer Field=42, Text Field='hello'; Src.Insert()
        Src."Entry No." := 1;
        Src."Integer Field" := 42;
        Src."Text Field" := 'hello';
        Src.Insert();

        // Dst.TransferFields(Src)
        Dst.TransferFields(Src);

        // AreEqual(42, Dst."Integer Field")
        Assert.AreEqual(42, Dst."Integer Field", 'TransferFields must copy Integer Field with value 42');
        // Verify Text Field is also copied (proving the method returns non-default value)
        Assert.AreEqual('hello', Dst."Text Field", 'TransferFields must copy Text Field with value hello');
    end;

    [Test]
    procedure Record_TransferFields_InitPKTrue_CopiesPK()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Universal";
    begin
        Initialize();
        // Src: Entry No=1; Dst.TransferFields(Src, true)
        Src."Entry No." := 1;
        Src."Integer Field" := 99;
        Src.Insert();

        Dst.TransferFields(Src, true);

        // AreEqual(1, Dst."Entry No.") — PK must be copied
        Assert.AreEqual(1, Dst."Entry No.", 'TransferFields(InitPK=true) must copy primary key Entry No.=1');
    end;

    [Test]
    procedure Record_TransferFields_InitPKFalse_SkipsPK()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Universal";
    begin
        Initialize();
        // Src: Entry No=5; Dst."Entry No.":=0; Dst.TransferFields(Src, false)
        Src."Entry No." := 5;
        Src."Integer Field" := 77;
        Src.Insert();

        Dst."Entry No." := 0;
        Dst.TransferFields(Src, false);

        // AreEqual(0, Dst."Entry No.") — PK was not copied
        Assert.AreEqual(0, Dst."Entry No.", 'TransferFields(InitPK=false) must NOT copy primary key, Entry No. must remain 0');
        // Verify that non-PK fields ARE copied
        Assert.AreEqual(77, Dst."Integer Field", 'TransferFields(InitPK=false) must copy non-PK fields like Integer Field');
    end;

    [Test]
    procedure Record_TransferFields_DifferentTables_CopiesMatchingFieldsByNo()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Base";
    begin
        Initialize();
        // ALT Universal field 1 = "Entry No." (Integer)
        // ALT Base field 1 = "Entry No." (Integer)
        // Set Src (ALT Universal) Entry No=7; call Base.TransferFields(Src, true) to include PK
        Src."Entry No." := 7;
        Src."Integer Field" := 123;
        Src.Insert();

        // TransferFields without SkipTypeMismatch will throw because field 2 differs
        // (Boolean Field vs Name field). So use SkipTypeMismatch=true.
        // InitPKFields=true so that field 1 (Entry No.) is also copied.
        Dst.TransferFields(Src, true, true);

        // Verify that field 1 was copied (matching by field number)
        Assert.AreEqual(7, Dst."Entry No.", 'TransferFields across tables must copy field 1 (Entry No.) by field number');
    end;

    [Test]
    procedure Record_TransferFields_SkipTypeMismatchTrue_IgnoresMismatch()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Base";
    begin
        Initialize();
        // Use 3-argument overload: TransferFields(Src, true, true)
        // ALT Universal has a field 2 "Boolean Field" (Boolean)
        // ALT Base has field 2 "Name" (Text[50]) — type mismatch
        // With SkipTypeMismatch=true, the mismatch is skipped but matching types ARE copied.
        // InitPKFields=true so that field 1 (Entry No., Integer in both tables) is copied.
        Src."Entry No." := 10;
        Src."Boolean Field" := true;
        Src.Insert();

        // This must not throw even if field types differ
        Dst.TransferFields(Src, true, true);

        // Verify Entry No. was still copied (field 1 matches: both Integer)
        Assert.AreEqual(10, Dst."Entry No.", 'TransferFields with SkipTypeMismatch=true must still copy matching field numbers');
    end;

    [Test]
    procedure Record_TransferFields_SkipTypeMismatchFalse_ThrowsOnMismatch()
    var
        Src: Record "ALT Universal";
        Dst: Record "ALT Base";
    begin
        Initialize();
        // CLAIM: TransferFields(Src, false, false) throws a runtime error when field types differ
        // between source and destination tables.
        // ALT Universal field 2 = "Boolean Field" (Boolean)
        // ALT Base field 2 = "Name" (Text[50]) — type mismatch
        // With SkipTypeMismatch=false, the first field type mismatch causes an error;
        // the copy does NOT partially succeed.
        Src."Entry No." := 15;
        Src."Decimal Field" := 555.50;
        Src.Insert();

        // Must throw because field 2 types differ (Boolean vs Text[50])
        asserterror Dst.TransferFields(Src, false, false);
        Assert.ExpectedError('must have the same type');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure TransferFields_SystemFields()
    var
        Src: Record "LT DbT Sys";
        Dst: Record "LT DbT Sys Copy";
        Dst2: Record "LT DbT Sys Copy";
        Dst3: Record "LT DbT Sys Copy";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'src');
        Src.Get(1);
        Dst.TransferFields(Src);
        Observer.Observe('id', Format(Dst.Id));
        Observer.Observe('name', Dst.Name);
        Observer.Observe('systemid default tr', Format(Dst.SystemId = Src.SystemId));
        Dst.Insert(true);
        Dst.Get(1);
        Observer.Observe('systemid after insert equals source', Format(Dst.SystemId = Src.SystemId));
        Observer.Observe('systemid after insert null', Format(IsNullGuid(Dst.SystemId)));
        Dst2.TransferFields(Src, true, true);
        Observer.Observe('systemid with flag', Format(Dst2.SystemId = Src.SystemId));
        Dst3.TransferFields(Src, true, false);
        Observer.Observe('systemid with flag false', Format(Dst3.SystemId = Src.SystemId));
        Observer.Expect('id', '1');
        Observer.Expect('name', 'src');
        Observer.Expect('systemid default tr', 'No');
        Observer.Expect('systemid after insert equals source', 'No');
        Observer.Expect('systemid after insert null', 'No');
        Observer.Expect('systemid with flag', 'No');
        Observer.Expect('systemid with flag false', 'No');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Parent: Record "LT DI FW Parent";
        Child: Record "LT DI FW Child";
        LogRow: Record "LT DI FW Log";
        CopyRow: Record "LT DI FW Copy";
    begin
        Parent.DeleteAll(false);
        Child.DeleteAll(false);
        LogRow.DeleteAll(false);
        CopyRow.DeleteAll(false);
        AddParent(1, 'P1');
        AddParent(2, 'P2');
        AddParent(3, 'P3');
        AddChild(1, 1, 'A', 10, 20260110D);
        AddChild(2, 1, 'B', 20, 20260210D);
        AddChild(3, 1, 'C', 30, 20260310D);
        AddChild(4, 3, 'D', 5, 20260115D);
        LogRow.DeleteAll(false);
    end;

    local procedure AddParent(No: Integer; NewName: Text[30])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Init();
        Parent."No." := No;
        Parent.Name := NewName;
        Parent.Insert(false);
    end;

    local procedure AddChild(EntryNo: Integer; ParentNo: Integer; NewCode: Text[30]; NewAmount: Decimal; PostingDate: Date)
    var
        Child: Record "LT DI FW Child";
    begin
        Child.Init();
        Child."Entry No." := EntryNo;
        Child."Parent No." := ParentNo;
        Child.Code := NewCode;
        Child.Amount := NewAmount;
        Child."Posting Date" := PostingDate;
        Child.Insert(false);
    end;

    // The CalcFormula source table: row count, then every row as entry|parent|code|amount|date.
    local procedure Src(): Text
    var
        Child: Record "LT DI FW Child";
        Result: Text;
    begin
        Result := 'n=' + Format(Child.Count());
        if Child.FindSet() then
            repeat
                Result += ';' + Format(Child."Entry No.") + '|' + Format(Child."Parent No.") + '|' + Child.Code + '|' + Format(Child.Amount, 0, 9) + '|' + Format(Child."Posting Date", 0, 9);
            until Child.Next() = 0;
        exit(Result);
    end;

    // The stored parent rows: no|name for every row.
    local procedure Parents(): Text
    var
        Parent: Record "LT DI FW Parent";
        Result: Text;
    begin
        Result := 'n=' + Format(Parent.Count());
        if Parent.FindSet() then
            repeat
                Result += ';' + Format(Parent."No.") + '|' + Parent.Name;
            until Parent.Next() = 0;
        exit(Result);
    end;

    // ---- item 7: TransferFields and record assignment with an assigned and with a calculated FlowField ----
    [Test]
    procedure DI_TransferFieldsAndAssign()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "LT DI FW Parent";
        Target: Record "LT DI FW Parent";
        CopyRow: Record "LT DI FW Copy";
    begin
        Seed();
        // assigned value
        Source.Get(1);
        Source."Child Count" := 7;
        Target.Get(2);
        Target.TransferFields(Source);
        Observer.Observe('assigned TF', Format(Target."No.") + '/' + Format(Target."Child Count"));
        Clear(Target);
        Target.Init();
        Target.TransferFields(Source);
        Observer.Observe('assigned Init TF', Format(Target."No.") + '/' + Format(Target."Child Count"));
        Clear(Target);
        Target.Get(2);
        Target.TransferFields(Source, false);
        Observer.Observe('assigned TF false', Format(Target."No.") + '/' + Format(Target."Child Count"));
        Clear(Target);
        Target := Source;
        Observer.Observe('assigned :=', Format(Target."No.") + '/' + Format(Target."Child Count"));
        CopyRow.Init();
        CopyRow.TransferFields(Source);
        Observer.Observe('assigned to normal', Format(CopyRow."No.") + '/' + Format(CopyRow."Child Count"));
        // calculated value
        Source.Get(1);
        Source.CalcFields("Child Count", "Child Amount");
        Clear(Target);
        Target.Get(2);
        Target.TransferFields(Source);
        Observer.Observe('calc TF', Format(Target."No.") + '/' + Format(Target."Child Count") + '/' + Format(Target."Child Amount"));
        Clear(Target);
        Target.Init();
        Target.TransferFields(Source);
        Observer.Observe('calc Init TF', Format(Target."No.") + '/' + Format(Target."Child Count") + '/' + Format(Target."Child Amount"));
        Clear(Target);
        Target := Source;
        Observer.Observe('calc :=', Format(Target."No.") + '/' + Format(Target."Child Count") + '/' + Format(Target."Child Amount"));
        Clear(CopyRow);
        CopyRow.Init();
        CopyRow.TransferFields(Source);
        Observer.Observe('calc to normal', Format(CopyRow."No.") + '/' + Format(CopyRow."Child Count") + '/' + Format(CopyRow."Child Amount"));
        // normal field into a FlowField
        Clear(CopyRow);
        CopyRow."No." := 5;
        CopyRow."Child Count" := 9;
        CopyRow."Child Amount" := 4.5;
        Clear(Target);
        Target.TransferFields(CopyRow);
        Observer.Observe('normal to flow', Format(Target."No.") + '/' + Format(Target."Child Count") + '/' + Format(Target."Child Amount"));
        Observer.Observe('src after', Src());
        Observer.Observe('parents', Parents());
        Observer.Expect('assigned TF', '1/7');
        Observer.Expect('assigned Init TF', '1/7');
        Observer.Expect('assigned TF false', '2/7');
        Observer.Expect('assigned :=', '1/7');
        Observer.Expect('assigned to normal', '1/0');
        Observer.Expect('calc TF', '1/3/60');
        Observer.Expect('calc Init TF', '1/3/60');
        Observer.Expect('calc :=', '1/3/60');
        Observer.Expect('calc to normal', '1/0/0');
        Observer.Expect('normal to flow', '5/0/0');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Expect('parents', 'n=3;1|P1;2|P2;3|P3');
        Observer.Verify();
    end;
}
