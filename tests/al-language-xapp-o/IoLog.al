// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Log of the order-rule probe (tests/al-language/install-upgrade/IeOrderRuleTests.al, al-runner issue 10774). Fixtures U, V, W and Y each
//   subscribe to Company Triggers and write one row per call, only in an Install or Upgrade context. No install code: the rows come from
//   subscribers of the apps installed after this one.
// BC versions: 27 - 29

table 50291 "LT IO Log"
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
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 50292 "LT IO Writer"
{
    procedure Write(AppLetter: Text; Kind: Text)
    var
        Log: Record "LT IO Log";
    begin
        if not (Session.GetExecutionContext() in [ExecutionContext::Install, ExecutionContext::Upgrade]) then
        begin
            NoteCompanyOpenOrder(AppLetter, Kind);
            exit;
        end;
        Log.Init();
        Log.App := CopyStr(AppLetter, 1, MaxStrLen(Log.App));
        Log.Kind := CopyStr(Kind, 1, MaxStrLen(Log.Kind));
        Log.Company := CopyStr(CompanyName(), 1, MaxStrLen(Log.Company));
        Log."Session Id" := SessionId();
        if Log.Insert() then;
    end;

    // Company-open app order probe (CoOrderLog.al): the subscribers of S, X, Y and W also report their turn outside install sessions.
    local procedure NoteCompanyOpenOrder(AppLetter: Text; Kind: Text)
    var
        Cell: Record Integer;
    begin
        case Kind of
            'OnCompanyOpen':
                Cell.Number := 100;
            'OnCompanyOpenCompleted':
                Cell.Number := 200;
            else
                exit;
        end;
        case AppLetter of
            'V': // app X
                Cell.Number += 8;
            'U': // app S
                Cell.Number += 9;
            'Y':
                Cell.Number += 10;
            'W':
                Cell.Number += 11;
            else
                exit;
        end;
        Codeunit.Run(Codeunit::"LT CO Order Log", Cell);
    end;
}
