// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Probe (al-runner issue 9699; tests: tests/al-language/events/platform-triggers/LwLoginWrapperTests.al): load-once caches in
//   SingleInstance codeunits of a dependency app (XApp A) that two login subscribers of the same app fill NOT by calling them, but
//   through this app's own wrappers of the Global Triggers events. Each wrapper subscribes to
//   GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup, OnAfterOnDatabaseInsert and OnAfterOnDatabaseModify and raises its
//   own integration events; each cache subscribes only to the events of one wrapper.
//   - "LT LW XA Wrapper" (automatic subscriber, not SingleInstance) feeds:
//     - "LT LW XA Cache Empty": five Booleans and three temporary Records. The setup ask sets Checked and Activated := not
//       Setup.IsEmpty() on the EMPTY setup table 98900 and exits while not activated. The first insert or modify event sets Loaded,
//       keeps its table id, copies the empty setup into TempMon, Clear()s TempSub and leaves the filter "Company Name" = '' on it,
//       and sets MonLoaded. Disabled and TempUnused are never changed.
//     - "LT LW XA Cache Seeded": the same globals; Activated comes from a database read that is always true (AllObj holds table
//       98900); the first activated ask loads TempMon (no filter, rows 98902 and the corpus app's 70890) and TempSub (Clear(), the
//       filter "Company Name" = '', then three rows of which two match the filter). It answers OnDatabaseInsert/Modify = true for
//       the TempMon tables and notes their insert and modify events (InsertSeen at the first one).
//     - "LT LW XA Ask Log": notes the asks for this probe's tables and for 130450/130451, and the markers of the login subscribers.
//   - "LT LW XA Never Wrapper" (EventSubscriberInstance = Manual, never bound) feeds "LT LW XA Cache Never".
//   - "LT LW XA Local Wrapper" (Manual) feeds "LT LW XA Cache Local"; the first login subscriber binds it through a local variable
//     before its write and never unbinds it explicitly.
//   - "LT LW XA Kept Wrapper" (Manual) feeds "LT LW XA Cache Kept"; the first login subscriber binds it through a global of the
//     SingleInstance codeunit "LT LW XA Kept Holder".
//   The three manual caches load like the seeded one (Activated from AllObj, TempMon 98902 and 70890) and count their asks.
//   Login subscribers (ids above every other XApp A login subscriber, so they run last in XApp A): "LT LW XA Login One" writes one
//   row of 98902; "LT LW XA Login Two" writes a second row of 98902, a row of 98903 (not watched) and modifies a row of 98902.
//   Both write only when GuiAllowed() is true (not in background sessions).
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29

table 98900 "LT LW XA Empty Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Table Id"; Integer) { }
        field(2; Note; Text[30]) { }
    }

    keys { key(PK; "Table Id") { Clustered = true; } }
}

table 98901 "LT LW XA Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Company Name"; Text[30]) { }
    }

    keys { key(PK; "Code", "Company Name") { Clustered = true; } }
}

table 98902 "LT LW XA Write 1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 98903 "LT LW XA Write 2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Tag; Text[30]) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 98904 "LT LW XA Wrapper"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnLwSetup(TableId, OnDatabaseInsert, OnDatabaseModify, OnDatabaseDelete, OnDatabaseRename);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure AfterInsert(RecRef: RecordRef)
    begin
        OnLwInsert(RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseModify', '', false, false)]
    local procedure AfterModify(RecRef: RecordRef)
    begin
        OnLwModify(RecRef);
    end;

    [IntegrationEvent(false, false)]
    procedure OnLwSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnLwInsert(RecRef: RecordRef)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnLwModify(RecRef: RecordRef)
    begin
    end;
}

