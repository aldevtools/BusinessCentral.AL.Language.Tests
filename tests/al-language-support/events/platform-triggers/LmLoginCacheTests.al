table 75880 "LT LM L1 Watched"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 75881 "LT LM CL Probe"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 75882 "LT LM CL Control"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 75883 "LT LM API Probe"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// Bound by the M4 tests: answers IsApiEnabled (so the subscription setting is asked) and counts the asks for the subscription setting.
codeunit 75885 "LT LM API Bound"
{
    EventSubscriberInstance = Manual;

    var
        Asks: Integer;
        Answer: Boolean;

    procedure SetAnswer(NewAnswer: Boolean)
    begin
        Answer := NewAnswer;
    end;

    procedure TakeAsks(): Text
    var
        Result: Integer;
    begin
        Result := Asks;
        Asks := 0;
        exit(Format(Result));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Graph Mgt - General Tools", 'OnGetIsAPIEnabled', '', false, false)]
    local procedure IsApiEnabled(var Handled: Boolean; var IsAPIEnabled: Boolean)
    begin
        Handled := true;
        IsAPIEnabled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Graph Mgt - General Tools", 'OnGetAPISubscriptionsEnabled', '', false, false)]
    local procedure SubscriptionsEnabled(var Handled: Boolean; var APISubscriptionsEnabled: Boolean)
    begin
        Asks += 1;
        if Answer then begin
            Handled := true;
            APISubscriptionsEnabled := false;
        end;
    end;
}

