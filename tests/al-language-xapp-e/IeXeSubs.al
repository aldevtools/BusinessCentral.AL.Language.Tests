// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Fixture of cross-app fixture E for al-runner issue 9470 (tests: tests/al-language/install-upgrade/IeInstallSessionTests.al).
// E has NO install code. It subscribes to the four login and company-open events; every call writes one row into XApp A's "LT IE Log"
//   (table 50276, tests/al-language-xapp-a/IeXaInstallSessions.al) through a RecordRef, because E does not depend on A; only in an
//   Install or Upgrade context, and only when AllObj has the table. Does E's own install session raise these events, and do E's
//   subscribers run in the main app's install session (no dependency path between E and the main app)?
// BC versions: 27 - 29

codeunit 50285 "LT IE XE Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Write('OnCompanyOpen');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Write('OnCompanyOpenCompleted');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure AfterInitialization()
    begin
        Write('OnAfterInitialization');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        Write('OnAfterLogin');
    end;

    local procedure Write(Kind: Text)
    var
        AllObj: Record AllObj;
        RecRef: RecordRef;
    begin
        if not (Session.GetExecutionContext() in [ExecutionContext::Install, ExecutionContext::Upgrade]) then
            exit;
        if not AllObj.Get(AllObj."Object Type"::Table, 50276) then
            exit;
        RecRef.Open(50276);
        RecRef.Init();
        RecRef.Field(2).Value := 'E';
        RecRef.Field(3).Value := CopyStr(Kind, 1, 40);
        RecRef.Field(4).Value := CopyStr(CompanyName(), 1, 60);
        RecRef.Field(5).Value := SessionId();
        RecRef.Field(6).Value := CopyStr(Format(Session.GetExecutionContext()), 1, 30);
        RecRef.Field(7).Value := Stage();
        if RecRef.Insert() then;
        RecRef.Close();
    end;

    local procedure Stage(): Text[30]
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
        exit(CopyStr(Result, 1, 30));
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
