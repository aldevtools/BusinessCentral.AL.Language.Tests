// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 70064, 70065
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: asserterror rollback of writes
// BC versions: 29 (27 and 28 by CI)

codeunit 70069 "LT ErT Rollback"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure InsertThenFail(Id: Integer)
    var
        Log: Record "LT ErT Log";
    begin
        Log.Id := Id;
        Log.Note := 'written';
        Log.Insert();
        Error('fail after insert %1', Id);
    end;

    local procedure ModifyThenFail()
    var
        Log: Record "LT ErT Log";
    begin
        Log.Get(1);
        Log.Note := 'modified';
        Log.Modify();
        Error('fail after modify');
    end;

    local procedure DeleteThenFail()
    var
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Error('fail after deleteall');
    end;

    [Test]
    procedure InsertRolledBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Commit(); // an empty committed state: the asserterror rolls back to it
        asserterror InsertThenFail(1);
        Observer.ObserveError('insertFail');
        Observer.Observe('count', Format(Log.Count()));
        Observer.Expect('insertFail|text', 'fail after insert 1');
        Observer.Expect('insertFail|code', 'Dialog');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyRolledBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Commit(); // an empty committed state: the asserterror rolls back to it
        Log.Id := 1;
        Log.Note := 'orig';
        Log.Insert();
        asserterror ModifyThenFail();
        Observer.ObserveError('modifyFail');
        asserterror Log.Get(1);
        Observer.ObserveError('af66');
        Observer.Observe('note', Log.Note);
        Observer.Expect('modifyFail|text', 'fail after modify');
        Observer.Expect('modifyFail|code', 'Dialog');
        Observer.Expect('af66|text', 'The LT ErT Log does not exist. Identification fields and values: Id=''1''');
        Observer.Expect('af66|code', 'DB:RecordNotFound');
        Observer.Expect('note', 'orig');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteRolledBack()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Commit(); // an empty committed state: the asserterror rolls back to it
        Log.Id := 1;
        Log.Insert();
        Log.Id := 2;
        Log.Insert();
        asserterror DeleteThenFail();
        Observer.ObserveError('deleteFail');
        Observer.Observe('count', Format(Log.Count()));
        Observer.Expect('deleteFail|text', 'fail after deleteall');
        Observer.Expect('deleteFail|code', 'Dialog');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierWritesSurviveAsserterror()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Commit(); // an empty committed state: the asserterror rolls back to it
        Log.Id := 1;
        Log.Insert();
        asserterror InsertThenFail(2);
        Observer.ObserveError('fail');
        Observer.Observe('count', Format(Log.Count()));
        Observer.Observe('hasOne', Format(Log.Get(1)));
        Observer.Observe('hasTwo', Format(Log.Get(2)));
        Observer.Expect('fail|text', 'fail after insert 2');
        Observer.Expect('fail|code', 'Dialog');
        Observer.Expect('count', '0');
        Observer.Expect('hasOne', 'No');
        Observer.Expect('hasTwo', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TwoAsserterrorsInARow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Commit(); // an empty committed state: the asserterror rolls back to it
        asserterror InsertThenFail(1);
        Observer.ObserveError('first');
        asserterror InsertThenFail(1);
        Observer.ObserveError('second');
        Observer.Observe('count', Format(Log.Count()));
        Log.Id := 1;
        Log.Insert();
        Observer.Observe('count2', Format(Log.Count()));
        Observer.Expect('first|text', 'fail after insert 1');
        Observer.Expect('first|code', 'Dialog');
        Observer.Expect('second|text', 'fail after insert 1');
        Observer.Expect('second|code', 'Dialog');
        Observer.Expect('count', '0');
        Observer.Expect('count2', '1');
        Observer.Verify();
    end;

    [Test]
    procedure CommitInsideTest()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Log.Id := 1;
        Log.Insert();
        Commit();
        asserterror InsertThenFail(2);
        Observer.ObserveError('afterCommit');
        Observer.Observe('count', Format(Log.Count()));
        Log.DeleteAll();
        Commit();
        Observer.Observe('afterCleanup', Format(Log.Count()));
        Observer.Expect('afterCommit|text', 'fail after insert 2');
        Observer.Expect('afterCommit|code', 'Dialog');
        Observer.Expect('count', '1');
        Observer.Expect('afterCleanup', '0');
        Observer.Verify();
    end;

    [Test]
    procedure AsserterrorOnPlainRecordOps()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT ErT Log";
    begin
        Log.DeleteAll();
        Log.Id := 1;
        Log.Insert();
        Log.Note := 'dup';
        Log.Insert();
        Observer.Observe('dupInsert', 'no error');
        asserterror Observer.Observe('count', Format(Log.Count()));
        Observer.ObserveError('af155');
        Log.Id := 5;
        asserterror Log.Modify();
        Observer.ObserveError('modifyMissing');
        asserterror Log.Delete();
        Observer.ObserveError('deleteMissing');
        asserterror Log.Get(77);
        Observer.ObserveError('getMissing');
        Observer.Expect('dupInsert', 'no error');
        Observer.Expect('af155|text', 'The record in table LT ErT Log already exists. Identification fields and values: Id=''1''');
        Observer.Expect('af155|code', 'DB:RecordExists');
        Observer.Expect('modifyMissing|text', 'The LT ErT Log does not exist. Identification fields and values: Id=''5''');
        Observer.Expect('modifyMissing|code', 'DB:RecordNotFound');
        Observer.Expect('deleteMissing|text', 'The LT ErT Log does not exist. Identification fields and values: Id=''5''');
        Observer.Expect('deleteMissing|code', 'DB:RecordNotFound');
        Observer.Expect('getMissing|text', 'The LT ErT Log does not exist. Identification fields and values: Id=''77''');
        Observer.Expect('getMissing|code', 'DB:RecordNotFound');
        Observer.Verify();
    end;

    local procedure Forms(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Name + '|true', GetLastErrorText(true));
        Observer.Observe(Name + '|false', GetLastErrorText(false));
        Observer.Observe(Name + '|default', GetLastErrorText());
        Observer.Observe(Name + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    [Test]
    procedure Flag_ErrorWithCustomerArgs()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Text;
        Num: Integer;
    begin
        Cust := 'Contoso Ltd';
        Num := 42;
        asserterror Error('Customer %1', Cust);
        Observer.ObserveError('arg_text');
        asserterror Error('Customer %1', Cust);
        Forms('arg_text', Observer);
        asserterror Error('Customer %1 qty %2', Cust, Num);
        Observer.ObserveError('arg_two');
        asserterror Error('Customer %1 qty %2', Cust, Num);
        Forms('arg_two', Observer);
        asserterror Error('Customer ' + Cust);
        Observer.ObserveError('concat');
        asserterror Error('Customer ' + Cust);
        Forms('concat', Observer);
        asserterror Error('Only literal');
        Observer.ObserveError('literal');
        asserterror Error('Only literal');
        Forms('literal', Observer);
        asserterror Error('Value %1', '');
        Observer.ObserveError('arg_empty');
        asserterror Error('Value %1', '');
        Forms('arg_empty', Observer);
        asserterror Error('Num %1', Num);
        Observer.ObserveError('arg_int');
        asserterror Error('Num %1', Num);
        Forms('arg_int', Observer);
        Observer.Expect('arg_text|text', 'Customer Contoso Ltd');
        Observer.Expect('arg_text|code', 'Dialog');
        Observer.Expect('arg_text|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('arg_text|false', 'Customer Contoso Ltd');
        Observer.Expect('arg_text|default', 'Customer Contoso Ltd');
        Observer.Expect('arg_text|code', 'Dialog');
        Observer.Expect('arg_two|text', 'Customer Contoso Ltd qty 42');
        Observer.Expect('arg_two|code', 'Dialog');
        Observer.Expect('arg_two|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('arg_two|false', 'Customer Contoso Ltd qty 42');
        Observer.Expect('arg_two|default', 'Customer Contoso Ltd qty 42');
        Observer.Expect('arg_two|code', 'Dialog');
        Observer.Expect('concat|text', 'Customer Contoso Ltd');
        Observer.Expect('concat|code', 'Dialog');
        Observer.Expect('concat|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('concat|false', 'Customer Contoso Ltd');
        Observer.Expect('concat|default', 'Customer Contoso Ltd');
        Observer.Expect('concat|code', 'Dialog');
        Observer.Expect('literal|text', 'Only literal');
        Observer.Expect('literal|code', 'Dialog');
        Observer.Expect('literal|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('literal|false', 'Only literal');
        Observer.Expect('literal|default', 'Only literal');
        Observer.Expect('literal|code', 'Dialog');
        Observer.Expect('arg_empty|text', 'Value ');
        Observer.Expect('arg_empty|code', 'Dialog');
        Observer.Expect('arg_empty|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('arg_empty|false', 'Value ');
        Observer.Expect('arg_empty|default', 'Value ');
        Observer.Expect('arg_empty|code', 'Dialog');
        Observer.Expect('arg_int|text', 'Num 42');
        Observer.Expect('arg_int|code', 'Dialog');
        Observer.Expect('arg_int|true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('arg_int|false', 'Num 42');
        Observer.Expect('arg_int|default', 'Num 42');
        Observer.Expect('arg_int|code', 'Dialog');
        Observer.Verify();
    end;

    // Corpus issue 668 item 27 (writer BQ): rows inserted inside a running loop (docs: Find uses paging, FindSet reads the rows at once).
    // LT RcA Main holds No 10..100; the loop inserts No + 5 for every row it reads, starting at the first row, until it has read 30 rows.
    local procedure BqInsertWhileLooping(Mode: Integer): Text
    var
        R: Record "LT RcA Main";
        Added: Record "LT RcA Main";
        Seen: Text;
        Reads: Integer;
        Found: Boolean;
    begin
        Seed.Main();
        case Mode of
            1:
                Found := R.FindSet();
            2:
                Found := R.FindSet(true);
            3:
                Found := R.Find('-');
            4:
                Found := R.FindFirst();
        end;
        if Found then
            repeat
                Reads += 1;
                Seen += Format(R.No) + ' ';
                if R.No mod 10 = 0 then begin
                    Added.Init();
                    Added.No := R.No + 5;
                    Added.Insert();
                end;
            until (R.Next() = 0) or (Reads >= 30);
        exit(Seen + '| reads=' + Format(Reads));
    end;

    [Test]
    procedure Rows_Inserted_Inside_The_Loop_BQ()
    begin
        Observer.Observe('findSet', BqInsertWhileLooping(1));
        Observer.Observe('findSetForUpdate', BqInsertWhileLooping(2));
        Observer.Observe('findMinus', BqInsertWhileLooping(3));
        Observer.Observe('findFirst', BqInsertWhileLooping(4));
        Observer.Expect('findSet', '10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100 105 | reads=20');
        Observer.Expect('findSetForUpdate', '10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100 105 | reads=20');
        Observer.Expect('findMinus', '10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100 105 | reads=20');
        Observer.Expect('findFirst', '10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 85 90 95 100 105 | reads=20');
        Observer.Verify();
    end;

    var
        Seed: Codeunit "LT RcA Seed";
        Observer: Codeunit "Probe Observer";
        ListedTok: Label 'DisableSoapWebServicesOnMicrosoftUIPages', Locked = true;
        UnknownTok: Label 'LTProbeUnknownKey', Locked = true;
        Log: Codeunit "LT PnA TX Log";




    local procedure DateCell(var Observer: Codeunit "Probe Observer"; var Sub: Codeunit "REC RPU Date Sub"; Name: Text; Filter: Text; WithArg: Boolean)
    var
        Row: Record "REC RPU Row";
    begin
        ClearLastError();
        asserterror
        begin
            if WithArg then
                Row.SetFilter("Posting Date", Filter, DMY2Date(2, 1, 2020))
            else
                Row.SetFilter("Posting Date", Filter);
            Error('REC_RPU_FILTER %1', Row.GetFilter("Posting Date"));
        end;
        if GetLastErrorText().StartsWith('REC_RPU_FILTER ') then
            Observer.Observe(Name, 'ok ' + CopyStr(GetLastErrorText(), StrLen('REC_RPU_FILTER ') + 1))
        else begin
            Observer.Observe(Name, 'error');
            Observer.Observe(Name + '|text', GetLastErrorText());
            Observer.Observe(Name + '|code', GetLastErrorCode());
        end;
        Observer.Observe(Name + '|calls', Sub.Take());
        ClearLastError();
    end;

    // MakeDateFilter for an unreadable piece of a Date filter: with placeholders, and with the session language not English.
    [Test]
    procedure MakeDateFilter_PlaceholdersAndLanguage()
    var
        Sub: Codeunit "REC RPU Date Sub";
    begin
        Clear(Observer);
        BindSubscription(Sub);
        DateCell(Observer, Sub, 'english plain', 'abc', false);
        DateCell(Observer, Sub, 'english placeholder or', '%1|abc', true);
        DateCell(Observer, Sub, 'english placeholder range', 'abc..%1', true);
        DateCell(Observer, Sub, 'english placeholder only', '%1', true);
        GlobalLanguage(1031);
        DateCell(Observer, Sub, 'german plain', 'abc', false);
        DateCell(Observer, Sub, 'german placeholder or', '%1|abc', true);
        GlobalLanguage(1033);
        UnbindSubscription(Sub);
        Observer.Expect('english plain', 'ok 12/31/20');
        Observer.Expect('english plain|calls', '[abc]');
        Observer.Expect('english placeholder or', 'ok 01/02/20|12/31/20');
        Observer.Expect('english placeholder or|calls', '[abc]');
        Observer.Expect('english placeholder range', 'ok 12/31/20..01/02/20');
        Observer.Expect('english placeholder range|calls', '[abc]');
        Observer.Expect('english placeholder only', 'ok 01/02/20');
        Observer.Expect('english placeholder only|calls', '');
        Observer.Expect('german plain', 'ok 12/31/20');
        Observer.Expect('german plain|calls', '[abc]');
        Observer.Expect('german placeholder or', 'ok 01/02/20|12/31/20');
        Observer.Expect('german placeholder or|calls', '[abc]');
        Observer.Verify();
    end;

    local procedure AddTxt(Id: Integer; Txt: Text[30])
    var
        R: Record "W4 Flt Row";
    begin
        R.Id := Id;
        R.Txt := Txt;
        R.Insert();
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

    [Test]
    procedure BlankOnlyFilterValues_MatchOnlyBlankRows()
    var
        R: Record "W4 Flt Row";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        AddTxt(1, '');
        AddTxt(2, ' ');
        AddTxt(3, '  ');
        AddTxt(4, 'a');
        AddTxt(5, ' a');
        R.SetRange(Txt, ' ');
        Observer.Observe('setrange_one_space_ids', Ids(R));
        R.Reset();
        R.SetRange(Txt, '  ');
        Observer.Observe('setrange_two_spaces_ids', Ids(R));
        R.Reset();
        R.SetFilter(Txt, '<>%1', ' ');
        Observer.Observe('setfilter_ne_space_ids', Ids(R));
        R.Reset();
        R.SetFilter(Txt, ' a');
        Observer.Observe('setfilter_leading_space_a_filters', '[' + R.GetFilters() + ']');
        Observer.Observe('setfilter_leading_space_a_ids', Ids(R));
        R.Reset();
        R.SetRange(Txt, ' a');
        Observer.Observe('setrange_leading_space_a_filters', '[' + R.GetFilters() + ']');
        R.Reset();
        R.DeleteAll();
        Observer.Expect('setrange_one_space_ids', '1,2,3,');
        Observer.Expect('setrange_two_spaces_ids', '1,2,3,');
        Observer.Expect('setfilter_ne_space_ids', '4,5,');
        Observer.Expect('setfilter_leading_space_a_filters', '[Txt: a]');
        Observer.Expect('setfilter_leading_space_a_ids', '4,');
        Observer.Expect('setrange_leading_space_a_filters', '[Txt: '' a'']');
        Observer.Verify();
    end;

    local procedure GetText(KeyId: Text[50]): Text
    var
        FeatureKey: Record "Feature Key";
    begin
        if not FeatureKey.Get(KeyId) then
            exit('No');
        exit('Yes id=' + FeatureKey.ID + ' enabled=' + Format(FeatureKey.Enabled) + ' description empty=' + Format(FeatureKey.Description = ''));
    end;

    // Runs after the tests above (declaration order): is a row an earlier test inserted still there?
    [Test]
    procedure FK_Zz_InsertedRowsInALaterTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('get LTProbeUnknownKey', GetText(UnknownTok));
        Observer.Observe('get LTProbeUnknownKey2', GetText('LTProbeUnknownKey2'));
        Observer.Observe('get listed', GetText(ListedTok));
        Observer.Expect('get LTProbeUnknownKey', 'No');
        Observer.Expect('get LTProbeUnknownKey2', 'No');
        Observer.Expect('get listed', 'Yes id=DisableSoapWebServicesOnMicrosoftUIPages enabled=All Users description empty=No');
        Observer.Verify();
    end;

    [Test]
    procedure TwoExtensions_SameTrigger()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnA TX2";
    begin
        R.DeleteAll(false);
        Log.Reset();
        R.Code := 'A';
        R.Insert(true);
        Observer.Observe('insert-true', Log.Get());
        Log.Reset();
        R.Code := 'B';
        R.Insert(false);
        Observer.Observe('insert-false', Log.Get());
        Log.Reset();
        R.Val := 1;
        R.Modify(true);
        Observer.Observe('modify-true', Log.Get());
        Log.Reset();
        R.Val := 2;
        R.Modify(false);
        Observer.Observe('modify-false', Log.Get());
        Observer.Expect('insert-true', 'base2-insert;extA-insert;extB-insert');
        Observer.Expect('insert-false', '');
        Observer.Expect('modify-true', 'base2-modify;extA-modify;extB-modify');
        Observer.Expect('modify-false', '');
        Observer.Verify();
    end;
}
