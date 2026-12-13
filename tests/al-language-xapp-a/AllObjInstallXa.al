// Probe of what AllObj and AllObjWithCaption show during the install of another app (al-runner issues 8954 and 6924).
// The install code of A, B and D (per database and per company; codeunits 94694 below, 61385 in xapp-b/AllObjInstallXb.al, 61395 in
// xapp-d/AllObjInstallXd.al) calls Probe of the hub below. For each of the apps A, B and D (the installing app itself included) Probe notes whether
// AllObj and AllObjWithCaption have a row for that app's table (types Table and TableData) and install codeunit, whether NAV App Installed App has
// the app and whether NavApp.GetModuleInfo finds it. Then it counts the AllObj and AllObjWithCaption rows filtered on "App Package ID", for every
// package id of the main test app and of XApp A, B, C, D, N and T (one named object each, see TryPackages). B and D have no dependency path to each other, both depend on A.
// The test "LT Y79 Install Unrelated" (94170, tests/al-language/install-upgrade/install-triggers/Y79InstallUnrelated.al) reads the notes back
// and orders the installs by the first note of each app.
// Install code must never fail (check-install-triggers.py): every read runs in a TryFunction that writes nothing, and the only write is
// `if Insert() then;` into the DataPerCompany = false table 94696.
// Probe also calls Columns (al-runner issue 9807; test "LT AllObj Install Columns", tests/al-language/install-upgrade/install-triggers/
// AllObjInstallColumns.al): the column values of the Table and TableData rows of AllObj and AllObjWithCaption for the tables of A, B and D,
// two more tables of B and D in a namespace (AllObjInstallNsXb.al, AllObjInstallNsXd.al), two platform tables and a Base Application table.
// Its tags start with 'col|', so the notes the Y79 test reads (tags that start with the app letter) do not change.
// Probe also calls CodeunitLookups (al-runner issue 6924, same test file): the "Object Caption" and "Object Name" of the Codeunit rows of
// AllObjWithCaption for the install codeunits of A, B and D, read through lookup FlowFields of table 94698 and CalcFields. Tags start with 'cu|'.
// local object: the test asserts which objects of which app AllObj shows during an install.

table 94696 "INS AllObj Inst Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[100]) { }
        field(3; Value; Text[250]) { }
    }

    keys { key(PK; Seq) { Clustered = true; } }
}

