// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), enums of OjT71038.al, own table 71044, self-contained test codeunit 71045
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Enum as table field: default, Init, Insert, Validate, filters, TestField, invalid ordinal
// BC versions: 29 (27 and 28 by CI)

table 71044 "LT OjT Enum Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Col; Enum "LT OjT Color") { }
        field(3; NoZ; Enum "LT OjT NoZero") { }
        field(4; Blk; Enum "LT OjT BlankName") { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByCol; Col) { }
    }
}

codeunit 71045 "LT OjT Enum Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Field_DefaultAndInit()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OjT Enum Rec";
    begin
        Rec.DeleteAll();
        Observer.Observe('new.col', Format(Rec.Col) + '|' + Format(Rec.Col, 0, 2));
        Observer.Observe('new.noz', '[' + Format(Rec.NoZ) + ']|' + Format(Rec.NoZ, 0, 2));
        Observer.Observe('new.blk', '[' + Format(Rec.Blk) + ']|' + Format(Rec.Blk, 0, 2));
        Rec.Col := Enum::"LT OjT Color"::Yellow;
        Rec.Init();
        Observer.Observe('init.col', Format(Rec.Col, 0, 2));
        Rec.Col := Enum::"LT OjT Color"::Yellow;
        Rec."No." := 1;
        Rec.Insert();
        Observer.Observe('count', Format(Rec.Count()));
        Rec.Reset();
        Rec.Get(1);
        Observer.Observe('got.col', Format(Rec.Col) + '|' + Format(Rec.Col, 0, 2));
        Clear(Rec);
        Observer.Observe('cleared.col', Format(Rec.Col, 0, 2));
        Observer.Expect('new.col', 'Red|0');
        Observer.Expect('new.noz', '[0]|0');
        Observer.Expect('new.blk', '[ ]|0');
        Observer.Expect('init.col', '0');
        Observer.Expect('count', '1');
        Observer.Expect('got.col', 'Sunny|10');
        Observer.Expect('cleared.col', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Field_InsertModifyRead()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OjT Enum Rec";
    begin
        Rec.DeleteAll();
        Rec."No." := 1;
        Rec.Col := Enum::"LT OjT Color"::Green;
        Rec.NoZ := Enum::"LT OjT NoZero"::Two;
        Rec.Blk := Enum::"LT OjT BlankName"::Three;
        Rec.Insert();
        Rec.Get(1);
        Observer.Observe('col', Format(Rec.Col));
        Observer.Observe('noz', Format(Rec.NoZ));
        Observer.Observe('blk', Format(Rec.Blk));
        Rec.Col := Enum::"LT OjT Color"::"Dark Blue";
        Rec.Modify();
        Rec.Get(1);
        Observer.Observe('modified', Format(Rec.Col, 0, 2));
        Observer.Observe('colOp', Format(Rec.Col = Rec.Col::"Dark Blue"));
        Observer.Observe('colOpNe', Format(Rec.Col = Rec.Col::Red));
        Observer.Expect('col', 'Green Caption');
        Observer.Expect('noz', 'Two');
        Observer.Expect('blk', 'Three');
        Observer.Expect('modified', '5');
        Observer.Expect('colOp', 'Yes');
        Observer.Expect('colOpNe', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Field_FilterAndCount()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OjT Enum Rec";
        i: Integer;
    begin
        Rec.DeleteAll();
        for i := 1 to 6 do begin
            Rec.Init();
            Rec."No." := i;
            Rec.Col := Enum::"LT OjT Color".FromInteger(i mod 2);
            Rec.Insert();
        end;
        Rec."No." := 7;
        Rec.Col := Enum::"LT OjT Color"::Yellow;
        Rec.Insert();
        Rec.SetRange(Col, Enum::"LT OjT Color"::Red);
        Observer.Observe('red', Format(Rec.Count()));
        Observer.Observe('redFilter', Rec.GetFilter(Col));
        Rec.SetRange(Col, Enum::"LT OjT Color"::Green);
        Observer.Observe('green', Format(Rec.Count()));
        Rec.SetFilter(Col, '%1|%2', Enum::"LT OjT Color"::Green, Enum::"LT OjT Color"::Yellow);
        Observer.Observe('greenOrYellow', Format(Rec.Count()));
        Observer.Observe('greenOrYellowFilter', Rec.GetFilter(Col));
        Rec.SetFilter(Col, 'Yellow');
        Observer.Observe('byName', Format(Rec.Count()));
        Rec.SetFilter(Col, 'Navy');
        Observer.Observe('byCaption', Format(Rec.Count()));
        Rec.SetFilter(Col, '1');
        Observer.Observe('byOrdinal', Format(Rec.Count()));
        Rec.SetFilter(Col, '0..1');
        Observer.Observe('range01', Format(Rec.Count()));
        Rec.SetFilter(Col, '>=Green');
        Observer.Observe('geGreen', Format(Rec.Count()));
        Rec.Reset();
        Rec.SetCurrentKey(Col);
        Rec.FindLast();
        Observer.Observe('lastByCol', Format(Rec.Col, 0, 2));
        Rec.FindFirst();
        Observer.Observe('firstByCol', Format(Rec.Col, 0, 2));
        Observer.Expect('red', '3');
        Observer.Expect('redFilter', 'Red');
        Observer.Expect('green', '3');
        Observer.Expect('greenOrYellow', '4');
        Observer.Expect('greenOrYellowFilter', 'Green Caption|Sunny');
        Observer.Expect('byName', '1');
        Observer.Expect('byCaption', '0');
        Observer.Expect('byOrdinal', '3');
        Observer.Expect('range01', '6');
        Observer.Expect('geGreen', '4');
        Observer.Expect('lastByCol', '10');
        Observer.Expect('firstByCol', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Field_TestField()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OjT Enum Rec";
    begin
        Rec.DeleteAll();
        Rec.Col := Enum::"LT OjT Color"::Green;
        Rec.TestField(Col, Enum::"LT OjT Color"::Green);
        Observer.Observe('ok', 'passed');
        asserterror Rec.TestField(Col, Enum::"LT OjT Color"::Red);
        Observer.ObserveError('wrong');
        Rec.TestField(Col);
        Observer.Observe('nonDefault', 'no error');
        Rec.Col := Enum::"LT OjT Color"::Red;
        asserterror Rec.TestField(Col);
        Observer.ObserveError('defaultValue');
        asserterror Rec.TestField(NoZ);
        Observer.ObserveError('noZero');
        Observer.Expect('ok', 'passed');
        Observer.Expect('wrong|text', 'Col must be equal to ''Red''  in LT OjT Enum Rec: No.=0. Current value is ''Green Caption''.');
        Observer.Expect('wrong|code', 'TestField');
        Observer.Expect('nonDefault', 'no error');
        Observer.Expect('defaultValue|text', 'Col must not be Red in LT OjT Enum Rec: No.=0');
        Observer.Expect('defaultValue|code', 'TestField');
        Observer.Expect('noZero|text', 'NoZ must not be 0 in LT OjT Enum Rec: No.=0');
        Observer.Expect('noZero|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure Field_FieldRefAndEvaluate()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OjT Enum Rec";
        RecRef: RecordRef;
        FRef: FieldRef;
        Ok: Boolean;
    begin
        Rec.DeleteAll();
        Rec."No." := 1;
        Rec.Col := Enum::"LT OjT Color"::"Dark Blue";
        Rec.Insert();
        RecRef.GetTable(Rec);
        FRef := RecRef.Field(Rec.FieldNo(Col));
        Observer.Observe('format', Format(FRef.Value));
        Observer.Observe('type', Format(FRef.Type));
        Observer.Observe('class', Format(FRef.Class));
        Ok := Evaluate(Rec.Col, 'Yellow');
        Observer.Observe('evalField', Format(Ok) + '|' + Format(Rec.Col, 0, 2));
        FRef.Validate(Enum::"LT OjT Color"::Red);
        Observer.Observe('validateRef', Format(FRef.Value));
        Observer.Expect('format', 'Navy');
        Observer.Expect('type', 'Option');
        Observer.Expect('class', 'Normal');
        Observer.Expect('evalField', 'Yes|10');
        Observer.Expect('validateRef', 'Red');
        Observer.Verify();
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
    procedure SystemFields_FieldRefs()
    var
        Rec: Record "LT DbT Sys";
        RecRef: RecordRef;
        FRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        Rec.Get(1);
        RecRef.GetTable(Rec);
        FRef := RecRef.Field(RecRef.SystemIdNo());
        Observer.Observe('systemid via recref', Format(Format(FRef.Value) = Format(Rec.SystemId)));
        Observer.Observe('systemid field type', Format(FRef.Type));
        Observer.Observe('createdat via recref', Format(RecRef.Field(RecRef.SystemCreatedAtNo()).Type));
        Observer.Observe('modifiedat via recref', Format(RecRef.Field(RecRef.SystemModifiedAtNo()).Type));
        Observer.Observe('createdby via recref', Format(RecRef.Field(RecRef.SystemCreatedByNo()).Type));
        Observer.Observe('modifiedby via recref', Format(RecRef.Field(RecRef.SystemModifiedByNo()).Type));
        Observer.Expect('systemid via recref', 'Yes');
        Observer.Expect('systemid field type', 'GUID');
        Observer.Expect('createdat via recref', 'DateTime');
        Observer.Expect('modifiedat via recref', 'DateTime');
        Observer.Expect('createdby via recref', 'GUID');
        Observer.Expect('modifiedby via recref', 'GUID');
        Observer.Verify();
    end;

    local procedure Ids(var R: Record "W4 Flt Row"): Text
    var
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += Format(R.Id) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    // ---- md:979 ----
    local procedure SeedDateFormulas()
    var
        R: Record "W4 Flt Row";
        D: DateFormula;
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Insert();
        Evaluate(D, '1M');
        R.Id := 2;
        R.Df := D;
        R.Insert();
        Evaluate(D, '<CM>');
        R.Id := 3;
        R.Df := D;
        R.Insert();
    end;

    [TryFunction]
    local procedure TryDfFilter(var R: Record "W4 Flt Row"; Filter: Text)
    begin
        R.SetFilter(Df, Filter);
    end;

    local procedure DfOutcome(var Observer: Codeunit "Probe Observer"; Name: Text; Filter: Text)
    var
        R: Record "W4 Flt Row";
    begin
        if TryDfFilter(R, Filter) then
            Observer.Observe(Name, 'filter=[' + R.GetFilter(Df) + '] ids=' + Ids(R))
        else begin
            Observer.Observe(Name, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
    end;

    // Rows: 1 empty DateFormula, 2 '1M', 3 '<CM>'.
    [Test]
    procedure DateFormulaField_TextFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedDateFormulas();
        DfOutcome(Observer, 'empty_quotes', '''''');
        DfOutcome(Observer, 'ne_empty_quotes', '<>''''');
        DfOutcome(Observer, 'text_1M', '1M');
        DfOutcome(Observer, 'text_angle_1M', '<1M>');
        DfOutcome(Observer, 'text_CM', 'CM');
        DfOutcome(Observer, 'text_angle_CM', '<CM>');
        DfOutcome(Observer, 'text_star', '*');
        Observer.Expect('empty_quotes', 'filter=[''''] ids=1,');
        Observer.Expect('ne_empty_quotes', 'filter=[<>''''] ids=2,3,');
        Observer.Expect('text_1M', 'filter=[1M] ids=2,');
        Observer.Expect('text_angle_1M', 'error:The filter "<1M>" is not valid for the Df field on the W4 Flt Row table. An error occurred while interpreting the filter: Did not expect ''>''.\\For more information, see https://go.microsoft.com/fwlink/?linkid=2158058.|Filter:CSide');
        Observer.Expect('text_CM', 'filter=[CM] ids=3,');
        Observer.Expect('text_angle_CM', 'error:The filter "<CM>" is not valid for the Df field on the W4 Flt Row table. An error occurred while interpreting the filter: Did not expect ''>''.\\For more information, see https://go.microsoft.com/fwlink/?linkid=2158058.|Filter:CSide');
        Observer.Expect('text_star', 'filter=[''''] ids=1,');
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
    procedure Untouched_Field()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'u_field');
        Observer.Expect('result', 'error:The record is not open.|RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure T4_TestPageSetValue_FieldWithOnValidate()
    var
        R: Record "SAO T4 Three";
        Card: TestPage "SAO T4 Card";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        R.Init();
        R.Code := 'A';
        R.Insert(false);
        Card.OpenEdit();
        Card.GoToRecord(R);
        Log.Reset();
        Card.Watched.SetValue('new');
        Observer.Observe('log', Log.Get());
        Card.Close();
        Observer.Expect('log', '63016-before;63017-before;63018-before;base-validate;63016-after;63017-after;63018-after');
        Observer.Verify();
    end;

    var
        Log: Codeunit "SAO Log";
}
