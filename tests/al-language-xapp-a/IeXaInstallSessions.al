// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Fixtures of cross-app fixture A for al-runner issue 9470 (tests: tests/al-language/install-upgrade/IeInstallSessionTests.al).
// What runs in the install session of each cross-app fixture installed after A (D, B, C, N, T, E, P, Q, R, M, F, S) and of the main app.
// "LT IE Log" (DataPerCompany = false) gets one row per call of a login or company-open subscriber, or per install code start, but only
//   when the execution context is Install or Upgrade. Writers: A's subscribers below, D's subscribers (IeXdSubs.al), B's install code
//   (IeXbInstall.al), T's subscribers and per-database install code (IeXtInstall.al, through a RecordRef: T does not depend on A),
//   E's subscribers (IeXeSubs.al, through a RecordRef).
// Each row holds the app that wrote it, the call, the company, the session, the execution context, the stage (the letters of the
//   corpus apps NavApp.GetModuleInfo finds at that moment: A D B C N T E P Q R U V M F S Z, M = XApp M, S = the support app, Z = the main app) and, for A's rows, what the SingleInstance
//   "LT IE XA State" held before the call (is the instance from this session, how many calls it noted before). Every row written through
//   "LT IE Writer" (A's and D's subscribers, B's install code) also holds "Login Tables": the rows of "Signup Context Values" and of
//   "User Login" (the current user) at that call (al-runner issue 10774).
// "LT IE Login Rows" (DataPerCompany = true) gets one row per OnAfterInitialization and OnAfterLogin call of A in an install session, in
//   the company of the call: are those rows visible in each declared company?
// No install code here. Every write is `if Insert() then;`.
// BC versions: 27 - 29

