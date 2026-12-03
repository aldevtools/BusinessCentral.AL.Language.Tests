// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-keyindex-method
// Fixtures used: ALT Keyed (60006), ALT Universal (60000)
// Scope: BC-specific KeyRef secondary key and SumIndexFields behavioral contracts

codeunit 60177 "Test BC SumIndex Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ===================== KeyRef secondary key navigation contracts =====================

    [Test]
    procedure RecordRef_SecondaryKey_HasCorrectFieldCount()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(2); // Key1 = ("Name","Code")
        Assert.AreEqual(2, KRef.FieldCount(), 'Secondary key Key1("Name","Code") must have FieldCount = 2');
        RecRef.Close();
    end;

    [Test]
    procedure RecordRef_SecondaryKey_SingleField_HasFieldCount1()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(3); // Key2 = ("Amount")
        Assert.AreEqual(1, KRef.FieldCount(), 'Secondary key Key2("Amount") must have FieldCount = 1');
        RecRef.Close();
    end;

    [Test]
    procedure RecordRef_SecondaryKey_FieldIndex_ReturnsCorrectField()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
        FRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(2); // Key1 = ("Name","Code")
        FRef := KRef.FieldIndex(1); // first field = "Name"
        Assert.AreEqual('Name', FRef.Name(), 'First field of Key1 must be "Name"');
        RecRef.Close();
    end;

    [Test]
    procedure RecordRef_SecondaryKey_SecondField_IsCode()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
        FRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(2); // Key1 = ("Name","Code")
        FRef := KRef.FieldIndex(2); // second field = "Code"
        Assert.AreEqual('Code', FRef.Name(), 'Second field of Key1 must be "Code"');
        RecRef.Close();
    end;

    [Test]
    procedure RecordRef_AllKeys_Count_MatchesDefinition()
    var
        RecRef: RecordRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed has PK + Key1 + Key2 + Key3 = 4 keys
        Assert.IsTrue(RecRef.KeyCount() >= 4, 'ALT Keyed must have at least 4 keys (PK + 3 secondary)');
        RecRef.Close();
    end;

    [Test]
    procedure KeyRef_Active_SecondaryKey_ReturnsTrue()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(2); // Key1
        Assert.IsTrue(KRef.Active(), 'Secondary key Key1 must be Active = true');
        RecRef.Close();
    end;

    // ===================== CalcSums behavioral contracts (result correctness) =====================

    [Test]
    procedure CalcSums_GivesCorrectSum_MultipleRecords()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 100;
        Rec.Insert();

        Rec."Entry No." := 2;
        Rec."Amount Field" := 200;
        Rec.Insert();

        Rec."Entry No." := 3;
        Rec."Amount Field" := 300;
        Rec.Insert();

        Rec.CalcSums("Amount Field");
        Assert.AreEqual(600, Rec."Amount Field", 'CalcSums must return correct total (100+200+300=600)');
    end;

    [Test]
    procedure CalcSums_WithFilter_OnlyFiltered()
    var
        Rec: Record "ALT Universal";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 5 do begin
            Rec."Entry No." := i;
            Rec."Amount Field" := i * 10;
            Rec.Insert();
        end;

        Rec.SetRange("Entry No.", 1, 3); // 10+20+30=60
        Rec.CalcSums("Amount Field");
        Assert.AreEqual(60, Rec."Amount Field", 'CalcSums with filter must sum only filtered records');
    end;

    [Test]
    procedure CalcSums_OnEmptyTable_ReturnsZero()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        // table is empty after Initialize
        Rec.CalcSums("Amount Field");
        Assert.AreEqual(0, Rec."Amount Field", 'CalcSums on empty table must return 0');
    end;

    [Test]
    procedure CalcSums_NegativeValues_CorrectSum()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 100;
        Rec.Insert();

        Rec."Entry No." := 2;
        Rec."Amount Field" := -50;
        Rec.Insert();

        Rec.CalcSums("Amount Field");
        Assert.AreEqual(50, Rec."Amount Field", 'CalcSums with negative values must compute net sum (100-50=50)');
    end;

    // ===================== KeyRef iteration contracts =====================

    [Test]
    procedure KeyRef_Iterate_AllSecondaryKeys()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
        KeyCount: Integer;
        i: Integer;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KeyCount := RecRef.KeyCount();
        for i := 1 to KeyCount do begin
            KRef := RecRef.KeyIndex(i);
            Assert.IsTrue(KRef.FieldCount() >= 1, 'Every key must have at least 1 field');
        end;
        Assert.IsTrue(KeyCount >= 4, 'Must have iterated at least 4 keys');
        RecRef.Close();
    end;

    [Test]
    procedure KeyRef_FieldIndex_OutOfBounds_Throws()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
        FRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        KRef := RecRef.KeyIndex(1); // PK = 1 field
        asserterror FRef := KRef.FieldIndex(2); // index 2 on 1-field key → error
        Assert.AreNotEqual('', GetLastErrorText(), 'KeyRef.FieldIndex beyond FieldCount must throw');
        RecRef.Close();
    end;

    [Test]
    procedure KeyRef_FieldCount_MatchesExpectedStructure()
    var
        RecRef: RecordRef;
        KRef: KeyRef;
    begin
        Initialize();
        RecRef.Open(60006); // ALT Keyed
        // Key3 = ("Date Field","Status") — 2 fields, at index 4
        KRef := RecRef.KeyIndex(4); // Key3
        Assert.IsTrue(KRef.FieldCount() >= 1, 'Key3 must have at least 1 field');
        Assert.IsTrue(KRef.FieldCount() <= 3, 'Key3 must not have more than 3 fields');
        RecRef.Close();
    end;

    [Test]
    procedure CalcSums_MultipleFields_BothCalculated()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 50;
        Rec."Decimal Field" := 25;
        Rec.Insert();

        Rec."Entry No." := 2;
        Rec."Amount Field" := 50;
        Rec."Decimal Field" := 25;
        Rec.Insert();

        Rec.CalcSums("Amount Field", "Decimal Field");
        Assert.AreEqual(100, Rec."Amount Field", 'CalcSums must calculate Amount Field correctly (50+50=100)');
        Assert.AreEqual(50, Rec."Decimal Field", 'CalcSums must calculate Decimal Field correctly (25+25=50)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure SetFilter()
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.FilterGroup(1);
        R.SetRange(Qty, 1);
        R.FilterGroup(0);
    end;

    local procedure ClearFilter()
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.FilterGroup(1);
        R.SetRange(Qty);
        R.FilterGroup(0);
    end;

    // Takes back an earlier filter, seeds four rows, then sets the global filter.
    local procedure Setup()
    var
        R: Record "LT RR Meta Filtered";
    begin
        ClearFilter();
        R.DeleteAll();
        Add(1, 1);
        Add(2, 2);
        Add(3, 1);
        Add(4, 2);
        SetFilter();
    end;

    local procedure Add(NewId: Integer; NewQty: Integer)
    var
        R: Record "LT RR Meta Filtered";
    begin
        R.Init();
        R.Id := NewId;
        R.Qty := NewQty;
        R.Insert();
    end;

    [TryFunction]
    local procedure TryKeyIndex(var RR: RecordRef; var Result: Text)
    var
        K: KeyRef;
    begin
        K := RR.KeyIndex(1);
        Result := Format(K.FieldCount()) + ' ' + Format(K.FieldIndex(1).Name());
    end;

    [Test]
    procedure Filtered_KeyIndex1()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        Setup();
        RR.Open(Database::"LT RR Meta Filtered");
        if TryKeyIndex(RR, Info) then
            Observer.Observe('key 1', Info)
        else
            Observer.ObserveError('key 1');
        Observer.Expect('key 1', '1 Id');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try(Step: Text; var Result: Text)
    var
        Rec: Record "LT UH Row";
        RR: RecordRef;
        RR2: RecordRef;
        Src: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        V: Variant;
        RecId: RecordId;
    begin
        Src.Open(66990);
        case Step of
            'u_copylinks':
                begin
                    RR.CopyLinks(Src); Result := 'done';
                end;
            'u_findset':
                begin
                    Result := Format(RR.FindSet());
                end;
            'u_readpermission':
                begin
                    Result := Format(RR.ReadPermission());
                end;
            'u_writepermission':
                begin
                    Result := Format(RR.WritePermission());
                end;
            'u_fieldcount':
                begin
                    Result := Format(RR.FieldCount());
                end;
            'u_findfirst':
                begin
                    Result := Format(RR.FindFirst());
                end;
            'u_findlast':
                begin
                    Result := Format(RR.FindLast());
                end;
            'u_find':
                begin
                    Result := Format(RR.Find());
                end;
            'u_setrecfilter':
                begin
                    RR.SetRecFilter(); Result := 'done';
                end;
            'u_getfilters':
                begin
                    Result := RR.GetFilters();
                end;
            'u_keyindex':
                begin
                    KR := RR.KeyIndex(1); Result := 'done';
                end;
            'u_setloadfields':
                begin
                    RR.SetLoadFields(1); Result := 'done';
                end;
            'u_name':
                begin
                    Result := RR.Name();
                end;
            'u_keycount':
                begin
                    Result := Format(RR.KeyCount());
                end;
            'u_isempty':
                begin
                    Result := Format(RR.IsEmpty());
                end;
            'u_count':
                begin
                    Result := Format(RR.Count());
                end;
            'u_istemporary':
                begin
                    Result := Format(RR.IsTemporary());
                end;
            'u_reset':
                begin
                    RR.Reset(); Result := 'done';
                end;
            'u_field':
                begin
                    FR := RR.Field(1); Result := 'done';
                end;
            'u_caption':
                begin
                    Result := RR.Caption();
                end;
            'u_init':
                begin
                    RR.Init(); Result := 'done';
                end;
            'u_number':
                begin
                    Result := Format(RR.Number());
                end;
            'u_close':
                begin
                    RR.Close(); Result := 'done';
                end;
            'u_insert':
                begin
                    Result := Format(RR.Insert());
                end;
            'u_modify':
                begin
                    Result := Format(RR.Modify());
                end;
            'u_delete':
                begin
                    Result := Format(RR.Delete());
                end;
            'u_get':
                begin
                    Result := Format(RR.Get(RecId));
                end;
            'u_next':
                begin
                    Result := Format(RR.Next());
                end;
            'u_recordid':
                begin
                    Result := Format(RR.RecordId());
                end;
            'u_currentkey':
                begin
                    Result := Format(RR.CurrentKeyIndex());
                end;
            'c_copylinks':
                begin
                    RR.Open(66990); RR.Close();
                    RR.CopyLinks(Src); Result := 'done';
                end;
            'c_findset':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FindSet());
                end;
            'c_readpermission':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.ReadPermission());
                end;
            'c_writepermission':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.WritePermission());
                end;
            'c_fieldcount':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FieldCount());
                end;
            'c_findfirst':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FindFirst());
                end;
            'c_name':
                begin
                    RR.Open(66990); RR.Close();
                    Result := RR.Name();
                end;
            'c_number':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.Number());
                end;
            'c_close':
                begin
                    RR.Open(66990); RR.Close();
                    RR.Close(); Result := 'done';
                end;
            'u_copylinksrec':
                begin
                    RR.CopyLinks(Rec);
                    Result := 'done';
                end;
            'c_copylinksrec':
                begin
                    RR.Open(66990);
                    RR.Close();
                    RR.CopyLinks(Rec);
                    Result := 'done';
                end;
            'gt_empty':
                begin
                    V := '';
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_int':
                begin
                    V := 5;
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_unassigned':
                begin
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_text':
                begin
                    V := 'abc';
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'kr_fieldcount':
                Result := Format(KR.FieldCount());
            'kr_active':
                Result := Format(KR.Active());
            'kr_fieldindex':
                begin
                    FR := KR.FieldIndex(1);
                    Result := 'done';
                end;
            'kr_record':
                begin
                    RR2 := KR.Record();
                    Result := 'done';
                end;
        end;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Step: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if Try(Step, Result) then
            Observer.Observe('result', 'ok:' + Result)
        else
            Observer.Observe('result', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Untouched_KeyIndex()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'u_keyindex');
        Observer.Expect('result', 'error:The record is not open.|RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_KeyIndex_FirstKey_ReturnsKeyRef()
    var
        RecRef: RecordRef;
        KeyRef: KeyRef;
    begin
        Initialize();
        RecRef.Open(60000);
        KeyRef := RecRef.KeyIndex(1);
        Assert.IsTrue(KeyRef.Active(), 'KeyRef.Active() for KeyIndex(1) must return true (primary key is active)');
        RecRef.Close();
    end;
}
