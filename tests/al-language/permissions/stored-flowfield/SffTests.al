// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935); SffObjects.al; Permissions Mock (131006) from the
// dependency.
// Fact (al-runner issues 12173 and 12174): the assigned set gives no read on the CalcFormula table and none on User. A FlowField
// filter on a stored record is applied by the record, RecordRef and table-code reads below, while CalcFields is refused. The
// User Name FlowField of a stored Access Control record is calculated by CalcFields and FieldRef.CalcField. Inserting a temporary Access Control record of the
// session user is refused.
// Result: BC 27.5, 28.5 and 29.0 agree.
// #2856 (TffRouteTests.al) asserts the same stored Access Control CalcFields and temporary insert; they are the controls here.
// FindLast and IsEmpty answer here as they would without the filter, so only their being accepted is shown.
// Not measured: page code, the value an auto-calculated User Name holds, a permission set with a license cap, other system tables.
// BC versions: 27, 28, 29

codeunit 69998 "LT SFF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Y19Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";
        Got: Text;
        MyName: Text;

    // CLAIM: CalcFields and FieldRef.CalcField of a stored record are refused without read on the CalcFormula table.
    [Test]
    procedure CalcFieldsWithoutReadOnTheSourceIsRefused()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('perm', 1);
        RunCase('calcfields', 2);
        RunCase('fieldref_calcfield', 20);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('perm', 'No');
        Observer.Expect('calcfields|text', 'Sorry, the current permissions prevented the action. (TableData 69999 LT SFF Child IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('calcfields|code', 'DB:ClientReadDenied');
        Observer.Expect('fieldref_calcfield|text', 'Sorry, the current permissions prevented the action. (TableData 69999 LT SFF Child IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('fieldref_calcfield|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // CLAIM: Count, CountApprox, Find, FindFirst, FindSet and Next apply a FlowField filter without that read; FindLast and IsEmpty are not refused.
    [Test]
    procedure RecordMethodsAcceptAFlowFieldFilter()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('count', 3);
        RunCase('findfirst', 4);
        RunCase('findset', 5);
        RunCase('findlast', 6);
        RunCase('find', 7);
        RunCase('isempty', 8);
        RunCase('countapprox', 9);
        RunCase('next', 19);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('count', '1');
        Observer.Expect('findfirst', 'Yes 2');
        Observer.Expect('findset', 'Yes 2');
        Observer.Expect('findlast', 'Yes 2');
        Observer.Expect('find', 'Yes 2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('countapprox', '1');
        Observer.Expect('next', '0');
        Observer.Verify();
    end;

    // CLAIM: RecordRef.Count, RecordRef.FindFirst and FindSet in a table procedure apply a FlowField filter without that read.
    [Test]
    procedure RecordRefAndTableCodeAcceptAFlowFieldFilter()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('recref_count', 10);
        RunCase('recref_findfirst', 11);
        RunCase('table_findset', 16);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('recref_count', '1');
        Observer.Expect('recref_findfirst', 'Yes 2');
        Observer.Expect('table_findset', 'Yes 2');
        Observer.Verify();
    end;

    // CLAIM: Count applies an Exist filter, and counts 0 when no row matches or the CalcFormula table is empty.
    [Test]
    procedure ExistFilterAndNoMatchCountWithoutRead()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('count_exist', 12);
        RunCase('count_no_match', 13);
        RunCase('count_no_child_rows', 14);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('count_exist', '1');
        Observer.Expect('count_no_match', '0');
        Observer.Expect('count_no_child_rows', '0');
        Observer.Verify();
    end;

    // CLAIM: CalcFields and FieldRef.CalcField calculate the User Name of a stored Access Control record without read on User; reading the record with it set to auto-calculate is not refused.
    [Test]
    procedure StoredAccessControlReadsUserNameWithoutReadOnUser()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('user_perm', 101);
        RunCase('user_row', 102);
        RunCase('ac_calcfields', 103);
        RunCase('ac_fieldref', 104);
        RunCase('ac_autocalc_findfirst', 105);
        RunCase('ac_findfirst', 116);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('user_perm', 'No');
        Observer.Expect('user_row', 'Yes');
        Observer.Expect('ac_calcfields', 'Yes');
        Observer.Expect('ac_fieldref', 'Yes');
        Observer.Expect('ac_autocalc_findfirst', 'Yes');
        Observer.Expect('ac_findfirst', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: Inserting a temporary Access Control record of the session user is refused without read on User; an empty or other user id inserts.
    [Test]
    procedure TemporaryAccessControlInsertOfTheSessionUserIsRefused()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('ac_temp_insert', 106);
        RunCase('ac_temp_insert_null_user', 107);
        RunCase('ac_temp_insert_other_user', 108);
        RunCase('ac_temp_insert_trigger', 109);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('ac_temp_insert|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: Base Application)');
        Observer.Expect('ac_temp_insert|code', 'DB:ClientReadDenied');
        Observer.Expect('ac_temp_insert_null_user', 'inserted');
        Observer.Expect('ac_temp_insert_other_user', 'inserted');
        Observer.Expect('ac_temp_insert_trigger|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: Base Application)');
        Observer.Expect('ac_temp_insert_trigger|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // CLAIM: DeleteAll, Validate and FieldRef.CalcField of a temporary Access Control record run without read on User.
    [Test]
    procedure TemporaryAccessControlWithoutInsertRuns()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('ac_temp_delete_all', 110);
        RunCase('ac_temp_validate', 111);
        RunCase('ac_temp_fieldref', 112);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('ac_temp_delete_all', 'deleted');
        Observer.Expect('ac_temp_validate', 'validated');
        Observer.Expect('ac_temp_fieldref', 'Yes');
        Observer.Verify();
    end;

    // CLAIM: A temporary Page Data Personalization record inserts and calculates User ID without read on User.
    [Test]
    procedure TemporaryPersonalizationInsertsAndCalculatesWithoutReadOnUser()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('pdp_temp_insert', 113);
        RunCase('pdp_fieldref', 115);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Expect('pdp_temp_insert', 'inserted');
        Observer.Expect('pdp_fieldref', 'Yes');
        Observer.Verify();
    end;

    local procedure RunCase(Name: Text; Which: Integer)
    begin
        Mock.ClearAssignments();
        // Id 2 has children with amounts 5 and 7; id 1 has none, so a filter that is not applied finds id 1.
        Seed(Which <> 14);
        Got := 'not run';
        Mock.Set('LT SFF Parent R');
        if TryOp(Which) then
            Observer.Observe(Name, Got)
        else
            Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    local procedure Seed(WithChildren: Boolean)
    var
        Parent: Record "LT SFF Parent";
        Child: Record "LT SFF Child";
        User: Record User;
    begin
        MyName := 'no user row';
        if User.Get(UserSecurityId()) then
            MyName := User."User Name";
        Cleanup();
        Parent.Id := 1;
        Parent.Insert();
        Parent.Id := 2;
        Parent.Insert();
        if not WithChildren then
            exit;
        Child.Id := 1;
        Child.ParentId := 2;
        Child.Amount := 5;
        Child.Insert();
        Child.Id := 2;
        Child.Amount := 7;
        Child.Insert();
    end;

    local procedure Cleanup()
    var
        Parent: Record "LT SFF Parent";
        Child: Record "LT SFF Child";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
    end;

    [TryFunction]
    local procedure TryOp(Which: Integer)
    var
        Parent: Record "LT SFF Parent";
        Child: Record "LT SFF Child";
        User: Record User;
        Access: Record "Access Control";
        TempAccess: Record "Access Control" temporary;
        TempPersonalization: Record "Page Data Personalization" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        case Which of
            1:
                Got := Format(Child.ReadPermission());
            2:
                begin
                    Parent.Get(2);
                    Parent.CalcFields(SumAmount);
                    Got := Format(Parent.SumAmount);
                end;
            3:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.Count());
                end;
            4:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.FindFirst()) + ' ' + Format(Parent.Id);
                end;
            5:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.FindSet()) + ' ' + Format(Parent.Id);
                end;
            6:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.FindLast()) + ' ' + Format(Parent.Id);
                end;
            7:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.Find('-')) + ' ' + Format(Parent.Id);
                end;
            8:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.IsEmpty());
                end;
            9:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.CountApprox());
                end;
            10, 11:
                begin
                    RecRef.Open(Database::"LT SFF Parent");
                    RecRef.Field(2).SetFilter('>11');
                    if Which = 10 then
                        Got := Format(RecRef.Count())
                    else
                        Got := Format(RecRef.FindFirst()) + ' ' + Format(RecRef.Field(1).Value);
                end;
            12:
                begin
                    Parent.SetRange(HasChild, true);
                    Got := Format(Parent.Count());
                end;
            13:
                begin
                    Parent.SetFilter(SumAmount, '>100');
                    Got := Format(Parent.Count());
                end;
            14:
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Got := Format(Parent.Count());
                end;
            16:
                Got := Parent.FindSetHere();
            19:
                begin
                    Parent.SetFilter(SumAmount, '<>0');
                    Parent.FindSet();
                    Got := Format(Parent.Next());
                end;
            20:
                begin
                    Parent.Get(2);
                    RecRef.GetTable(Parent);
                    FldRef := RecRef.Field(2);
                    FldRef.CalcField();
                    Got := Format(FldRef.Value);
                end;
            101:
                Got := Format(User.ReadPermission());
            102:
                Got := Format((MyName <> 'no user row') and (MyName <> ''));
            103:
                begin
                    Access."User Security ID" := UserSecurityId();
                    Access.CalcFields("User Name");
                    Got := Format(Access."User Name" = MyName);
                end;
            104:
                begin
                    Access."User Security ID" := UserSecurityId();
                    RecRef.GetTable(Access);
                    FldRef := RecRef.Field(Access.FieldNo("User Name"));
                    FldRef.CalcField();
                    Got := Format(Format(FldRef.Value) = MyName);
                end;
            105:
                begin
                    Access.SetAutoCalcFields("User Name");
                    Access.SetRange("User Security ID", UserSecurityId());
                    Got := Format(Access.FindFirst());
                end;
            106:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    TempAccess."Role ID" := 'LT SFF';
                    TempAccess.Insert();
                    Got := 'inserted';
                end;
            107:
                begin
                    TempAccess."Role ID" := 'LT SFF';
                    TempAccess.Insert();
                    Got := 'inserted';
                end;
            108:
                begin
                    TempAccess."User Security ID" := CreateGuid();
                    TempAccess."Role ID" := 'LT SFF';
                    TempAccess.Insert();
                    Got := 'inserted';
                end;
            109:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    TempAccess."Role ID" := 'LT SFF';
                    TempAccess.Insert(true);
                    Got := 'inserted';
                end;
            110:
                begin
                    TempAccess.DeleteAll();
                    Got := 'deleted';
                end;
            111:
                begin
                    TempAccess.Validate("User Security ID", UserSecurityId());
                    Got := 'validated';
                end;
            112:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    RecRef.GetTable(TempAccess);
                    FldRef := RecRef.Field(TempAccess.FieldNo("User Name"));
                    FldRef.CalcField();
                    Got := Format(Format(FldRef.Value) = MyName);
                end;
            113:
                begin
                    TempPersonalization."User SID" := UserSecurityId();
                    TempPersonalization.Insert();
                    Got := 'inserted';
                end;
            115:
                begin
                    TempPersonalization."User SID" := UserSecurityId();
                    RecRef.GetTable(TempPersonalization);
                    FldRef := RecRef.Field(TempPersonalization.FieldNo("User ID"));
                    FldRef.CalcField();
                    Got := Format(Format(FldRef.Value) = MyName);
                end;
            116:
                begin
                    Access.SetRange("User Security ID", UserSecurityId());
                    Got := Format(Access.FindFirst());
                end;
        end;
    end;
}
