// Probe of what the virtual tables "CodeUnit Metadata" (2000000137) and "Feature Key" (2000000211) show during an app's install
// (al-runner issue 6924). The install code of A, B and D (per database and per company; codeunit 96293 below, 96298 in
// xapp-b/CmFkInstallXb.al, 96307 in xapp-d/CmFkInstallXd.al) and A's OnCompanyOpen subscriber 96294 (only in an install session)
// call Probe of the hub below. Probe notes, for one session: for each target codeunit of the apps A, B, C, D, N, T and the main app Z,
// what Get and a FindSet with SetRange(ID) return (and Name, SubType, TableNo); a Get and a FindSet of an id that has no codeunit; the
// unfiltered Count; the Count of the five named CMFK codeunits of A, B and D (FilterListed); the row count per "App ID"; the apps
// in "NAV App Installed App"; whether NavApp.GetModuleInfo finds each fixture app; and every Feature Key row with its Enabled value.
// The test "LT CMFK Install Tests" (75664, tests/al-language/install-upgrade/install-triggers/CmFkInstallTests.al) runs the same Probe in
// the test session and compares.
// Install code must never fail (check-install-triggers.py): every read runs in a TryFunction that writes nothing, and the only write is
// `if Insert() then;` into the DataPerCompany = false table 96291.
// local object: the test asserts which CodeUnit Metadata and Feature Key rows an install session reads.

table 96291 "LT CMFK Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Who; Text[30]) { }
        field(3; Phase; Text[10]) { }
        field(4; Company; Text[60]) { }
        field(5; Item; Text[100]) { }
        field(6; Value; Text[250]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
        key(BySession; Who, Phase, Company, Item) { }
    }
}

