// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// Log of the order-rule probe (tests/al-language/install-upgrade/IeOrderRuleTests.al, al-runner issue 10774). Fixtures U, V, W and Y each
//   subscribe to Company Triggers and write one row per call, only in an Install or Upgrade context. No install code: the rows come from
//   subscribers of the apps installed after this one.
// BC versions: 27 - 29

table 74494 "LT IO Log"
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

codeunit 74495 "LT IO Writer"
{
    procedure Write(AppLetter: Text; Kind: Text)
    var
        Log: Record "LT IO Log";
    begin
        if not (Session.GetExecutionContext() in [ExecutionContext::Install, ExecutionContext::Upgrade]) then
            exit;
        Log.Init();
        Log.App := CopyStr(AppLetter, 1, MaxStrLen(Log.App));
        Log.Kind := CopyStr(Kind, 1, MaxStrLen(Log.Kind));
        Log.Company := CopyStr(CompanyName(), 1, MaxStrLen(Log.Company));
        Log."Session Id" := SessionId();
        if Log.Insert() then;
    end;
}
