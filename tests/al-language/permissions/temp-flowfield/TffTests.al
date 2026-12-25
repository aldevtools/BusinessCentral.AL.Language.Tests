// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935); TffObjects.al (95500-95505); Permissions Mock (131006) from
// the dependency.
// Probe for al-runner issue 11796: what a FlowField of a temporary record does when the session's permission sets give no read on the
// CalcFormula table. Each case reseeds with no set assigned, assigns one set, runs one operation in a TryFunction and records the value
// or the error. Observe round: every test ends with Observer.Finish().
// CalcSums is not measured.
// BC versions: 27, 28, 29

codeunit 95500 "LT TFF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Y19Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";
        Got: Text;
        NoChildren: Boolean;
        UserTotal: Integer;

    [Test]
    procedure TempMethods()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('perm', 'LT TFF Parent R', 1);
        RunCase('temp_lookup', 'LT TFF Parent R', 2);
        RunCase('temp_exist', 'LT TFF Parent R', 3);
        RunCase('temp_sum', 'LT TFF Parent R', 4);
        RunCase('temp_count', 'LT TFF Parent R', 5);
        RunCase('temp_average', 'LT TFF Parent R', 6);
        RunCase('temp_min', 'LT TFF Parent R', 7);
        RunCase('temp_max', 'LT TFF Parent R', 8);
        RunCase('temp_two_fields', 'LT TFF Parent R', 9);
        RunCase('temp_ext_count', 'LT TFF Parent R', 10);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure TempMethods_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure StoredControls()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('stored_sum', 'LT TFF Parent R', 20);
        RunCase('stored_average', 'LT TFF Parent R', 21);
        RunCase('stored_min', 'LT TFF Parent R', 22);
        RunCase('stored_max', 'LT TFF Parent R', 23);
        RunCase('stored_sum_child_read', 'LT TFF Both R', 20);
        RunCase('ms_stored_amount', 'LT TFF Other', 52);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure StoredControls_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TempSetsAndRows()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('other_perm', 'LT TFF Other', 1);
        RunCase('other_sum', 'LT TFF Other', 4);
        RunCase('excluded_perm', 'LT TFF Excluded', 1);
        RunCase('excluded_sum', 'LT TFF Excluded', 4);
        RunCase('excluded_stored_sum', 'LT TFF Excluded', 20);
        RunCase('temp_not_inserted', 'LT TFF Parent R', 11);
        RunCase('temp_no_matching_row', 'LT TFF Parent R', 12);
        NoChildren := true;
        RunCase('temp_empty_table_sum', 'LT TFF Parent R', 4);
        RunCase('temp_empty_table_lookup', 'LT TFF Parent R', 2);
        NoChildren := false;
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure TempSetsAndRows_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TempRoutes()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('temp_table_procedure', 'LT TFF Parent R', 30);
        RunCase('temp_fieldref', 'LT TFF Parent R', 31);
        RunCase('temp_fieldref_of_temporary_variable', 'LT TFF Parent R', 32);
        RunCase('temp_setautocalc_findfirst', 'LT TFF Parent R', 33);
        RunCase('temp_filter_count', 'LT TFF Parent R', 34);
        RunCase('temp_filter_findfirst', 'LT TFF Parent R', 35);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure TempRoutes_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure PagesAndChain()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('page_control', 'LT TFF Parent R', 40);
        RunCase('page_trigger', 'LT TFF Parent R', 41);
        RunCase('chain_no_read', 'LT TFF Parent R', 13);
        RunCase('chain_child_read_only', 'LT TFF Child R', 13);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure PagesAndChain_More1()
    begin
        Observer.More();
    end;

    // A temporary record of a Microsoft table over another Microsoft table, the shape of the report.
    [Test]
    procedure TempPurchaseHeader()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('ms_perm', 'LT TFF Other', 50);
        RunCase('ms_temp_amount', 'LT TFF Other', 51);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure MoreNeighbors()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('temporary_table_type', 'LT TFF Parent R', 60);
        NoChildren := true;
        RunCase('stored_empty_sum', 'LT TFF Parent R', 20);
        NoChildren := false;
        RunCase('temp_user_count', 'LT TFF Parent R', 61);
        RunCase('stored_user_count', 'LT TFF Parent R', 62);
        RunCase('chain_grand_read_only', 'LT TFF Grand R', 13);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure MoreNeighbors_More1()
    begin
        Observer.More();
    end;

    local procedure RunCase(Name: Text; SetName: Code[20]; Which: Integer)
    begin
        Mock.ClearAssignments();
        Seed();
        Got := 'not run';
        Mock.Set(SetName);
        if TryOp(Which) then
            Observer.Observe(Name, Got)
        else
            Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    // Parent 1 has children with amounts 5 and 7; child 1 has a grandchild.
    local procedure Seed()
    var
        Parent: Record "LT TFF Parent";
        Child: Record "LT TFF Child";
        Grand: Record "LT TFF Grand";
        PurchaseLine: Record "Purchase Line";
        User: Record User;
    begin
        UserTotal := User.Count();
        Parent.DeleteAll();
        Child.DeleteAll();
        Grand.DeleteAll();
        Parent.Id := 1;
        Parent.Insert();
        PurchaseLine.SetRange("Document No.", 'LT-TFF');
        PurchaseLine.DeleteAll();
        PurchaseLine.Reset();
        PurchaseLine.Init();
        PurchaseLine."Document Type" := PurchaseLine."Document Type"::Order;
        PurchaseLine."Document No." := 'LT-TFF';
        PurchaseLine."Line No." := 10000;
        PurchaseLine.Amount := 9;
        PurchaseLine.Insert();
        if NoChildren then
            exit;
        Child.Id := 1;
        Child.ParentId := 1;
        Child.Amount := 5;
        Child.Insert();
        Child.Id := 2;
        Child.ParentId := 1;
        Child.Amount := 7;
        Child.Insert();
        Grand.Id := 1;
        Grand.ChildId := 1;
        Grand.Insert();
    end;

    local procedure Cleanup()
    var
        Parent: Record "LT TFF Parent";
        Child: Record "LT TFF Child";
        Grand: Record "LT TFF Grand";
        PurchaseLine: Record "Purchase Line";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Grand.DeleteAll();
        PurchaseLine.SetRange("Document No.", 'LT-TFF');
        PurchaseLine.DeleteAll();
    end;

    [TryFunction]
    local procedure TryOp(Which: Integer)
    var
        Temp: Record "LT TFF Parent" temporary;
        Stored: Record "LT TFF Parent";
        Child: Record "LT TFF Child";
        TempHeader: Record "Purchase Header" temporary;
        StoredHeader: Record "Purchase Header";
        TempCard: TestPage "LT TFF Temp Card";
        BufferCard: TestPage "LT TFF Buffer Card";
        TempType: Record "LT TFF Temp Type";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Temp.Id := 1;
        if Which in [34, 35] then begin
            // A second row with no children, so a filter that does nothing shows.
            Temp.Id := 0;
            Temp.Insert();
            Temp.Id := 1;
        end;
        if Which = 12 then
            Temp.Id := 3;
        if Which <> 11 then
            Temp.Insert();
        // A stale value shows a CalcFields that does nothing.
        Temp.LookupAmount := 99;
        Temp.SumAmount := 99;
        Temp.CountChild := 99;
        Temp.AvgAmount := 99;
        Temp.MinAmount := 99;
        Temp.MaxAmount := 99;
        Temp.ExtCount := 99;
        Temp.SumWithGrand := 99;
        case Which of
            1:
                Got := Format(Child.ReadPermission());
            2:
                begin
                    Temp.CalcFields(LookupAmount);
                    Got := Format(Temp.LookupAmount);
                end;
            3:
                begin
                    Temp.CalcFields(HasChild);
                    Got := Format(Temp.HasChild);
                end;
            4, 11:
                begin
                    Temp.CalcFields(SumAmount);
                    Got := Format(Temp.SumAmount);
                end;
            5:
                begin
                    Temp.CalcFields(CountChild);
                    Got := Format(Temp.CountChild);
                end;
            6:
                begin
                    Temp.CalcFields(AvgAmount);
                    Got := Format(Temp.AvgAmount, 0, 9);
                end;
            7:
                begin
                    Temp.CalcFields(MinAmount);
                    Got := Format(Temp.MinAmount);
                end;
            8:
                begin
                    Temp.CalcFields(MaxAmount);
                    Got := Format(Temp.MaxAmount);
                end;
            9:
                begin
                    Temp.CalcFields(SumAmount, CountChild);
                    Got := Format(Temp.SumAmount) + ' ' + Format(Temp.CountChild);
                end;
            10:
                begin
                    Temp.CalcFields(ExtCount);
                    Got := Format(Temp.ExtCount);
                end;
            12:
                begin
                    Temp.CalcFields(SumAmount);
                    Got := Format(Temp.SumAmount);
                end;
            13:
                begin
                    Temp.CalcFields(SumWithGrand);
                    Got := Format(Temp.SumWithGrand);
                end;
            20:
                begin
                    Stored.Get(1);
                    Stored.SumAmount := 99;
                    Stored.CalcFields(SumAmount);
                    Got := Format(Stored.SumAmount);
                end;
            21:
                begin
                    Stored.Id := 1;
                    Stored.CalcFields(AvgAmount);
                    Got := Format(Stored.AvgAmount, 0, 9);
                end;
            22:
                begin
                    Stored.Id := 1;
                    Stored.CalcFields(MinAmount);
                    Got := Format(Stored.MinAmount);
                end;
            23:
                begin
                    Stored.Id := 1;
                    Stored.CalcFields(MaxAmount);
                    Got := Format(Stored.MaxAmount);
                end;
            30:
                Got := Format(Temp.CalcSumHere());
            31:
                begin
                    RecRef.Open(Database::"LT TFF Parent", true);
                    FldRef := RecRef.Field(1);
                    FldRef.Value := 1;
                    RecRef.Insert();
                    FldRef := RecRef.Field(4);
                    FldRef.CalcField();
                    Got := Format(FldRef.Value);
                end;
            32:
                begin
                    RecRef.GetTable(Temp);
                    FldRef := RecRef.Field(4);
                    FldRef.CalcField();
                    Got := Format(FldRef.Value);
                end;
            33:
                begin
                    Temp.SetAutoCalcFields(SumAmount);
                    Temp.FindFirst();
                    Got := Format(Temp.SumAmount);
                end;
            34:
                begin
                    Temp.SetFilter(SumAmount, '>11');
                    Got := Format(Temp.Count());
                end;
            35:
                begin
                    Temp.SetRange(SumAmount, 12);
                    Got := Format(Temp.FindFirst()) + ' ' + Format(Temp.Id);
                end;
            40:
                begin
                    TempCard.OpenView();
                    Got := TempCard.SumCtl.Value();
                    TempCard.Close();
                end;
            41:
                begin
                    BufferCard.OpenView();
                    Got := BufferCard.ShownCtl.Value();
                    BufferCard.Close();
                end;
            50:
                Got := Format(PurchaseLineReadPermission());
            51:
                begin
                    TempHeader."Document Type" := TempHeader."Document Type"::Order;
                    TempHeader."No." := 'LT-TFF';
                    TempHeader.Insert();
                    TempHeader.CalcFields(Amount);
                    Got := Format(TempHeader.Amount, 0, 9);
                end;
            52:
                begin
                    TempHeader."Document Type" := TempHeader."Document Type"::Order;
                    TempHeader."No." := 'LT-TFF';
                    TempHeader.Insert();
                    StoredHeader."Document Type" := StoredHeader."Document Type"::Order;
                    StoredHeader."No." := 'LT-TFF';
                    StoredHeader.CalcFields(Amount);
                    Got := Format(StoredHeader.Amount, 0, 9);
                end;
            60:
                begin
                    TempType.Id := 1;
                    TempType.Insert();
                    TempType.SumAmount := 99;
                    TempType.CalcFields(SumAmount);
                    Got := Format(TempType.SumAmount);
                end;
            61:
                begin
                    Temp.UserCount := 99;
                    Temp.CalcFields(UserCount);
                    Got := Format(Temp.UserCount = UserTotal);
                end;
            62:
                begin
                    Stored.Id := 1;
                    Stored.UserCount := 99;
                    Stored.CalcFields(UserCount);
                    Got := Format(Stored.UserCount = UserTotal);
                end;
        end;
    end;

    local procedure PurchaseLineReadPermission(): Boolean
    var
        PurchaseLine: Record "Purchase Line";
    begin
        exit(PurchaseLine.ReadPermission());
    end;
}
