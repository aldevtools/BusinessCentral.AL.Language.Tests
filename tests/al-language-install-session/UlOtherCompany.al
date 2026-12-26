// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-open-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-changecompany-method
// Scope: in-scope
// Fixtures for UlOtherCompanyTests.al: what the System Application tables 9008 "User Login" (per company) and 9011 "User
//   Environment Login" (per database) hold when this app reads them in a company other than the current one, in this app's
//   install session (company-open subscriber, per-company and per-database install code) and in the test session's company open.
// No Subtype = Install codeunit (check-install-triggers.py): the install code is two "Extension Triggers" subscribers.
// Both tables are Access = Internal, so every read goes through a RecordRef: the current company (RecordRef.Open(No)), a named
//   company (RecordRef.Open(No, false, Company)) and RecordRef.ChangeCompany(Company) after Open(No). Each read records the row
//   count, the rows of the current user (UserSecurityId()) and of other users, blank / not blank of the fields of the current user's
//   "User Login" row, and whether RecordRef.CurrentCompany() is the current company. Reads run in a TryFunction; the log row is
//   written after the read (no writes inside a TryFunction), only when the execution context is Install, as `if Insert() then;`
//   into a DataPerCompany = false table. In other sessions the first company open of the session is kept in this SingleInstance
//   codeunit (no write).
// BC versions: 27 - 29

table 75434 "LT ULO Read"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Kind; Text[40]) { }
        field(3; Company; Text[60]) { }
        field(4; Target; Text[60]) { }
        field(5; Method; Text[30]) { }
        field(6; "Table No"; Integer) { }
        field(7; Facts; Text[250]) { }
        field(8; Context; Text[30]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 75435 "LT ULO Subs"
{
    SingleInstance = true;

    var
        Snapshot: List of [Text];
        SnapshotTaken: Boolean;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        ReadAll('company open');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    begin
        ReadAll('install per company');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerDatabase', '', false, false)]
    local procedure InstallPerDatabase()
    begin
        ReadAll('install per database');
    end;

    local procedure ReadAll(Kind: Text)
    var
        Company: Record Company;
        Install: Boolean;
    begin
        Install := Session.GetExecutionContext() = ExecutionContext::Install;
        if not Install then begin
            if SnapshotTaken then
                exit;
            SnapshotTaken := true;
        end;
        Note(Install, Kind, '', 'current', 9008);
        Note(Install, Kind, '', 'current', 9011);
        if Company.FindSet() then
            repeat
                Note(Install, Kind, Company.Name, 'open company', 9008);
                Note(Install, Kind, Company.Name, 'change company', 9008);
                Note(Install, Kind, Company.Name, 'open company', 9011);
            until Company.Next() = 0;
    end;

    local procedure Note(Install: Boolean; Kind: Text; Target: Text; Method: Text; TableNo: Integer)
    var
        Log: Record "LT ULO Read";
        Facts: Text;
    begin
        Facts := Read(TableNo, Target, Method);
        if not Install then begin
            Snapshot.Add(Target + '|' + Method + '|' + Format(TableNo) + '|' + Facts);
            exit;
        end;
        Log.Init();
        Log.Kind := CopyStr(Kind, 1, MaxStrLen(Log.Kind));
        Log.Company := CopyStr(CompanyName(), 1, MaxStrLen(Log.Company));
        Log.Target := CopyStr(Target, 1, MaxStrLen(Log.Target));
        Log.Method := CopyStr(Method, 1, MaxStrLen(Log.Method));
        Log."Table No" := TableNo;
        Log.Facts := CopyStr(Facts, 1, MaxStrLen(Log.Facts));
        Log.Context := CopyStr(Format(Session.GetExecutionContext()), 1, MaxStrLen(Log.Context));
        if Log.Insert() then;
    end;

    // The reads of the first company open of this session that was not an install session: target|method|table|facts.
    procedure TakenAtCompanyOpen(): List of [Text]
    begin
        exit(Snapshot);
    end;

    procedure Read(TableNo: Integer; Target: Text; Method: Text): Text
    var
        Facts: Text;
    begin
        ClearLastError();
        if not TryRead(TableNo, Target, Method, Facts) then
            exit('error: ' + CopyStr(GetLastErrorText(), 1, 150));
        exit(Facts);
    end;

    [TryFunction]
    local procedure TryRead(TableNo: Integer; Target: Text; Method: Text; var Facts: Text)
    var
        RecRef: RecordRef;
        SidRef: FieldRef;
        Total: Integer;
        Own: Integer;
    begin
        case Method of
            'current':
                RecRef.Open(TableNo);
            'open company':
                RecRef.Open(TableNo, false, Target);
            'change company':
                begin
                    RecRef.Open(TableNo);
                    RecRef.ChangeCompany(Target);
                end;
        end;
        Total := RecRef.Count();
        SidRef := RecRef.Field(1);
        SidRef.SetRange(UserSecurityId());
        Own := RecRef.Count();
        Facts := 'rows=' + Format(Total) + '|current user=' + Format(Own) + '|other users=' + Format(Total - Own);
        if (TableNo = 9008) and RecRef.FindFirst() then
            Facts += '|first login blank=' + Format(Format(RecRef.Field(2).Value()) = '') +
                '|penultimate blank=' + Format(Format(RecRef.Field(3).Value()) = '') +
                '|last blank=' + Format(Format(RecRef.Field(4).Value()) = '');
        Facts += '|current company=' + Format(RecRef.CurrentCompany() = CompanyName());
        RecRef.Close();
    end;
}