codeunit 98905 "LT LW XA Never Wrapper"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnNeverSetup(TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure AfterInsert(RecRef: RecordRef)
    begin
        OnNeverWrite('I', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseModify', '', false, false)]
    local procedure AfterModify(RecRef: RecordRef)
    begin
        OnNeverWrite('M', RecRef);
    end;

    [IntegrationEvent(false, false)]
    procedure OnNeverSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnNeverWrite(Kind: Text; RecRef: RecordRef)
    begin
    end;
}

codeunit 98906 "LT LW XA Local Wrapper"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnLocalSetup(TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure AfterInsert(RecRef: RecordRef)
    begin
        OnLocalWrite('I', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseModify', '', false, false)]
    local procedure AfterModify(RecRef: RecordRef)
    begin
        OnLocalWrite('M', RecRef);
    end;

    [IntegrationEvent(false, false)]
    procedure OnLocalSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnLocalWrite(Kind: Text; RecRef: RecordRef)
    begin
    end;
}

codeunit 98907 "LT LW XA Kept Wrapper"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        OnKeptSetup(TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', false, false)]
    local procedure AfterInsert(RecRef: RecordRef)
    begin
        OnKeptWrite('I', RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseModify', '', false, false)]
    local procedure AfterModify(RecRef: RecordRef)
    begin
        OnKeptWrite('M', RecRef);
    end;

    [IntegrationEvent(false, false)]
    procedure OnKeptSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnKeptWrite(Kind: Text; RecRef: RecordRef)
    begin
    end;
}

// singleinstance-shared-on-purpose: the probe is what the login leaves in these codeunits for the test session, read by two test
// codeunits (the second one also sees what the first one's writes changed).
codeunit 98908 "LT LW XA Kept Holder"
{
    SingleInstance = true;

    var
        KeptWrapper: Codeunit "LT LW XA Kept Wrapper";
        Bound: Boolean;

    procedure BindOnce()
    begin
        if Bound then
            exit;
        Bound := BindSubscription(KeptWrapper);
    end;

    procedure RawBound(): Text
    begin
        exit(Format(Bound));
    end;
}

codeunit 98909 "LT LW XA Ask Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwSetup', '', false, false)]
    local procedure LwSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        // 98902, 98903: this app's write tables; 70890, 70891: the corpus app's test tables; 130450, 130451: the test runner's tables.
        if TableId in [98902, 98903, 70890, 70891, 130450, 130451] then
            Entries.Add('T' + Format(TableId));
    end;

    procedure Mark(Tag: Text)
    begin
        Entries.Add('M' + Tag);
    end;

    procedure EntryCount(): Integer
    begin
        exit(Entries.Count());
    end;

    procedure EntryAt(Index: Integer): Text
    begin
        exit(Entries.Get(Index));
    end;
}

codeunit 98910 "LT LW XA Cache Empty"
{
    SingleInstance = true;

    var
        TempMon: Record "LT LW XA Empty Setup" temporary;
        TempSub: Record "LT LW XA Sub" temporary;
        TempUnused: Record "LT LW XA Empty Setup" temporary;
        Checked: Boolean;
        Activated: Boolean;
        Loaded: Boolean;
        MonLoaded: Boolean;
        Disabled: Boolean;
        LoadTable: Integer;
        Written: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwSetup', '', false, false)]
    local procedure LwSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Setup: Record "LT LW XA Empty Setup";
    begin
        if not Checked then begin
            Checked := true;
            Activated := not Setup.IsEmpty();
        end;
        if not Activated then
            exit;
        if TempMon.Get(TableId) then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwInsert', '', false, false)]
    local procedure LwInsert(RecRef: RecordRef)
    begin
        Write('I', RecRef.Number);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwModify', '', false, false)]
    local procedure LwModify(RecRef: RecordRef)
    begin
        Write('M', RecRef.Number);
    end;

    local procedure Write(Kind: Text; TableId: Integer)
    begin
        if not Loaded then begin
            Loaded := true;
            LoadTable := TableId;
            LoadMon();
        end;
        if TempMon.Get(TableId) then
            Written += Kind + Format(TableId) + ';';
    end;

    local procedure LoadMon()
    var
        Setup: Record "LT LW XA Empty Setup";
    begin
        Clear(TempSub);
        TempSub.SetFilter("Company Name", '=%1', '');
        TempMon.DeleteAll();
        if Setup.FindSet() then
            repeat
                TempMon := Setup;
                TempMon.Insert();
            until Setup.Next() = 0;
        MonLoaded := true;
    end;

    procedure RawFlags(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5', Checked, Activated, Loaded, MonLoaded, Disabled));
    end;

    procedure RawLoadTable(): Integer
    begin
        exit(LoadTable);
    end;

    procedure RawWritten(): Text
    begin
        exit(Written);
    end;

    procedure RawMon(): Text
    var
        Copy: Record "LT LW XA Empty Setup" temporary;
    begin
        Copy.Copy(TempMon, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4', Copy.Count(), TempMon.Count(), TempMon.GetFilters(), TempMon."Table Id"));
    end;

    procedure RawSub(): Text
    var
        Copy: Record "LT LW XA Sub" temporary;
    begin
        Copy.Copy(TempSub, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4|%5', Copy.Count(), TempSub.Count(), TempSub.GetFilters(), TempSub.Code, TempSub."Company Name"));
    end;

    procedure RawUnused(): Text
    var
        Copy: Record "LT LW XA Empty Setup" temporary;
    begin
        Copy.Copy(TempUnused, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4', Copy.Count(), TempUnused.Count(), TempUnused.GetFilters(), TempUnused."Table Id"));
    end;
}

codeunit 98911 "LT LW XA Cache Seeded"
{
    SingleInstance = true;

    var
        TempMon: Record "LT LW XA Empty Setup" temporary;
        TempSub: Record "LT LW XA Sub" temporary;
        TempUnused: Record "LT LW XA Empty Setup" temporary;
        Checked: Boolean;
        Activated: Boolean;
        Loaded: Boolean;
        InsertSeen: Boolean;
        Disabled: Boolean;
        Written: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwSetup', '', false, false)]
    local procedure LwSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Loader: Codeunit "LT LW XA Loader";
    begin
        if not Checked then begin
            Checked := true;
            Activated := Loader.SetupPresent();
        end;
        if not Activated then
            exit;
        if not Loaded then begin
            Loaded := true;
            Loader.FillMon(TempMon);
            Clear(TempSub);
            TempSub.SetFilter("Company Name", '=%1', '');
            AddSub('S1', '');
            AddSub('S2', '');
            AddSub('S3', 'X');
        end;
        if TempMon.Get(TableId) then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwInsert', '', false, false)]
    local procedure LwInsert(RecRef: RecordRef)
    begin
        Write('I', RecRef.Number);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Wrapper", 'OnLwModify', '', false, false)]
    local procedure LwModify(RecRef: RecordRef)
    begin
        Write('M', RecRef.Number);
    end;

    local procedure Write(Kind: Text; TableId: Integer)
    begin
        if not TempMon.Get(TableId) then
            exit;
        if Kind = 'I' then
            InsertSeen := true;
        Written += Kind + Format(TableId) + ';';
    end;

    local procedure AddSub(SubCode: Code[20]; Company: Text[30])
    begin
        TempSub.Init();
        TempSub.Code := SubCode;
        TempSub."Company Name" := Company;
        TempSub.Insert();
    end;

    procedure RawFlags(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5', Checked, Activated, Loaded, InsertSeen, Disabled));
    end;

    procedure RawWritten(): Text
    begin
        exit(Written);
    end;

    procedure RawMon(): Text
    var
        Copy: Record "LT LW XA Empty Setup" temporary;
        Loader: Codeunit "LT LW XA Loader";
    begin
        Copy.Copy(TempMon, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4, ids %5', Copy.Count(), TempMon.Count(), TempMon.GetFilters(), TempMon."Table Id", Loader.Ids(Copy)));
    end;

    procedure RawSub(): Text
    var
        Copy: Record "LT LW XA Sub" temporary;
    begin
        Copy.Copy(TempSub, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4|%5', Copy.Count(), TempSub.Count(), TempSub.GetFilters(), TempSub.Code, TempSub."Company Name"));
    end;

    procedure RawUnused(): Text
    var
        Copy: Record "LT LW XA Empty Setup" temporary;
    begin
        Copy.Copy(TempUnused, true);
        Copy.Reset();
        exit(StrSubstNo('rows %1, in view %2, filters %3, key %4', Copy.Count(), TempUnused.Count(), TempUnused.GetFilters(), TempUnused."Table Id"));
    end;
}

// What the seeded and the manual caches share: the always-true activation read and the fixed watched list.
codeunit 98912 "LT LW XA Loader"
{
    // A database read that does not depend on the history of the database: the setup table of this app exists.
    procedure SetupPresent(): Boolean
    var
        AllObj: Record AllObj;
    begin
        AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
        AllObj.SetRange("Object ID", Database::"LT LW XA Empty Setup");
        exit(not AllObj.IsEmpty());
    end;

    procedure FillMon(var TempMon: Record "LT LW XA Empty Setup" temporary)
    begin
        TempMon.Reset();
        TempMon.DeleteAll();
        AddMon(TempMon, Database::"LT LW XA Write 1");
        AddMon(TempMon, 70890); // "LT LW Watched" of the corpus app (this app does not depend on it), written by a test only
    end;

    local procedure AddMon(var TempMon: Record "LT LW XA Empty Setup" temporary; TableId: Integer)
    begin
        TempMon.Init();
        TempMon."Table Id" := TableId;
        TempMon.Insert();
    end;

    procedure Ids(var TempMon: Record "LT LW XA Empty Setup" temporary): Text
    var
        Result: Text;
    begin
        if TempMon.FindSet() then
            repeat
                Result += Format(TempMon."Table Id") + ';';
            until TempMon.Next() = 0;
        exit(Result);
    end;
}

codeunit 98913 "LT LW XA Cache Manual"
{
    SingleInstance = true;

    var
        TempNever: Record "LT LW XA Empty Setup" temporary;
        TempLocal: Record "LT LW XA Empty Setup" temporary;
        TempKept: Record "LT LW XA Empty Setup" temporary;
        NeverLoaded: Boolean;
        LocalLoaded: Boolean;
        KeptLoaded: Boolean;
        NeverAsks: Integer;
        LocalAsks: Integer;
        KeptAsks: Integer;
        NeverWritten: Text;
        LocalWritten: Text;
        KeptWritten: Text;
        LocalAsked: Text;
        KeptAsked: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Never Wrapper", 'OnNeverSetup', '', false, false)]
    local procedure NeverSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
        NeverAsks += 1;
        Ask(TempNever, NeverLoaded, TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Never Wrapper", 'OnNeverWrite', '', false, false)]
    local procedure NeverWrite(Kind: Text; RecRef: RecordRef)
    begin
        if TempNever.Get(RecRef.Number) then
            NeverWritten += Kind + Format(RecRef.Number) + ';';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Local Wrapper", 'OnLocalSetup', '', false, false)]
    local procedure LocalSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
        LocalAsks += 1;
        if TableId in [98902, 98903, 70890, 70891] then
            LocalAsked += Format(TableId) + ';';
        Ask(TempLocal, LocalLoaded, TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Local Wrapper", 'OnLocalWrite', '', false, false)]
    local procedure LocalWrite(Kind: Text; RecRef: RecordRef)
    begin
        if TempLocal.Get(RecRef.Number) then
            LocalWritten += Kind + Format(RecRef.Number) + ';';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Kept Wrapper", 'OnKeptSetup', '', false, false)]
    local procedure KeptSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    begin
        KeptAsks += 1;
        if TableId in [98902, 98903, 70890, 70891] then
            KeptAsked += Format(TableId) + ';';
        Ask(TempKept, KeptLoaded, TableId, OnDatabaseInsert, OnDatabaseModify);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT LW XA Kept Wrapper", 'OnKeptWrite', '', false, false)]
    local procedure KeptWrite(Kind: Text; RecRef: RecordRef)
    begin
        if TempKept.Get(RecRef.Number) then
            KeptWritten += Kind + Format(RecRef.Number) + ';';
    end;

    local procedure Ask(var TempMon: Record "LT LW XA Empty Setup" temporary; var Loaded: Boolean; TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean)
    var
        Loader: Codeunit "LT LW XA Loader";
    begin
        if not Loaded then begin
            Loaded := true;
            if Loader.SetupPresent() then
                Loader.FillMon(TempMon);
        end;
        if TempMon.Get(TableId) then begin
            OnDatabaseInsert := true;
            OnDatabaseModify := true;
        end;
    end;

    procedure RawNever(): Text
    begin
        exit(StrSubstNo('loaded %1, asked %2, rows %3, written %4', NeverLoaded, NeverAsks > 0, TempNever.Count(), NeverWritten));
    end;

    procedure RawLocal(): Text
    begin
        exit(StrSubstNo('loaded %1, asked %2, rows %3, written %4', LocalLoaded, LocalAsked, TempLocal.Count(), LocalWritten));
    end;

    procedure RawKept(): Text
    begin
        exit(StrSubstNo('loaded %1, asked %2, rows %3, written %4', KeptLoaded, KeptAsked, TempKept.Count(), KeptWritten));
    end;

    procedure LocalAskCount(): Integer
    begin
        exit(LocalAsks);
    end;

    procedure KeptAskCount(): Integer
    begin
        exit(KeptAsks);
    end;
}

// First of the two login subscribers of this probe: binds the kept wrapper (global of a SingleInstance codeunit) and the local wrapper
// (local variable), then writes one row of 98902.
codeunit 98915 "LT LW XA Login One"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        Holder: Codeunit "LT LW XA Kept Holder";
        LocalWrapper: Codeunit "LT LW XA Local Wrapper";
        Row: Record "LT LW XA Write 1";
    begin
        AskLog.Mark('L1');
        if not GuiAllowed() then
            exit;
        Holder.BindOnce();
        BindSubscription(LocalWrapper);
        Row.Init();
        Row.Tag := 'L1';
        Row.Insert(true);
    end;
}

// Second login subscriber: a second row of 98902, a row of 98903 (watched by no cache), then a modify of the row it wrote to 98902.
codeunit 98916 "LT LW XA Login Two"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        AskLog: Codeunit "LT LW XA Ask Log";
        Row: Record "LT LW XA Write 1";
        Other: Record "LT LW XA Write 2";
    begin
        AskLog.Mark('L2');
        if GuiAllowed() then begin
            Row.Init();
            Row.Tag := 'L2';
            Row.Insert(true);
            Other.Init();
            Other.Tag := 'L2';
            Other.Insert(true);
            Row.Tag := 'L2m';
            Row.Modify(true);
        end;
        AskLog.Mark('E');
    end;
}
