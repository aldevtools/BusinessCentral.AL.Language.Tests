// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-istemporary-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000)
// BC versions: 27.0+
//
// CLAIM UNDER TEST: for a typed Record target, IsTemporary follows the VARIABLE's declaration, not
// the source: boxing a record into a Variant and unboxing it keeps the temporary flag the TARGET
// variable was declared with — a temporary-declared target stays temporary, a non-temporary-declared
// target stays persistent, whatever the source was. A RecordRef has no such declaration, so it takes
// the flag from the Variant: GetTable from a Variant that holds a temporary record yields a
// TEMPORARY RecordRef.
//
// Passing the Variant BY VALUE into a procedure adds nothing: the callee's GetTable still yields a
// temporary RecordRef. The contrast is a temporary RECORD passed by value into a non-temporary
// parameter, which is not temporary in the callee because the parameter's declaration wins.
//
// Measured on W1 sandboxes BC 27.0 (27.0.38460.56409), 28.5 (28.5.54151.56408) and 29.0
// (29.0.54011.55816): every assertion holds unchanged on all three, so no version guard.

codeunit 69502 "Test RecVariant IsTemporary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Temp_Via_Variant_To_TempVar_StaysTemporary()
    // CLAIM: temporary source -> Variant -> temporary-declared target is still temporary.
    var
        TempSrc: Record "ALT Universal" temporary;
        TempDst: Record "ALT Universal" temporary;
        V: Variant;
    begin
        Initialize();
        TempSrc."Entry No." := 1;
        TempSrc.Insert();

        V := TempSrc;
        TempDst := V;

        Assert.IsTrue(TempDst.IsTemporary(), 'a temporary-declared target must stay temporary after the Variant round trip');
    end;

    [Test]
    procedure Temp_Via_Variant_To_NonTempVar_IsNotTemporary()
    // CLAIM: temporary source -> Variant -> non-temporary-declared target is NOT temporary.
    var
        TempSrc: Record "ALT Universal" temporary;
        NonTempDst: Record "ALT Universal";
        V: Variant;
    begin
        Initialize();
        TempSrc."Entry No." := 1;
        TempSrc.Insert();

        V := TempSrc;
        NonTempDst := V;

        Assert.IsFalse(NonTempDst.IsTemporary(), 'a non-temporary-declared target must NOT become temporary through a Variant — the declaration wins');
    end;

    [Test]
    procedure Temp_Via_Variant_GetTable_RecordRefIsTemporary()
    // CLAIM: GetTable from a Variant holding a temporary record yields a TEMPORARY RecordRef —
    //        the temporary flag is carried inside the Variant.
    var
        TempSrc: Record "ALT Universal" temporary;
        RecRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        TempSrc."Entry No." := 1;
        TempSrc.Insert();

        V := TempSrc;
        RecRef.GetTable(V);

        Assert.IsTrue(RecRef.IsTemporary(), 'GetTable(Variant) carries the temporary flag — the RecordRef IS temporary');
        RecRef.Close();
    end;

    [Test]
    procedure NonTemp_Via_Variant_To_TempVar_StaysTemporary()
    // CLAIM: a non-temporary source -> Variant -> temporary-declared target is still temporary.
    var
        NonTempSrc: Record "ALT Universal";
        TempDst: Record "ALT Universal" temporary;
        V: Variant;
    begin
        Initialize();
        NonTempSrc."Entry No." := 1;

        V := NonTempSrc;
        TempDst := V;

        Assert.IsTrue(TempDst.IsTemporary(), 'a temporary-declared target must stay temporary even when the source was persistent');
    end;

    [Test]
    procedure Temp_PassedAsVariantByValue_GetTable_IsTemporary()
    // CLAIM: passing the Variant by value into a procedure does NOT strip the temporary flag the
    //        Variant carries — GetTable inside the callee still yields a temporary RecordRef.
    var
        TempSrc: Record "ALT Universal" temporary;
        V: Variant;
    begin
        Initialize();
        TempSrc."Entry No." := 1;
        TempSrc.Insert();
        V := TempSrc;

        Assert.IsTrue(IsTemporaryViaGetTable(V), 'a Variant passed by value keeps the temporary flag — GetTable in the callee yields a temporary RecordRef');
    end;

    [Test]
    procedure Temp_PassedAsRecordByValue_NonTempParam_IsNotTemporary()
    // CLAIM (contrast): a temporary record passed by value into a NON-temporary-declared parameter
    //        is not temporary in the callee — the parameter's declaration wins. This is the
    //        record-level loss the Variant form above is compared against.
    var
        TempSrc: Record "ALT Universal" temporary;
    begin
        Initialize();
        TempSrc."Entry No." := 1;
        TempSrc.Insert();

        Assert.IsFalse(IsTemporaryOfRecordParam(TempSrc), 'a temp record passed by value into a non-temp parameter is not temporary in the callee');
    end;

    local procedure IsTemporaryViaGetTable(V: Variant): Boolean
    var
        RecRef: RecordRef;
        Result: Boolean;
    begin
        RecRef.GetTable(V);
        Result := RecRef.IsTemporary();
        RecRef.Close();
        exit(Result);
    end;

    local procedure IsTemporaryOfRecordParam(Rec: Record "ALT Universal"): Boolean
    begin
        exit(Rec.IsTemporary());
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

    [Test]
    procedure Filtered_IsTemporary()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Info: Text;
    begin
        Setup();
        RR.Open(Database::"LT RR Meta Filtered");
        Observer.Observe('is temporary', Format(RR.IsTemporary()));
        Observer.Expect('is temporary', 'No');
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
    procedure Untouched_IsTemporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'u_istemporary');
        Observer.Expect('result', 'error:The record is not open.|RecordNotOpened');
        Observer.Verify();
    end;
}
