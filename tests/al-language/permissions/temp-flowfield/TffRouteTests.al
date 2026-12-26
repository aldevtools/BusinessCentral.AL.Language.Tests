// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT Y19 Perm Helper" (91935); TffRouteObjects.al (95508-95509 and set 95508);
// "LT TFF Child" from TffObjects.al; Permissions Mock (131006) from the dependency.
// Probe for al-runner issue 11796: the assigned set gives no read on the CalcFormula table. FieldRef.CalcField, Count and FindFirst
// over a FlowField filter, run by a table procedure and by a page action on a temporary record; and FlowFields over User held by
// the system tables "Access Control" and "Page Data Personalization", temporary and not.
// Both tests are in their observe round.
// BC versions: 27, 28, 29

codeunit 95508 "LT TFF Route Tests"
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
    procedure TableAndPageCode()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('perm', 1);
        RunCase('table_fieldref', 2);
        RunCase('table_count', 3);
        RunCase('table_findfirst', 4);
        RunCase('page_fieldref', 5);
        RunCase('page_count', 6);
        RunCase('page_findfirst', 7);
        RunCase('stored_fieldref', 8);
        RunCase('stored_count', 9);
        RunCase('stored_findfirst', 20);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure SystemTableHolder()
    var
        WasStarted: Boolean;
    begin
        WasStarted := Y19Helper.StartMock(Mock);
        RunCase('user_perm', 10);
        // Without a User row for the session every comparison below would read No.
        Observer.Observe('user_row', Format(MyName <> 'no user row'));
        RunCase('temp_access_control', 11);
        RunCase('stored_access_control', 12);
        RunCase('temp_personalization', 13);
        RunCase('stored_personalization', 14);
        // Insert and CalcFields apart, so an error names the statement that raised it.
        RunCase('temp_access_control_insert_only', 15);
        RunCase('temp_access_control_no_insert', 16);
        RunCase('temp_personalization_no_insert', 17);
        Y19Helper.RestoreMock(Mock, WasStarted);
        Cleanup();
        Observer.Finish();
    end;

    local procedure RunCase(Name: Text; Which: Integer)
    begin
        Mock.ClearAssignments();
        Seed();
        Got := 'not run';
        Mock.Set('LT TFF Route R');
        if TryOp(Which) then
            Observer.Observe(Name, Got)
        else
            Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    // Id 1 has children with amounts 5 and 7.
    local procedure Seed()
    var
        Child: Record "LT TFF Child";
        Route: Record "LT TFF Route";
        User: Record User;
    begin
        MyName := 'no user row';
        if User.Get(UserSecurityId()) then
            MyName := User."User Name";
        Cleanup();
        Child.Id := 1;
        Child.ParentId := 1;
        Child.Amount := 5;
        Child.Insert();
        Child.Id := 2;
        Child.Amount := 7;
        Child.Insert();
        // The stored rows of the controls: the same two ids as the temporary ones.
        Route.Id := 0;
        Route.Insert();
        Route.Id := 1;
        Route.Insert();
    end;

    local procedure Cleanup()
    var
        Child: Record "LT TFF Child";
        Route: Record "LT TFF Route";
    begin
        Child.DeleteAll();
        Route.DeleteAll();
    end;

    [TryFunction]
    local procedure TryOp(Which: Integer)
    var
        Child: Record "LT TFF Child";
        User: Record User;
        Temp: Record "LT TFF Route" temporary;
        TempAccess: Record "Access Control" temporary;
        StoredAccess: Record "Access Control";
        TempPersonalization: Record "Page Data Personalization" temporary;
        StoredPersonalization: Record "Page Data Personalization";
        Card: TestPage "LT TFF Route Card";
        Stored: Record "LT TFF Route";
    begin
        Temp.Id := 0;
        Temp.Insert();
        Temp.Id := 1;
        Temp.Insert();
        case Which of
            1:
                Got := Format(Child.ReadPermission());
            2:
                Got := Temp.FieldRefHere();
            3:
                Got := Temp.CountHere();
            4:
                Got := Temp.FindFirstHere();
            5, 6, 7:
                begin
                    Card.OpenView();
                    Card.Last();
                    case Which of
                        5:
                            Card.ByFieldRef.Invoke();
                        6:
                            Card.ByCount.Invoke();
                        7:
                            Card.ByFindFirst.Invoke();
                    end;
                    Got := Card.ShownCtl.Value();
                    Card.Close();
                end;
            8:
                begin
                    Stored.Id := 1;
                    Got := Stored.FieldRefHere();
                end;
            9:
                Got := Stored.CountHere();
            20:
                Got := Stored.FindFirstHere();
            10:
                Got := Format(User.ReadPermission());
            11:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    TempAccess."Role ID" := 'LT TFF';
                    TempAccess.Insert();
                    TempAccess.CalcFields("User Name");
                    Got := Format(TempAccess."User Name" = MyName);
                end;
            12:
                begin
                    StoredAccess."User Security ID" := UserSecurityId();
                    StoredAccess.CalcFields("User Name");
                    Got := Format(StoredAccess."User Name" = MyName);
                end;
            13:
                begin
                    TempPersonalization."User SID" := UserSecurityId();
                    TempPersonalization.Insert();
                    TempPersonalization.CalcFields("User ID");
                    Got := Format(TempPersonalization."User ID" = MyName);
                end;
            14:
                begin
                    StoredPersonalization."User SID" := UserSecurityId();
                    StoredPersonalization.CalcFields("User ID");
                    Got := Format(StoredPersonalization."User ID" = MyName);
                end;
            15:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    TempAccess."Role ID" := 'LT TFF';
                    TempAccess.Insert();
                    Got := 'inserted';
                end;
            16:
                begin
                    TempAccess."User Security ID" := UserSecurityId();
                    TempAccess.CalcFields("User Name");
                    Got := Format(TempAccess."User Name" = MyName);
                end;
            17:
                begin
                    TempPersonalization."User SID" := UserSecurityId();
                    TempPersonalization.CalcFields("User ID");
                    Got := Format(TempPersonalization."User ID" = MyName);
                end;
        end;
    end;
}