table 50276 "LT IE Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; App; Text[10]) { }
        field(3; Kind; Text[40]) { }
        field(4; Company; Text[60]) { }
        field(5; "Session Id"; Integer) { }
        field(6; Context; Text[30]) { }
        field(7; Stage; Text[30]) { }
        field(8; "SI Facts"; Text[100]) { }
        field(9; "Login Tables"; Text[100]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 50277 "LT IE Login Rows"
{
    DataClassification = SystemMetadata;
    DataPerCompany = true;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Kind; Text[40]) { }
        field(3; Stage; Text[30]) { }
        field(4; "Session Id"; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 50278 "LT IE XA State"
{
    SingleInstance = true;

    var
        FirstSession: Integer;
        Calls: Integer;

    procedure Facts(): Text
    var
        Result: Text;
    begin
        if Calls = 0 then
            Result := 'instance from this session=new'
        else
            Result := 'instance from this session=' + Format(FirstSession = SessionId());
        Result += '|calls before=' + Format(Calls);
        if Calls = 0 then
            FirstSession := SessionId();
        Calls += 1;
        exit(Result);
    end;
}

codeunit 50279 "LT IE Writer"
{
    procedure InInstall(): Boolean
    begin
        exit(Session.GetExecutionContext() in [ExecutionContext::Install, ExecutionContext::Upgrade]);
    end;

    procedure Write(App: Text; Kind: Text; SiFacts: Text)
    var
        Log: Record "LT IE Log";
    begin
        if not InInstall() then
            exit;
        Log.Init();
        Log.App := CopyStr(App, 1, MaxStrLen(Log.App));
        Log.Kind := CopyStr(Kind, 1, MaxStrLen(Log.Kind));
        Log.Company := CopyStr(CompanyName(), 1, MaxStrLen(Log.Company));
        Log."Session Id" := SessionId();
        Log.Context := CopyStr(Format(Session.GetExecutionContext()), 1, MaxStrLen(Log.Context));
        Log.Stage := CopyStr(Stage(), 1, MaxStrLen(Log.Stage));
        Log."SI Facts" := CopyStr(SiFacts, 1, MaxStrLen(Log."SI Facts"));
        Log."Login Tables" := CopyStr(LoginTables(), 1, MaxStrLen(Log."Login Tables"));
        if Log.Insert() then;
    end;

    procedure WriteLoginRow(Kind: Text)
    var
        Row: Record "LT IE Login Rows";
    begin
        if not InInstall() then
            exit;
        if CompanyName() = '' then
            exit;
        Row.Init();
        Row.Kind := CopyStr(Kind, 1, MaxStrLen(Row.Kind));
        Row.Stage := CopyStr(Stage(), 1, MaxStrLen(Row.Stage));
        Row."Session Id" := SessionId();
        if Row.Insert() then;
    end;

    // What the call sees in the two System Application tables the login chain writes: "Signup Context Values" (table 150, written by the
    // company-open subscriber of System Initialization for a Web, Windows, Desktop, Tablet or Phone client) and "User Login" (table 9008,
    // written by the OnAfterLogin subscriber for the same clients). <rows in 150>(<Signup Context of the first row>), <rows of the current
    // user in 9008>; a read that fails (no company for table 9008) is "no read".
    procedure LoginTables(): Text
    begin
        exit('signup=' + SignupValues() + '|user login=' + UserLoginRows());
    end;

    local procedure SignupValues(): Text
    var
        N: Integer;
        V: Text;
    begin
        if not TrySignup(N, V) then
            exit('no read');
        exit(Format(N) + V);
    end;

    [TryFunction]
    local procedure TrySignup(var N: Integer; var V: Text)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(150);
        N := RecRef.Count();
        if RecRef.FindFirst() then
            V := '(' + Format(RecRef.Field(2).Value()) + ')';
        RecRef.Close();
    end;

    local procedure UserLoginRows(): Text
    var
        N: Integer;
    begin
        if not TryUserLogin(N) then
            exit('no read');
        exit(Format(N));
    end;

    [TryFunction]
    local procedure TryUserLogin(var N: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(9008);
        RecRef.Field(1).SetRange(UserSecurityId());
        N := RecRef.Count();
        RecRef.Close();
    end;

    procedure Stage(): Text
    var
        Result: Text;
    begin
        Result := Letter(Result, 'cd6a4292-f27b-4af9-89bc-15a5956f5c71', 'A');
        Result := Letter(Result, 'e92be076-de11-44ed-895e-17031341df29', 'D');
        Result := Letter(Result, 'c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', 'B');
        Result := Letter(Result, '0df0fadc-d339-4b0f-a1d5-51dc51f10900', 'C');
        Result := Letter(Result, '01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53', 'N');
        Result := Letter(Result, 'f7c3b9d2-6a41-4e85-8d0f-b3a97c5e1d26', 'T');
        Result := Letter(Result, 'b4f0ccbc-b970-4e2c-8d83-94481f40e804', 'E');
        Result := Letter(Result, '81d95739-d271-4364-bc3b-8aafc69f5ca7', 'P');
        Result := Letter(Result, 'b3df6315-d3ae-434a-9c44-1d8e8bfb488f', 'Q');
        Result := Letter(Result, '8d5bc3ff-ae9d-4b13-9f2f-ba17e5555a2b', 'R');
        Result := Letter(Result, 'a208cf1e-1b90-45ac-be85-129a4f96fe00', 'U');
        Result := Letter(Result, '5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26', 'V');
        Result := Letter(Result, '0b3f52e8-9d3a-4f61-b8e2-5a07c3d91f45', 'M');
        Result := Letter(Result, 'f2a8c113-3c17-4e9a-a5d4-e81b26f07c39', 'F');
        Result := Letter(Result, '3f6a9c52-8d1e-4b7a-9c40-5e2b7d1a6f38', 'S');
        Result := Letter(Result, 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'Z');
        exit(Result);
    end;

    local procedure Letter(Result: Text; AppId: Text; Name: Text): Text
    var
        Info: ModuleInfo;
    begin
        if NavApp.GetModuleInfo(AppId, Info) then
            exit(Result + Name);
        exit(Result);
    end;
}

codeunit 50280 "LT IE XA Subs"
{
    var
        Writer: Codeunit "LT IE Writer";
        State: Codeunit "LT IE XA State";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Note('OnCompanyOpen');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Note('OnCompanyOpenCompleted');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure AfterInitialization()
    begin
        Note('OnAfterInitialization');
        Writer.WriteLoginRow('OnAfterInitialization');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        Note('OnAfterLogin');
        Writer.WriteLoginRow('OnAfterLogin');
    end;

    local procedure Note(Kind: Text)
    var
        Facts: Text;
    begin
        Facts := State.Facts();
        Writer.Write('A', Kind, Facts);
    end;
}
