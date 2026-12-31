// SingleInstance holders whose only change is the login subscriber's Decide() (no setup ask changes them), one per shape of
//   globals, and two caches behind a wrapper of the global triggers (al-runner issue 10624).
// BC versions: 27 - 29

enum 98270 "LFC Module"
{
    Extensible = false;
    value(0; None) { }
    value(1; Retail) { }
}

enum 98271 "LFC Open"
{
    value(0; None) { }
    value(1; Ticketing) { }
}

enum 98272 "LFC Ext Alone"
{
    Extensible = true;
    value(0; None) { }
    value(1; Retail) { }
}

// The test app tests/al-language-login-holders extends this one.
enum 98273 "LFC Ext Extended"
{
    Extensible = true;
    value(0; None) { }
    value(1; Retail) { }
}

table 98275 "LFC Wrapper Setup"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Table Id"; Integer) { } }
    keys { key(PK; "Table Id") { Clustered = true; } }
}

table 98276 "LFC Wrapper Sub"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Company Name"; Text[30]) { }
    }
    keys { key(PK; "Code", "Company Name") { Clustered = true; } }
}

table 98277 "LFC Wrapper Log"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Code"; Code[20]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

// Another app's enum in the list.
// singleinstance-shared-on-purpose: the login changes it; one test codeunit reads it.
codeunit 98277 "LFC Globals Other Enum"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "Sales Document Type"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure Fill()
    begin
        Modules.Add(Enum::"Sales Document Type".FromInteger(1));
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// An Integer next to the list.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98278 "LFC Globals Integer"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Module"];
        Known: Boolean;
        Taken: Boolean;
        Total: Integer;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// An extensible enum that the test app extends.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98279 "LFC Globals Extended Enum"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Ext Extended"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// A sixth Boolean.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98280 "LFC Globals Sixth Boolean"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Module"];
        Known: Boolean;
        Taken: Boolean;
        Sixth: Boolean;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// A second list.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98281 "LFC Globals Two Lists"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Module"];
        Known: Boolean;
        Taken: Boolean;
        More: List of [Enum "LFC Module"];
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5', Resolving, Filtered, Decided, Modules.Count(), More.Count()));
    end;
}

// A second and a third list.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98282 "LFC Globals Three Lists"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Module"];
        Known: Boolean;
        Taken: Boolean;
        More: List of [Enum "LFC Module"];
        Most: List of [Enum "LFC Module"];
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6', Resolving, Filtered, Decided, Modules.Count(), More.Count(), Most.Count()));
    end;
}

// An extensible enum that no app extends.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98283 "LFC Globals Extensible Enum"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Ext Alone"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// An enum without an Extensible property.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98284 "LFC Globals Open Enum"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LFC Open"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'U.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4', Resolving, Filtered, Decided, Modules.Count()));
    end;
}

// A wrapper of the global triggers that does more than pass the call on.
codeunit 98285 "LFC Wrapper"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', true, true)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = 0 then
            exit;
        OnWrappedSetup(TableId, OnDatabaseInsert, OnDatabaseModify, OnDatabaseDelete, OnDatabaseRename);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterOnDatabaseInsert', '', true, true)]
    local procedure AfterInsert(RecRef: RecordRef)
    begin
        OnWrappedInsert(RecRef);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnWrappedSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnWrappedInsert(RecRef: RecordRef)
    begin
    end;
}

// A cache filled from the setup ask and from the insert that the login's write causes.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98286 "LFC Wrapper Cache"
{
    SingleInstance = true;

    var
        TempSetup: Record "LFC Wrapper Setup" temporary;
        TempSub: Record "LFC Wrapper Sub" temporary;
        Checked: Boolean;
        Activated: Boolean;
        Loaded: Boolean;
        Disabled: Boolean;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LFC Wrapper", 'OnWrappedSetup', '', true, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Setup: Record "LFC Wrapper Setup";
    begin
        if not Checked then begin
            Checked := true;
            Activated := not Setup.IsEmpty();
        end;
        if not Activated then
            exit;
        if not Loaded then begin
            Loaded := true;
            Load();
        end;
        if TempSetup.Get(TableId) then
            OnDatabaseInsert := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LFC Wrapper", 'OnWrappedInsert', '', true, false)]
    local procedure OnInsert(RecRef: RecordRef)
    begin
        if Disabled then
            exit;
        if RecRef.IsTemporary() then
            exit;
        if not Loaded then begin
            Loaded := true;
            Load();
        end;
        if not TempSetup.Get(RecRef.Number()) then
            exit;
    end;

    local procedure Load()
    var
        Setup: Record "LFC Wrapper Setup";
        Sub: Record "LFC Wrapper Sub";
    begin
        if TempSetup.FindFirst() then;
        TempSetup.DeleteAll();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
        Clear(TempSub);
        TempSub.SetFilter("Company Name", '=%1', '');
        if Sub.FindSet() then
            repeat
                TempSub := Sub;
                TempSub.Insert();
            until Sub.Next() = 0;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4;%5;%6;%7', Checked, Activated, Loaded, Disabled, TempSetup.Count(), TempSub.Count(), TempSub.GetFilters()));
    end;
}

