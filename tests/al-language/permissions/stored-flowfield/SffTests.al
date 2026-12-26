// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935); SffObjects.al; Permissions Mock (131006) from the
// dependency.
// Probe for al-runner issues 12173 and 12174: the assigned set gives no read on the CalcFormula table and none on User.
// Which record methods and callers accept a filter on a FlowField of a stored record, and which operations on "Access Control"
// and "Page Data Personalization" are refused.
// Both tests are in their observe round.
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

    [Test]
    procedure StoredFilterMethods()
    var
        WasStarted: Boolean;
        Which: Integer;
        Names: List of [Text];
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        Names.AddRange('perm', 'calcfields', 'count', 'findfirst', 'findset', 'findlast', 'find', 'isempty', 'countapprox');
        Names.AddRange('recref_count', 'recref_findfirst', 'count_exist', 'count_no_match', 'count_no_child_rows');
        Names.AddRange('table_count', 'table_findset', 'page_count', 'page_findfirst', 'next', 'fieldref_calcfield');
        for Which := 1 to Names.Count() do
            RunCase(Names.Get(Which), Which);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure StoredFilterMethods_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure StoredFilterMethods_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure UserReads()
    var
        WasStarted: Boolean;
        Which: Integer;
        Names: List of [Text];
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        // Without a User row for the session every comparison below would read No.
        Names.AddRange('user_perm', 'user_row', 'ac_calcfields', 'ac_fieldref', 'ac_autocalc_get', 'ac_temp_insert');
        Names.AddRange('ac_temp_insert_null_user', 'ac_temp_insert_other_user', 'ac_temp_insert_trigger', 'ac_temp_delete_all');
        Names.AddRange('ac_temp_validate', 'ac_temp_fieldref', 'pdp_temp_insert', 'pdp_calcfields', 'pdp_fieldref', 'ac_get');
        for Which := 1 to Names.Count() do
            RunCase(Names.Get(Which), 100 + Which);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure UserReads_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure UserReads_More2()
    begin
        Observer.More();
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
        Personalization: Record "Page Data Personalization";
        TempPersonalization: Record "Page Data Personalization" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Card: TestPage "LT SFF Card";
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
            15:
                Got := Parent.CountHere();
            16:
                Got := Parent.FindSetHere();
            17, 18:
                begin
                    Card.OpenView();
                    if Which = 17 then
                        Card.ByCount.Invoke()
                    else
                        Card.ByFindFirst.Invoke();
                    Got := Card.ShownCtl.Value();
                    Card.Close();
                end;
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
                Got := Format(MyName <> 'no user row');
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
            114:
                begin
                    Personalization."User SID" := UserSecurityId();
                    Personalization.CalcFields("User ID");
                    Got := Format(Personalization."User ID" = MyName);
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