codeunit 75886 "LT LM Cache Reader"
{
    procedure ObserveG3(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        MemoA: Codeunit "LT LM XA G3 Memo A";
        MemoB: Codeunit "LT LM XA G3 Memo B";
        Recorder: Codeunit "LT LM XA G3 Recorder";
    begin
        Observer.Observe(Prefix + 'G3 A state', MemoA.RawState());
        Observer.Observe(Prefix + 'G3 B state', MemoB.RawState());
        Observer.Observe(Prefix + 'G3 B state equals A state', Format(MemoB.RawState() = MemoA.RawState()));
        Observer.Observe(Prefix + 'G3 B loaded by', CopyStr(Recorder.RawLoadB(), 1, 1));
        Observer.Observe(Prefix + 'G3 B guard steps', CopyStr(Recorder.RawSteps(), StrPos(Recorder.RawSteps(), 'start B')));
        // Which table loads Memo A depends on the login's first write ("User Login" 9008 modified, or 98455 inserted): read, not asserted.
        Observer.Observe(Prefix + 'G3 A loaded by', CopyStr(Recorder.RawLoadA(), 1, 1));
        Observer.Observe(Prefix + 'G3 A load table', CopyStr(Recorder.RawLoadA(), 2));
        Observer.Observe(Prefix + 'G3 B load table', CopyStr(Recorder.RawLoadB(), 2));
        Observer.Observe(Prefix + 'G3 A loaded before the login subscriber', CopyStr(Recorder.RawSteps(), 1, StrPos(Recorder.RawSteps(), ';')));
        Observer.Ignore(Prefix + 'G3 A loaded by');
        Observer.Ignore(Prefix + 'G3 A load table');
        Observer.Ignore(Prefix + 'G3 B load table');
        Observer.Ignore(Prefix + 'G3 A loaded before the login subscriber');
        Observer.Observe(Prefix + 'G3 asks seen', Format(Recorder.RawAsks() > 0));
        Observer.Observe(Prefix + 'G3 ask saw an empty company name', Format(Recorder.RawCompanyEmptySeen()));
        Observer.Observe(Prefix + 'G3 ask saw no read permission', Format(Recorder.RawNoReadPermissionSeen()));
    end;

    procedure ObserveL1(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        Memo: Codeunit "LT LM XA L1 Memo";
    begin
        Observer.Observe(Prefix + 'L1 checked', Memo.RawChecked());
        Observer.Observe(Prefix + 'L1 activated', Memo.RawActivated());
        Observer.Observe(Prefix + 'L1 loaded', Memo.RawLoaded());
        Observer.Observe(Prefix + 'L1 setup rows', Format(Memo.RawSetupRows()));
        Observer.Observe(Prefix + 'L1 setup filters', Memo.RawSetupFilters());
        Observer.Observe(Prefix + 'L1 setup key', Format(Memo.RawSetupKey()));
        Observer.Observe(Prefix + 'L1 setup key is the load table', Format(Memo.RawSetupKey() = Memo.RawLoadTable()));
        Observer.Observe(Prefix + 'L1 setup note', Memo.RawSetupNote());
        Observer.Observe(Prefix + 'L1 sub rows', Format(Memo.RawSubRows()));
        Observer.Observe(Prefix + 'L1 sub rows in view', Format(Memo.RawSubRowsInView()));
        Observer.Observe(Prefix + 'L1 sub filters', Memo.RawSubFilters());
        Observer.Observe(Prefix + 'L1 sub key', Memo.RawSubKey());
        Observer.Observe(Prefix + 'L1 written', Memo.RawWritten());
    end;

    procedure L1AddSetupAndWrite(var Observer: Codeunit "Probe Observer")
    var
        Setup: Record "LT LM XA L1 Setup";
        Watched: Record "LT LM L1 Watched";
    begin
        Setup.DeleteAll();
        Watched.DeleteAll();
        Setup.Init();
        Setup."Table Id" := Database::"LT LM L1 Watched";
        Setup.Insert();
        Watched.Init();
        Watched.Tag := 'W1';
        Watched.Insert();
        ObserveL1(Observer, 'after setup row: ');
        Setup.DeleteAll();
        Watched.DeleteAll();
    end;

    procedure ObserveEnv(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        EnvironmentInformation: Codeunit "Environment Information";
        Snap: Codeunit "LT LM XA Cache Snap";
    begin
        Observer.Observe(Prefix + 'E1 sandbox kept by the first subscriber', Format(Snap.RawSandbox() <> ''));
        Observer.Observe(Prefix + 'E1 saas kept by the second subscriber', Format(Snap.RawSaas() <> ''));
        Observer.Observe(Prefix + 'E1 IsSandbox equals the login value', Format(Format(EnvironmentInformation.IsSandbox()) = Snap.RawSandbox()));
        Observer.Observe(Prefix + 'E1 IsSaaS equals the login value', Format(Format(EnvironmentInformation.IsSaaS()) = Snap.RawSaas()));
    end;

    procedure ObserveAreas(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
        Snap: Codeunit "LT LM XA Cache Snap";
    begin
        Observer.Observe(Prefix + 'M1 areas equal the login value', Format(ApplicationAreaMgmtFacade.GetApplicationAreaSetup() = Snap.RawAreas()));
    end;

    procedure AreasChange(var Observer: Codeunit "Probe Observer")
    var
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
        Snap: Codeunit "LT LM XA Cache Snap";
        Changed: Text;
    begin
        // A user row of Application Area Setup with only Basic, against the login's areas; rolled back by the error.
        asserterror begin
            AddUserAreaRow();
            Changed := ApplicationAreaMgmtFacade.GetApplicationAreaSetup();
            Error('LT LM rollback');
        end;
        Observer.Observe('M1 change rolled back', GetLastErrorText());
        Observer.Observe('M1 read after the change differs from the login value', Format(Changed <> Snap.RawAreas()));
        Observer.Observe('M1 read after the change', Changed);
        Observer.Observe('M1 read after the rollback equals the login value', Format(ApplicationAreaMgmtFacade.GetApplicationAreaSetup() = Snap.RawAreas()));
        // Clears the cache again (insert event of Application Area Setup), rolled back, so later tests read the database's areas.
        asserterror begin
            AddCompanyAreaRow();
            Error('LT LM rollback');
        end;
        Observer.Observe('M1 read after the clear equals the login value', Format(ApplicationAreaMgmtFacade.GetApplicationAreaSetup() = Snap.RawAreas()));
    end;

    local procedure AddUserAreaRow()
    var
        ApplicationAreaSetup: Record "Application Area Setup";
    begin
        if ApplicationAreaSetup.Get('', '', UserId()) then
            ApplicationAreaSetup.Delete();
        ApplicationAreaSetup.Init();
        ApplicationAreaSetup."User ID" := CopyStr(UserId(), 1, MaxStrLen(ApplicationAreaSetup."User ID"));
        ApplicationAreaSetup.Basic := true;
        ApplicationAreaSetup.Insert();
    end;

    local procedure AddCompanyAreaRow()
    var
        ApplicationAreaSetup: Record "Application Area Setup";
    begin
        ApplicationAreaSetup.Init();
        ApplicationAreaSetup."Company Name" := 'LT LM NO COMPANY';
        ApplicationAreaSetup.Basic := true;
        if ApplicationAreaSetup.Insert() then;
    end;

    procedure ObserveProfile(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        AllProfile: Record "All Profile";
        ConfPersonalizationMgt: Codeunit "Conf./Personalization Mgt.";
        Snap: Codeunit "LT LM XA Cache Snap";
        Found: Boolean;
    begin
        Found := ConfPersonalizationMgt.GetCurrentProfileNoError(AllProfile);
        Observer.Observe(Prefix + 'M2 profile equals the login value', Format(AllProfile."Profile ID" = Snap.RawProfile()));
        Observer.Observe(Prefix + 'M2 found equals the login value', Format(Format(Found) = Snap.RawProfileFound()));
    end;

    procedure ProfileChange(var Observer: Codeunit "Probe Observer")
    var
        AllProfile: Record "All Profile";
        Other: Record "All Profile";
        ConfPersonalizationMgt: Codeunit "Conf./Personalization Mgt.";
        Snap: Codeunit "LT LM XA Cache Snap";
        HasOther: Boolean;
        ReadProfile: Text;
    begin
        Other.SetFilter("Profile ID", '<>%1', Snap.RawProfile());
        HasOther := Other.FindFirst();
        Observer.Observe('M2 another profile exists', Format(HasOther));
        if not HasOther then
            exit;
        // The user's User Personalization row names another profile; rolled back by the error.
        asserterror begin
            SetUserProfile(Other);
            ConfPersonalizationMgt.GetCurrentProfileNoError(AllProfile);
            ReadProfile := AllProfile."Profile ID";
            Error('LT LM rollback');
        end;
        Observer.Observe('M2 change rolled back', GetLastErrorText());
        Observer.Observe('M2 read after the change equals the login value', Format(ReadProfile = Snap.RawProfile()));
        Observer.Observe('M2 read after the change is the other profile', Format(ReadProfile = Other."Profile ID"));
    end;

    local procedure SetUserProfile(AllProfile: Record "All Profile")
    var
        UserPersonalization: Record "User Personalization";
    begin
        if UserPersonalization.Get(UserSecurityId()) then begin
            UserPersonalization."Profile ID" := AllProfile."Profile ID";
            UserPersonalization.Scope := AllProfile.Scope;
            UserPersonalization."App ID" := AllProfile."App ID";
            UserPersonalization.Modify();
        end else begin
            UserPersonalization.Init();
            UserPersonalization."User SID" := UserSecurityId();
            UserPersonalization."Profile ID" := AllProfile."Profile ID";
            UserPersonalization.Scope := AllProfile.Scope;
            UserPersonalization."App ID" := AllProfile."App ID";
            UserPersonalization.Insert();
        end;
    end;

    procedure ObserveChangeLog(var Observer: Codeunit "Probe Observer")
    var
        ChangeLogMgt: Codeunit "Change Log Management";
        Before: Text;
        WithTriggers: Text;
        Stale: Text;
        Control: Text;
    begin
        Before := SetupState();
        // First on the cache the login loaded: activate with triggers (Insert(true)/Modify(true)), like a partner app's enabler.
        // No InitChangeLog in between: a reset here would make the next block read the setup again.
        asserterror begin
            ActivateFor(Database::"LT LM CL Probe", true);
            InsertProbe(Database::"LT LM CL Probe");
            WithTriggers := Format(EntryCount(Database::"LT LM CL Probe"));
            Error('LT LM rollback');
        end;
        Observer.Observe('M3 change with triggers rolled back', GetLastErrorText());
        asserterror begin
            ActivateFor(Database::"LT LM CL Probe", false);
            ActivateFor(Database::"LT LM CL Control", false);
            InsertProbe(Database::"LT LM CL Probe");
            Stale := Format(EntryCount(Database::"LT LM CL Probe"));
            ChangeLogMgt.InitChangeLog();
            InsertProbe(Database::"LT LM CL Control");
            Control := Format(EntryCount(Database::"LT LM CL Control"));
            Error('LT LM rollback');
        end;
        Observer.Observe('M3 change rolled back', GetLastErrorText());
        // Read the rolled-back (inactive) setup again, so later tests of the session log nothing.
        ChangeLogMgt.InitChangeLog();
        Observer.Observe('M3 setup after the rollbacks equals the setup before', Format(SetupState() = Before));
        Observer.Observe('M3 entries with triggers without InitChangeLog', WithTriggers);
        Observer.Observe('M3 entries without InitChangeLog', Stale);
        Observer.Observe('M3 entries after InitChangeLog', Control);
    end;

    local procedure SetupState(): Text
    var
        ChangeLogSetup: Record "Change Log Setup";
    begin
        if not ChangeLogSetup.Get() then
            exit('none');
        exit(Format(ChangeLogSetup."Change Log Activated"));
    end;

    local procedure ActivateFor(TableId: Integer; RunTriggers: Boolean)
    var
        ChangeLogSetup: Record "Change Log Setup";
        ChangeLogSetupTable: Record "Change Log Setup (Table)";
    begin
        if not ChangeLogSetup.Get() then begin
            ChangeLogSetup.Init();
            ChangeLogSetup.Insert(RunTriggers);
        end;
        ChangeLogSetup."Change Log Activated" := true;
        ChangeLogSetup.Modify(RunTriggers);
        if ChangeLogSetupTable.Get(TableId) then
            ChangeLogSetupTable.Delete(RunTriggers);
        ChangeLogSetupTable.Init();
        ChangeLogSetupTable."Table No." := TableId;
        ChangeLogSetupTable."Log Insertion" := ChangeLogSetupTable."Log Insertion"::"All Fields";
        ChangeLogSetupTable.Insert(RunTriggers);
    end;

    local procedure InsertProbe(TableId: Integer)
    var
        ClProbe: Record "LT LM CL Probe";
        ClControl: Record "LT LM CL Control";
    begin
        if TableId = Database::"LT LM CL Probe" then begin
            ClProbe.DeleteAll();
            ClProbe."Entry No." := 1;
            ClProbe.Tag := 'P1';
            ClProbe.Insert();
        end else begin
            ClControl.DeleteAll();
            ClControl."Entry No." := 1;
            ClControl.Tag := 'C1';
            ClControl.Insert();
        end;
    end;

    local procedure EntryCount(TableId: Integer): Integer
    var
        ChangeLogEntry: Record "Change Log Entry";
    begin
        ChangeLogEntry.SetRange("Table No.", TableId);
        exit(ChangeLogEntry.Count());
    end;

    // M4: Answer = true binds a subscriber that answers the subscription setting (false); otherwise it only counts.
    procedure ObserveApi(var Observer: Codeunit "Probe Observer"; Prefix: Text; Answer: Boolean)
    var
        ApiProbe: Record "LT LM API Probe";
        Bound: Codeunit "LT LM API Bound";
        APIWebhookNotificationMgt: Codeunit "API Webhook Notification Mgt.";
    begin
        Bound.SetAnswer(Answer);
        BindSubscription(Bound);
        ApiProbe.DeleteAll();
        Bound.TakeAsks();
        InsertApi(1);
        Observer.Observe(Prefix + 'M4 asks on the first insert', Bound.TakeAsks());
        InsertApi(2);
        Observer.Observe(Prefix + 'M4 asks on the second insert', Bound.TakeAsks());
        APIWebhookNotificationMgt.Reset();
        InsertApi(3);
        Observer.Observe(Prefix + 'M4 asks on the insert after Reset', Bound.TakeAsks());
        InsertApi(4);
        Observer.Observe(Prefix + 'M4 asks on the next insert', Bound.TakeAsks());
        UnbindSubscription(Bound);
        // Load the cache again without the bound subscriber, as the login did, for the later tests of the session.
        APIWebhookNotificationMgt.Reset();
        InsertApi(5);
        ApiProbe.DeleteAll();
    end;

    local procedure InsertApi(EntryNo: Integer)
    var
        ApiProbe: Record "LT LM API Probe";
    begin
        ApiProbe.Init();
        ApiProbe."Entry No." := EntryNo;
        ApiProbe.Tag := 'A' + Format(EntryNo);
        ApiProbe.Insert();
    end;
}