codeunit 96292 "LT CMFK Hub"
{
    // TableNo is set so that the TableNo column of this codeunit has a value that is not 0.
    TableNo = "LT CMFK Log";

    trigger OnRun()
    begin
    end;

    var
        CurWho: Text;
        CurPhase: Text;
        CurCompany: Text;

    procedure Letters(): List of [Text]
    var
        Result: List of [Text];
    begin
        Result.Add('A');
        Result.Add('B');
        Result.Add('C');
        Result.Add('D');
        Result.Add('N');
        Result.Add('T');
        Result.Add('Z');
        exit(Result);
    end;

    procedure AppIdText(Letter: Text): Text
    begin
        case Letter of
            'A':
                exit('cd6a4292-f27b-4af9-89bc-15a5956f5c71');
            'B':
                exit('c87ced6d-11a6-4ad2-87c7-ac10083d0a2f');
            'C':
                exit('0df0fadc-d339-4b0f-a1d5-51dc51f10900');
            'D':
                exit('e92be076-de11-44ed-895e-17031341df29');
            'N':
                exit('01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53');
            'T':
                exit('f7c3b9d2-6a41-4e85-8d0f-b3a97c5e1d26');
            'Z':
                exit('a1b2c3d4-e5f6-7890-abcd-ef1234567890');
        end;
    end;

    // The codeunit of each app that the probe looks up: A this hub, B and D their install codeunits, C, N, T an existing subscriber
    // codeunit, Z the test codeunit of the main app.
    procedure TargetId(Letter: Text): Integer
    begin
        case Letter of
            'A':
                exit(96292);
            'B':
                exit(96298);
            'C':
                exit(61125);
            'D':
                exit(96307);
            'N':
                exit(97810);
            'T':
                exit(97815);
            'Z':
                exit(75664);
        end;
    end;

    // An id that has no codeunit in any app (it is the id of the log table above).
    procedure NoCodeunitId(): Integer
    begin
        exit(96291);
    end;

    // Filters Meta on the five CMFK codeunits of the apps A, B and D by name (a closed list, check-id-ranges.py).
    procedure FilterListed(var Meta: Record "CodeUnit Metadata")
    begin
        Meta.SetFilter(Name, '%1|%2|%3|%4|%5', 'LT CMFK Hub', 'LT CMFK XA Install', 'LT CMFK XA Subs', 'LT CMFK XB Install',
            'LT CMFK XD Install');
    end;

    // The letters of the fixture apps NavApp.GetModuleInfo finds now, in the order of Letters().
    procedure FoundLetters(): Text
    var
        Letter: Text;
        Found: Boolean;
        Result: Text;
    begin
        foreach Letter in Letters() do
            if TryModuleInfo(AppIdText(Letter), Found) then
                if Found then
                    Result += Letter;
        exit(Result);
    end;

    procedure Probe(Who: Text; Phase: Text)
    var
        Letter: Text;
    begin
        CurWho := Who;
        CurPhase := Phase;
        CurCompany := CompanyName();
        Note('start', '');
        foreach Letter in Letters() do begin
            ModuleRow(Letter);
            GetRow(Letter);
            SetRow(Letter);
        end;
        NoRow();
        Counts();
        PerApp();
        Installed();
        FeatureKeys();
    end;

    local procedure Note(Item: Text; Value: Text)
    var
        Row: Record "LT CMFK Log";
    begin
        Row.Who := CopyStr(CurWho, 1, MaxStrLen(Row.Who));
        Row.Phase := CopyStr(CurPhase, 1, MaxStrLen(Row.Phase));
        Row.Company := CopyStr(CurCompany, 1, MaxStrLen(Row.Company));
        Row.Item := CopyStr(Item, 1, MaxStrLen(Row.Item));
        Row.Value := CopyStr(Value, 1, MaxStrLen(Row.Value));
        if Row.Insert() then;
    end;

    local procedure ModuleRow(Letter: Text)
    var
        Found: Boolean;
    begin
        if TryModuleInfo(AppIdText(Letter), Found) then
            Note('mod:' + Letter, Format(Found))
        else
            Note('mod:' + Letter, 'error ' + GetLastErrorCode());
    end;

    // Value: No, or Yes|Name|SubType|TableNo.
    local procedure GetRow(Letter: Text)
    var
        Found: Boolean;
        Columns: Text;
    begin
        if TryGet(TargetId(Letter), Found, Columns) then begin
            if Found then
                Note('get:' + Letter, 'Yes|' + Columns)
            else
                Note('get:' + Letter, 'No');
        end else
            Note('get:' + Letter, 'error ' + GetLastErrorCode());
    end;

    // Value: the number of rows a FindSet with SetRange(ID, <target>) returns.
    local procedure SetRow(Letter: Text)
    var
        Rows: Integer;
    begin
        if TrySet(TargetId(Letter), Rows) then
            Note('set:' + Letter, Format(Rows))
        else
            Note('set:' + Letter, 'error ' + GetLastErrorCode());
    end;

    local procedure NoRow()
    var
        Found: Boolean;
        Columns: Text;
        Rows: Integer;
    begin
        if TryGet(NoCodeunitId(), Found, Columns) then
            Note('nf:get', Format(Found))
        else
            Note('nf:get', 'error ' + GetLastErrorCode());
        if TrySet(NoCodeunitId(), Rows) then
            Note('nf:set', Format(Rows))
        else
            Note('nf:set', 'error ' + GetLastErrorCode());
    end;

    local procedure Counts()
    var
        Total: Integer;
        InRange: Integer;
    begin
        if TryCounts(Total, InRange) then begin
            Note('count', Format(Total, 0, 9));
            Note('range', Format(InRange, 0, 9));
        end else
            Note('count', 'error ' + GetLastErrorCode());
    end;

    local procedure PerApp()
    var
        PerAppId: Dictionary of [Guid, Integer];
        AppId: Guid;
    begin
        if not TryPerApp(PerAppId) then begin
            Note('cm:error', GetLastErrorCode());
            exit;
        end;
        foreach AppId in PerAppId.Keys() do
            Note('cm:' + Format(AppId), Format(PerAppId.Get(AppId), 0, 9));
    end;

    local procedure Installed()
    var
        Apps: List of [Guid];
        AppId: Guid;
    begin
        if not TryInstalled(Apps) then begin
            Note('inst:error', GetLastErrorCode());
            exit;
        end;
        foreach AppId in Apps do
            Note('inst:' + Format(AppId), '');
    end;

    local procedure FeatureKeys()
    var
        Keys: Dictionary of [Text, Text];
        Id: Text;
    begin
        if not TryFeatureKeys(Keys) then begin
            Note('fk:error', GetLastErrorCode());
            exit;
        end;
        Note('fkn', Format(Keys.Count(), 0, 9));
        foreach Id in Keys.Keys() do
            Note('fk:' + Id, Keys.Get(Id));
    end;

    [TryFunction]
    local procedure TryModuleInfo(AppIdText: Text; var Found: Boolean)
    var
        Info: ModuleInfo;
        AppId: Guid;
    begin
        Evaluate(AppId, AppIdText);
        Found := NavApp.GetModuleInfo(AppId, Info);
    end;

    [TryFunction]
    local procedure TryGet(Id: Integer; var Found: Boolean; var Columns: Text)
    var
        Meta: Record "CodeUnit Metadata";
    begin
        Found := Meta.Get(Id);
        if Found then
            Columns := Meta.Name + '|' + Format(Meta.SubType) + '|' + Format(Meta.TableNo, 0, 9);
    end;

    [TryFunction]
    local procedure TrySet(Id: Integer; var Rows: Integer)
    var
        Meta: Record "CodeUnit Metadata";
    begin
        Rows := 0;
        Meta.SetRange(ID, Id);
        if Meta.FindSet() then
            repeat
                Rows += 1;
            until Meta.Next() = 0;
    end;

    [TryFunction]
    local procedure TryCounts(var Total: Integer; var InRange: Integer)
    var
        Meta: Record "CodeUnit Metadata";
    begin
        Total := Meta.Count();
        FilterListed(Meta);
        InRange := Meta.Count();
    end;

    [TryFunction]
    local procedure TryPerApp(var PerAppId: Dictionary of [Guid, Integer])
    var
        Meta: Record "CodeUnit Metadata";
    begin
        Clear(PerAppId);
        if Meta.FindSet() then
            repeat
                if PerAppId.ContainsKey(Meta."App ID") then
                    PerAppId.Set(Meta."App ID", PerAppId.Get(Meta."App ID") + 1)
                else
                    PerAppId.Add(Meta."App ID", 1);
            until Meta.Next() = 0;
    end;

    [TryFunction]
    local procedure TryInstalled(var Apps: List of [Guid])
    var
        App: Record "NAV App Installed App";
    begin
        Clear(Apps);
        if App.FindSet() then
            repeat
                Apps.Add(App."App ID");
            until App.Next() = 0;
    end;

    [TryFunction]
    local procedure TryFeatureKeys(var Keys: Dictionary of [Text, Text])
    var
        FeatureKey: Record "Feature Key";
    begin
        Clear(Keys);
        if FeatureKey.FindSet() then
            repeat
                Keys.Add(FeatureKey.ID, Format(FeatureKey.Enabled));
            until FeatureKey.Next() = 0;
    end;
}

codeunit 96293 "LT CMFK XA Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Hub: Codeunit "LT CMFK Hub";
    begin
        Hub.Probe('A', 'db');
    end;

    trigger OnInstallAppPerCompany()
    var
        Hub: Codeunit "LT CMFK Hub";
    begin
        Hub.Probe('A', 'co');
    end;
}

// A's OnCompanyOpen subscriber probes only in an install session. Who is 'S:' plus the letters of the fixture apps NavApp.GetModuleInfo
// finds at that moment (the installing app and the apps installed before it).
codeunit 96294 "LT CMFK XA Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    var
        Hub: Codeunit "LT CMFK Hub";
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Hub.Probe('S:' + Hub.FoundLetters(), 'oco');
    end;
}
