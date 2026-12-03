// Probe of what the virtual table "Page Metadata" (2000000138) shows during the install of an app, next to AllObj and a TableRelation
// to AllObj (al-runner issue 9977, probe B; test: tests/al-language/install-upgrade/install-triggers/PmInstallTests.al).
// The install code of A, B and D (per database and per company; codeunit 54508 below, 54519 in xapp-b/PmInstallXb.al, 54522 in
// xapp-d/PmInstallXd.al) calls Probe of the hub below. A, B and D each have one table and one API page on it (publisher 'ltpmi', group
// 'pmi'). For each of A, B and D (the installing app itself included) Probe notes whether NavApp.GetModuleInfo finds the app, what
// Page Metadata Get returns for its API page (SourceTable, PageType, APIPublisher, APIGroup, Name), whether AllObj has its table and
// its page, and whether a Validate of the table id into a field with TableRelation = AllObj."Object ID" where("Object Type" =
// const(Table)) works (the error text when not). Then it runs the reporter's install loop: the API pages of the group (Page Metadata
// filtered on APIPublisher, APIGroup, PageType API and SourceTable > 0), each page's source table validated into that field.
// B and D depend on A and have no dependency path to each other.
// Install code must never fail (check-install-triggers.py): every read and the Validate run in TryFunctions that write nothing, and the
// only write is `if Insert() then;` into the DataPerCompany = false table 54503.
// local object: the test asserts which pages and tables of which app Page Metadata and AllObj show during an install.

table 54503 "LT PMI Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Seq; Integer) { AutoIncrement = true; }
        field(2; Who; Text[10]) { }
        field(3; Phase; Text[10]) { }
        field(4; Company; Text[60]) { }
        field(5; Item; Text[60]) { }
        field(6; Value; Text[250]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
        key(BySession; Who, Phase, Company, Item) { }
    }
}

// The field the reporter's install code validates each API page's source table into.
table 54506 "LT PMI Field Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Page ID"; Integer) { }
        field(2; "Table ID"; Integer)
        {
            TableRelation = AllObj."Object ID" where("Object Type" = const(Table));
        }
    }

    keys { key(PK; "Page ID") { Clustered = true; } }
}

table 54504 "LT PMI XA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

page 54505 "LT PMI XA Row API"
{
    APIGroup = 'pmi';
    APIPublisher = 'ltpmi';
    APIVersion = 'v1.0';
    DelayedInsert = true;
    EntityName = 'pmiXaRow';
    EntitySetName = 'pmiXaRows';
    PageType = API;
    SourceTable = "LT PMI XA Row";

    layout
    {
        area(Content)
        {
            field(number; Rec."No.") { }
            field(description; Rec.Description) { }
        }
    }
}