// The same cache, read by the login subscriber before the login's write.
// singleinstance-shared-on-purpose: as "LFC Globals Other Enum".
codeunit 98287 "LFC Wrapper Cache Peeked"
{
    SingleInstance = true;

    var
        TempSetup: Record "LFC Wrapper Setup" temporary;
        TempSub: Record "LFC Wrapper Sub" temporary;
        Checked: Boolean;
        Activated: Boolean;
        Loaded: Boolean;
        Disabled: Boolean;
        Peeked: Text;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LFC Wrapper", 'OnWrappedSetup', '', true, false)]
    local procedure OnSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Setup: Record "LFC Wrapper Setup";
    begin
        if not Checked then begin
            Checked := true;
            Activated := not Setup.IsEmpty();
        end;
        if not Activated then
            exit;
        if not Loaded then begin
            Loaded := true;
            Load();
        end;
        if TempSetup.Get(TableId) then
            OnDatabaseInsert := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LFC Wrapper", 'OnWrappedInsert', '', true, false)]
    local procedure OnInsert(RecRef: RecordRef)
    begin
        if Disabled then
            exit;
        if RecRef.IsTemporary() then
            exit;
        if not Loaded then begin
            Loaded := true;
            Load();
        end;
        if not TempSetup.Get(RecRef.Number()) then
            exit;
    end;

    local procedure Load()
    var
        Setup: Record "LFC Wrapper Setup";
        Sub: Record "LFC Wrapper Sub";
    begin
        if TempSetup.FindFirst() then;
        TempSetup.DeleteAll();
        if Setup.FindSet() then
            repeat
                TempSetup := Setup;
                TempSetup.Insert();
            until Setup.Next() = 0;
        Clear(TempSub);
        TempSub.SetFilter("Company Name", '=%1', '');
        if Sub.FindSet() then
            repeat
                TempSub := Sub;
                TempSub.Insert();
            until Sub.Next() = 0;
    end;

    procedure Peek()
    begin
        Peeked := State();
    end;

    procedure AtPeek(): Text
    begin
        exit(Peeked);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4;%5;%6;%7', Checked, Activated, Loaded, Disabled, TempSetup.Count(), TempSub.Count(), TempSub.GetFilters()));
    end;
}

// The login subscriber's work of these cells.
codeunit 98290 "LFC Login Globals"
{
    procedure Login()
    var
        LogRow: Record "LFC Wrapper Log";
        OtherEnum: Codeunit "LFC Globals Other Enum";
        WithInteger: Codeunit "LFC Globals Integer";
        ExtendedEnum: Codeunit "LFC Globals Extended Enum";
        SixthBoolean: Codeunit "LFC Globals Sixth Boolean";
        TwoLists: Codeunit "LFC Globals Two Lists";
        ThreeLists: Codeunit "LFC Globals Three Lists";
        ExtensibleEnum: Codeunit "LFC Globals Extensible Enum";
        OpenEnum: Codeunit "LFC Globals Open Enum";
        Peeked: Codeunit "LFC Wrapper Cache Peeked";
    begin
        OtherEnum.Decide();
        WithInteger.Decide();
        ExtendedEnum.Decide();
        SixthBoolean.Decide();
        TwoLists.Decide();
        ThreeLists.Decide();
        ExtensibleEnum.Decide();
        OpenEnum.Decide();
        Peeked.Peek();
        LogRow."Code" := Format(LogRow.Count() + 1);
        LogRow.Insert();
    end;
}