table 94697 "INS AllObj Inst XA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// al-runner issue 6924: lookup FlowFields into the Codeunit rows of AllObjWithCaption, as "AIT Test Method Line"."Codeunit Name" of the AI Test
// Toolkit reads them. The hub only sets "Cu ID" and calls CalcFields; it never inserts a row.
table 94698 "INS AllObj Inst Cu Lookup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Cu ID"; Integer) { }
        field(3; "Cu Caption"; Text[249])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(AllObjWithCaption."Object Caption" where("Object Type" = const(Codeunit), "Object ID" = field("Cu ID")));
        }
        field(4; "Cu Name"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(AllObjWithCaption."Object Name" where("Object Type" = const(Codeunit), "Object ID" = field("Cu ID")));
        }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 94693 "INS AllObj Inst Hub"
{
    procedure Probe(App: Text; Phase: Text)
    begin
        Note(App + '|' + Phase + '|start', '');
        ProbeApp(App, Phase, 'A', 'cd6a4292-f27b-4af9-89bc-15a5956f5c71', 94697, 94694);
        ProbeApp(App, Phase, 'B', 'c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', 61386, 61385);
        ProbeApp(App, Phase, 'D', 'e92be076-de11-44ed-895e-17031341df29', 61396, 61395);
        PackageCounts(App, Phase);
        Columns(App, Phase);
        CodeunitLookups(App, Phase);
    end;

    local procedure Note(Tag: Text; Value: Text)
    var
        Row: Record "INS AllObj Inst Log";
    begin
        Row.Tag := CopyStr(Tag, 1, MaxStrLen(Row.Tag));
        Row.Value := CopyStr(Value, 1, MaxStrLen(Row.Value));
        if Row.Insert() then;
    end;

    local procedure ProbeApp(App: Text; Phase: Text; Other: Text; OtherIdText: Text; TableId: Integer; CodeunitId: Integer)
    var
        Where: Text;
        Found: Boolean;
    begin
        Where := App + '|' + Phase + '|' + Other + '|';
        if TryInstalled(OtherIdText, Found) then
            Note(Where + 'installed', Format(Found))
        else
            Note(Where + 'installed', 'error ' + GetLastErrorCode());
        if TryModuleInfo(OtherIdText, Found) then
            Note(Where + 'moduleinfo', Format(Found))
        else
            Note(Where + 'moduleinfo', 'error ' + GetLastErrorCode());
        AllObjRow(Where + 'allobj table', 0, TableId);
        AllObjRow(Where + 'allobj tabledata', 1, TableId);
        AllObjRow(Where + 'allobj codeunit', 2, CodeunitId);
        CaptionRow(Where + 'caption table', 0, TableId);
        CaptionRow(Where + 'caption tabledata', 1, TableId);
        CaptionRow(Where + 'caption codeunit', 2, CodeunitId);
    end;

    // Kind: 0 Table, 1 TableData, 2 Codeunit. The value is Yes or No, and for a found row its "App Package ID" after '|'.
    local procedure AllObjRow(Tag: Text; Kind: Integer; Id: Integer)
    var
        Found: Boolean;
        Pkg: Guid;
    begin
        if TryAllObj(Kind, Id, Found, Pkg) then begin
            if Found then
                Note(Tag, 'Yes|' + Format(Pkg))
            else
                Note(Tag, 'No');
        end else
            Note(Tag, 'error ' + GetLastErrorCode());
    end;

    local procedure CaptionRow(Tag: Text; Kind: Integer; Id: Integer)
    var
        Found: Boolean;
        Pkg: Guid;
    begin
        if TryCaption(Kind, Id, Found, Pkg) then begin
            if Found then
                Note(Tag, 'Yes|' + Format(Pkg))
            else
                Note(Tag, 'No');
        end else
            Note(Tag, 'error ' + GetLastErrorCode());
    end;

    // For the package id of each app that owns one of the named objects in TryPackages: the count of AllObj and of AllObjWithCaption rows
    // filtered on that "App Package ID" alone. Tag: App|Phase|pkg|<package id>, value: allobj=<n>;caption=<n>.
    local procedure PackageCounts(App: Text; Phase: Text)
    var
        Packages: List of [Guid];
        Pkg: Guid;
        ObjCount: Integer;
        CapCount: Integer;
    begin
        if not TryPackages(Packages) then begin
            Note(App + '|' + Phase + '|pkg|error', GetLastErrorCode());
            exit;
        end;
        foreach Pkg in Packages do
            if TryCounts(Pkg, ObjCount, CapCount) then
                Note(App + '|' + Phase + '|pkg|' + Format(Pkg), 'allobj=' + Format(ObjCount) + ';caption=' + Format(CapCount))
            else
                Note(App + '|' + Phase + '|pkg|' + Format(Pkg), 'error ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryInstalled(OtherIdText: Text; var Found: Boolean)
    var
        Installed: Record "NAV App Installed App";
        AppId: Guid;
    begin
        Evaluate(AppId, OtherIdText);
        Found := Installed.Get(AppId);
    end;

    [TryFunction]
    local procedure TryModuleInfo(OtherIdText: Text; var Found: Boolean)
    var
        Info: ModuleInfo;
        AppId: Guid;
    begin
        Evaluate(AppId, OtherIdText);
        Found := NavApp.GetModuleInfo(AppId, Info);
    end;

    [TryFunction]
    local procedure TryAllObj(Kind: Integer; Id: Integer; var Found: Boolean; var Pkg: Guid)
    var
        Obj: Record AllObj;
    begin
        case Kind of
            0:
                Found := Obj.Get(Obj."Object Type"::Table, Id);
            1:
                Found := Obj.Get(Obj."Object Type"::TableData, Id);
            2:
                Found := Obj.Get(Obj."Object Type"::Codeunit, Id);
        end;
        if Found then
            Pkg := Obj."App Package ID";
    end;

    [TryFunction]
    local procedure TryCaption(Kind: Integer; Id: Integer; var Found: Boolean; var Pkg: Guid)
    var
        Obj: Record AllObjWithCaption;
    begin
        case Kind of
            0:
                Found := Obj.Get(Obj."Object Type"::Table, Id);
            1:
                Found := Obj.Get(Obj."Object Type"::TableData, Id);
            2:
                Found := Obj.Get(Obj."Object Type"::Codeunit, Id);
        end;
        if Found then
            Pkg := Obj."App Package ID";
    end;

    [TryFunction]
    local procedure TryPackages(var Packages: List of [Guid])
    var
        Obj: Record AllObj;
    begin
        // One named object per app (main test app, XApp A, B, C, D, N, T), single ids only (CONTRIBUTING.md, standing rule 10).
        Obj.SetFilter("Object Type", '%1|%2', Obj."Object Type"::Table, Obj."Object Type"::Codeunit);
        Obj.SetFilter("Object ID", '61121|61386|61396|94170|94697|97810|97815');
        if Obj.FindSet() then
            repeat
                if not Packages.Contains(Obj."App Package ID") then
                    Packages.Add(Obj."App Package ID");
            until Obj.Next() = 0;
    end;

    [TryFunction]
    local procedure TryCounts(Pkg: Guid; var ObjCount: Integer; var CapCount: Integer)
    var
        Obj: Record AllObj;
        Cap: Record AllObjWithCaption;
    begin
        Obj.SetRange("App Package ID", Pkg);
        ObjCount := Obj.Count();
        Cap.SetRange("App Package ID", Pkg);
        CapCount := Cap.Count();
    end;

    // al-runner issue 9807: the columns of the AllObj and AllObjWithCaption rows of the tables below, read the same way here and in the test
    // session (AllObjInstallColumns.al compares). Tags: col|<installing app>|<phase>|<target>|<row>, row ao0/ao1 = AllObj Table/TableData,
    // ac0/ac1 = AllObjWithCaption Table/TableData (names, caption, subtype, namespace), ai0/ai1 = AllObjWithCaption Table/TableData (ids).
    procedure ColTargets(var Labels: List of [Text]; var Ids: List of [Integer])
    begin
        Labels.Add('A');
        Ids.Add(94697);
        Labels.Add('B');
        Ids.Add(61386);
        Labels.Add('D');
        Ids.Add(61396);
        Labels.Add('Bns');
        Ids.Add(61387);
        Labels.Add('Dns');
        Ids.Add(61397);
        Labels.Add('AllObj');
        Ids.Add(2000000038);
        Labels.Add('Company');
        Ids.Add(2000000006);
        Labels.Add('Contact');
        Ids.Add(5050);
    end;

    procedure ColRows(): List of [Text]
    var
        Result: List of [Text];
    begin
        Result.Add('ao0');
        Result.Add('ao1');
        Result.Add('ac0');
        Result.Add('ac1');
        Result.Add('ai0');
        Result.Add('ai1');
        exit(Result);
    end;

    local procedure Columns(App: Text; Phase: Text)
    var
        Labels: List of [Text];
        Ids: List of [Integer];
        RowName: Text;
        I: Integer;
    begin
        ColTargets(Labels, Ids);
        for I := 1 to Labels.Count() do
            foreach RowName in ColRows() do
                Note('col|' + App + '|' + Phase + '|' + Labels.Get(I) + '|' + RowName, ColDescribe(RowName, Ids.Get(I)));
    end;

    // The text of one row: 'No' when Get does not find it, else the column values, then FindFirst and Count of the row filtered on its
    // type and id. A read that raises gives 'raised <code>'.
    procedure ColDescribe(RowName: Text; Id: Integer): Text
    var
        Result: Text;
    begin
        if TryColDescribe(RowName, Id, Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryColDescribe(RowName: Text; Id: Integer; var Result: Text)
    var
        Obj: Record AllObj;
        Cap: Record AllObjWithCaption;
        Found: Boolean;
    begin
        if RowName.StartsWith('ao') then begin
            if RowName.EndsWith('0') then
                Found := Obj.Get(Obj."Object Type"::Table, Id)
            else
                Found := Obj.Get(Obj."Object Type"::TableData, Id);
            if not Found then begin
                Result := 'No';
                exit;
            end;
            Result := 'name=' + Obj."Object Name";
#if BC29PLUS
            Result += ';name5=' + Obj.Name;
#endif
            Result += ';ns=' + Obj."AL Namespace" + ';pkg=' + Format(Obj."App Package ID") + ';rt=' + Format(Obj."App Runtime Package ID");
            Obj.SetRange("Object Type", Obj."Object Type");
            Obj.SetRange("Object ID", Id);
            Result += ';findfirst=' + Format(Obj.FindFirst()) + ';count=' + Format(Obj.Count());
            exit;
        end;
        if RowName.EndsWith('0') then
            Found := Cap.Get(Cap."Object Type"::Table, Id)
        else
            Found := Cap.Get(Cap."Object Type"::TableData, Id);
        if not Found then begin
            Result := 'No';
            exit;
        end;
        if RowName.StartsWith('ac') then begin
            Result := 'name=' + Cap."Object Name";
#if BC29PLUS
            Result += ';name5=' + Cap.Name;
#endif
            Result += ';caption=' + Cap."Object Caption" + ';subtype=' + Cap."Object Subtype" + ';ns=' + Cap."AL Namespace";
        end else begin
            Cap.SetRange("Object Type", Cap."Object Type");
            Cap.SetRange("Object ID", Id);
            Result := 'pkg=' + Format(Cap."App Package ID") + ';rt=' + Format(Cap."App Runtime Package ID") + ';app=' + Format(Cap."App ID") +
                ';findfirst=' + Format(Cap.FindFirst()) + ';count=' + Format(Cap.Count());
        end;
    end;

    // al-runner issue 6924: the install codeunits of A, B and D, read through the lookup FlowFields of table 94698. Tags: cu|<installing app>|
    // <phase>|<target app>.
    procedure CuTargets(var Labels: List of [Text]; var Ids: List of [Integer])
    begin
        Labels.Add('A');
        Ids.Add(94694);
        Labels.Add('B');
        Ids.Add(61385);
        Labels.Add('D');
        Ids.Add(61395);
    end;

    local procedure CodeunitLookups(App: Text; Phase: Text)
    var
        Labels: List of [Text];
        Ids: List of [Integer];
        I: Integer;
    begin
        CuTargets(Labels, Ids);
        for I := 1 to Labels.Count() do
            Note('cu|' + App + '|' + Phase + '|' + Labels.Get(I), CuDescribe(Ids.Get(I)));
    end;

    // The FlowField values for codeunit Id; a CalcFields that raises gives 'raised <code>'.
    procedure CuDescribe(Id: Integer): Text
    var
        Result: Text;
    begin
        if TryCuDescribe(Id, Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryCuDescribe(Id: Integer; var Result: Text)
    var
        Lookup: Record "INS AllObj Inst Cu Lookup";
    begin
        Lookup."Cu ID" := Id;
        Lookup.CalcFields("Cu Caption", "Cu Name");
        Result := 'caption=' + Lookup."Cu Caption" + ';name=' + Lookup."Cu Name";
    end;
}

codeunit 94694 "INS AllObj Inst XA Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Hub: Codeunit "INS AllObj Inst Hub";
    begin
        Hub.Probe('A', 'db');
    end;

    trigger OnInstallAppPerCompany()
    var
        Hub: Codeunit "INS AllObj Inst Hub";
    begin
        Hub.Probe('A', 'co');
    end;
}