codeunit 54507 "LT PMI Hub"
{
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
        Result.Add('D');
        exit(Result);
    end;

    procedure AppIdText(Letter: Text): Text
    begin
        case Letter of
            'A':
                exit('cd6a4292-f27b-4af9-89bc-15a5956f5c71');
            'B':
                exit('c87ced6d-11a6-4ad2-87c7-ac10083d0a2f');
            'D':
                exit('e92be076-de11-44ed-895e-17031341df29');
        end;
    end;

    procedure PageId(Letter: Text): Integer
    begin
        case Letter of
            'A':
                exit(54505);
            'B':
                exit(54518);
            'D':
                exit(54521);
        end;
    end;

    procedure TableId(Letter: Text): Integer
    begin
        case Letter of
            'A':
                exit(54504);
            'B':
                exit(54517);
            'D':
                exit(54520);
        end;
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
            Note('mod:' + Letter, ModuleText(Letter));
            Note('pm:' + Letter, PmGet(PageId(Letter)));
            Note('aot:' + Letter, AllObjGet(0, TableId(Letter)));
            Note('aop:' + Letter, AllObjGet(1, PageId(Letter)));
            Note('val:' + Letter, ValidateText(PageId(Letter), TableId(Letter)));
        end;
        Note('pmset', PmSet());
        Note('pmcount', PmCount());
        Note('repro', Repro());
    end;

    local procedure Note(Item: Text; Value: Text)
    var
        Row: Record "LT PMI Log";
    begin
        Row.Who := CopyStr(CurWho, 1, MaxStrLen(Row.Who));
        Row.Phase := CopyStr(CurPhase, 1, MaxStrLen(Row.Phase));
        Row.Company := CopyStr(CurCompany, 1, MaxStrLen(Row.Company));
        Row.Item := CopyStr(Item, 1, MaxStrLen(Row.Item));
        Row.Value := CopyStr(Value, 1, MaxStrLen(Row.Value));
        if Row.Insert() then;
    end;

    procedure ModuleText(Letter: Text): Text
    var
        Found: Boolean;
    begin
        if TryModuleInfo(AppIdText(Letter), Found) then
            exit(Format(Found));
        exit('raised ' + GetLastErrorCode());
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

    // Value: No, or Yes|src=<SourceTable>|type=<PageType>|pub=<APIPublisher>|grp=<APIGroup>|name=<Name>.
    procedure PmGet(Id: Integer): Text
    var
        Result: Text;
    begin
        if TryPmGet(Id, Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryPmGet(Id: Integer; var Result: Text)
    var
        PageMetadata: Record "Page Metadata";
    begin
        if not PageMetadata.Get(Id) then begin
            Result := 'No';
            exit;
        end;
        Result := 'Yes|src=' + Format(PageMetadata.SourceTable) + '|type=' + Format(PageMetadata.PageType) + '|pub=' + PageMetadata.APIPublisher +
            '|grp=' + PageMetadata.APIGroup + '|name=' + PageMetadata.Name;
    end;

    // Kind: 0 Table, 1 Page. Value: Yes or No.
    procedure AllObjGet(Kind: Integer; Id: Integer): Text
    var
        Result: Text;
    begin
        if TryAllObjGet(Kind, Id, Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryAllObjGet(Kind: Integer; Id: Integer; var Result: Text)
    var
        Obj: Record AllObj;
        Found: Boolean;
    begin
        if Kind = 0 then
            Found := Obj.Get(Obj."Object Type"::Table, Id)
        else
            Found := Obj.Get(Obj."Object Type"::Page, Id);
        Result := Format(Found);
    end;

    // Value: ok, or raised <error code>: <error text>.
    procedure ValidateText(PageId: Integer; TableId: Integer): Text
    begin
        if TryValidate(PageId, TableId) then
            exit('ok');
        exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryValidate(PageId: Integer; TableId: Integer)
    var
        Setup: Record "LT PMI Field Setup";
    begin
        Setup.Init();
        Setup."Page ID" := PageId;
        Setup.Validate("Table ID", TableId);
    end;

    local procedure FilterGroup(var PageMetadata: Record "Page Metadata")
    begin
        PageMetadata.SetRange(APIPublisher, 'ltpmi');
        PageMetadata.SetRange(APIGroup, 'pmi');
        PageMetadata.SetRange(PageType, PageMetadata.PageType::API);
    end;

    // The reporter's filter: the API pages of the group with a source table. Value: <page id>:<source table> joined by ','.
    procedure PmSet(): Text
    var
        Result: Text;
    begin
        if TryPmSet(Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryPmSet(var Result: Text)
    var
        PageMetadata: Record "Page Metadata";
    begin
        Result := '';
        FilterGroup(PageMetadata);
        PageMetadata.SetFilter(SourceTable, '>%1', 0);
        if PageMetadata.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Format(PageMetadata.ID) + ':' + Format(PageMetadata.SourceTable);
            until PageMetadata.Next() = 0;
    end;

    // Value: the Count of the group's API pages (no SourceTable filter).
    procedure PmCount(): Text
    var
        Result: Text;
    begin
        if TryPmCount(Result) then
            exit(Result);
        exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryPmCount(var Result: Text)
    var
        PageMetadata: Record "Page Metadata";
    begin
        FilterGroup(PageMetadata);
        Result := Format(PageMetadata.Count());
    end;

    // The reporter's install loop without its Insert: each page of PmSet, its source table validated into "Table ID".
    // Value: <page id>=ok or <page id>=raised <code>: <text>, joined by ' / '.
    procedure Repro(): Text
    var
        Ids: List of [Integer];
        Sources: List of [Integer];
        Result: Text;
        I: Integer;
    begin
        if not TryReproRows(Ids, Sources) then
            exit('raised ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        for I := 1 to Ids.Count() do begin
            if Result <> '' then
                Result += ' / ';
            Result += Format(Ids.Get(I)) + '=' + ValidateText(Ids.Get(I), Sources.Get(I));
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReproRows(var Ids: List of [Integer]; var Sources: List of [Integer])
    var
        PageMetadata: Record "Page Metadata";
    begin
        FilterGroup(PageMetadata);
        PageMetadata.SetFilter(SourceTable, '>%1', 0);
        if PageMetadata.FindSet() then
            repeat
                Ids.Add(PageMetadata.ID);
                Sources.Add(PageMetadata.SourceTable);
            until PageMetadata.Next() = 0;
    end;
}

codeunit 54508 "LT PMI XA Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Hub: Codeunit "LT PMI Hub";
    begin
        Hub.Probe('A', 'db');
    end;

    trigger OnInstallAppPerCompany()
    var
        Hub: Codeunit "LT PMI Hub";
    begin
        Hub.Probe('A', 'co');
    end;
}
