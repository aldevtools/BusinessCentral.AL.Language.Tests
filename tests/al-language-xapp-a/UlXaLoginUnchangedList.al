// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Probe (al-runner issue 9699; tests: tests/al-language/events/platform-triggers/UlLoginUnchangedListTests.al): a SingleInstance codeunit of a
//   dependency app (XApp A, not the app under test, not Microsoft) with Boolean globals and a global of type List of [Enum], changed by the
//   app's own "System Initialization".OnAfterLogin subscriber, called directly (no "Global Triggers" raise).
//   - "LT UL XA Filter": the subscriber assigns false to one Boolean (its default) and true to another; the two List of [Enum] (one of a
//     non-extensible enum, one of an extensible enum, both of XApp A), the other two Booleans and a Label are not touched. Does the test session see the true, and does the untouched List of [Enum] hold what a fresh
//     instance holds (no elements)?
//   - "LT UL XA Filled": the same globals; the subscriber adds two values to one List of [Enum], one to the other, and sets two Booleans.
//   The subscriber never fails. The Raw procedures read a global without filling it.
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29

enum 98920 "LT UL XA Module"
{
    Access = Internal;
    Extensible = false;

    value(0; None) { }
    value(1; Retail) { }
    value(2; Restaurant) { }
    value(3; Membership) { }
}

enum 98924 "LT UL XA Open Module"
{
    value(0; None) { }
    value(1; Ticketing) { }
    value(2; Loyalty) { }
}

// singleinstance-shared-on-purpose: the probe is what a SingleInstance codeunit of a dependency app carries from the login session into
// the test session and from one test codeunit to the next (two test codeunits read the same instance).
codeunit 98921 "LT UL XA Filter"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LT UL XA Module"];
        OpenModules: List of [Enum "LT UL XA Open Module"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'LT.UL.Key', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure TakeModules()
    begin
        if not Taken then begin
            Modules.Add(Enum::"LT UL XA Module"::Membership);
            Known := true;
            Taken := true;
        end;
    end;

    procedure RawResolving(): Boolean
    begin
        exit(Resolving);
    end;

    procedure RawFiltered(): Boolean
    begin
        exit(Filtered);
    end;

    procedure RawDecided(): Boolean
    begin
        exit(Decided);
    end;

    procedure RawModules(): Text
    var
        Module: Enum "LT UL XA Module";
        Result: Text;
    begin
        foreach Module in Modules do
            Result += Format(Module.AsInteger()) + ';';
        exit(Format(Modules.Count()) + ':' + Result);
    end;

    procedure RawOpenModules(): Text
    var
        Module: Enum "LT UL XA Open Module";
        Result: Text;
    begin
        foreach Module in OpenModules do
            Result += Format(Module.AsInteger()) + ';';
        exit(Format(OpenModules.Count()) + ':' + Result);
    end;

    procedure RawKnown(): Boolean
    begin
        exit(Known);
    end;

    procedure RawTaken(): Boolean
    begin
        exit(Taken);
    end;

    procedure KeyText(): Text
    begin
        exit(KeyLbl);
    end;
}

// singleinstance-shared-on-purpose: see "LT UL XA Filter".
codeunit 98922 "LT UL XA Filled"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LT UL XA Module"];
        OpenModules: List of [Enum "LT UL XA Open Module"];
        Known: Boolean;
        Taken: Boolean;

    procedure Fill()
    begin
        if not Taken then begin
            Modules.Add(Enum::"LT UL XA Module"::Retail);
            Modules.Add(Enum::"LT UL XA Module"::Restaurant);
            OpenModules.Add(Enum::"LT UL XA Open Module"::Loyalty);
            Known := true;
            Taken := true;
        end;
    end;

    procedure AddMembership()
    begin
        Modules.Add(Enum::"LT UL XA Module"::Membership);
    end;

    procedure RawResolving(): Boolean
    begin
        exit(Resolving);
    end;

    procedure RawFiltered(): Boolean
    begin
        exit(Filtered);
    end;

    procedure RawDecided(): Boolean
    begin
        exit(Decided);
    end;

    procedure RawModules(): Text
    var
        Module: Enum "LT UL XA Module";
        Result: Text;
    begin
        foreach Module in Modules do
            Result += Format(Module.AsInteger()) + ';';
        exit(Format(Modules.Count()) + ':' + Result);
    end;

    procedure RawOpenModules(): Text
    var
        Module: Enum "LT UL XA Open Module";
        Result: Text;
    begin
        foreach Module in OpenModules do
            Result += Format(Module.AsInteger()) + ';';
        exit(Format(OpenModules.Count()) + ':' + Result);
    end;

    procedure RawKnown(): Boolean
    begin
        exit(Known);
    end;

    procedure RawTaken(): Boolean
    begin
        exit(Taken);
    end;
}

codeunit 98923 "LT UL XA Login Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Filter: Codeunit "LT UL XA Filter";
        Filled: Codeunit "LT UL XA Filled";
    begin
        Filter.Decide();
        Filled.Fill();
    end;
}

// Part 2 (al-runner issue 9699, review of the runner's login enum-list gate): three more global sets, each read by test code, by the main
// app's "Company Triggers".OnCompanyOpenCompleted subscriber and by the OnInsert trigger of an Insert(true).
//   - "LT UL XA One": exactly five Booleans, one List of [Enum] of the non-extensible enum, one locked Label. The login subscriber 98928
//     sets Decided and leaves the list empty.
//   - "LT UL XA Three": five Booleans and three List of [Enum] (two of the non-extensible enum, one of the extensible enum), no Label. The
//     login subscriber 98928 adds one value to the third list and sets Known; the first two lists stay empty.
//   - "LT UL XA Ask One": the same global set as "LT UL XA One". The login subscriber 98928 inserts a row of "LT UL XA Ask Row" (only
//     when GuiAllowed() is true); the setup ask of that table (GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup, subscriber in
//     98928) adds Retail to the list. Then the second login subscriber 98929 (higher id) adds Restaurant and sets Decided, outside any raise.
//   The State procedures read every global without filling any.

// singleinstance-shared-on-purpose: see "LT UL XA Filter".
codeunit 98925 "LT UL XA One"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LT UL XA Module"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'LT.UL.One', Locked = true;

    procedure Decide()
    begin
        if not Decided then begin
            Filtered := false;
            Decided := true;
        end;
    end;

    procedure TakeModules()
    begin
        if not Taken then begin
            Modules.Add(Enum::"LT UL XA Module"::Membership);
            Known := true;
            Taken := true;
        end;
    end;

    procedure State(): Text
    var
        Module: Enum "LT UL XA Module";
        Result: Text;
    begin
        foreach Module in Modules do
            Result += Format(Module.AsInteger()) + ';';
        exit(StrSubstNo('r=%1 f=%2 d=%3 m=%4:%5 k=%6 t=%7 l=%8', Resolving, Filtered, Decided, Modules.Count(), Result, Known, Taken, KeyLbl));
    end;
}

// singleinstance-shared-on-purpose: see "LT UL XA Filter".
codeunit 98926 "LT UL XA Three"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LT UL XA Module"];
        OpenModules: List of [Enum "LT UL XA Open Module"];
        MoreModules: List of [Enum "LT UL XA Module"];
        Known: Boolean;
        Taken: Boolean;

    procedure Fill()
    begin
        if not Known then begin
            MoreModules.Add(Enum::"LT UL XA Module"::Restaurant);
            Known := true;
        end;
    end;

    procedure TakeModules()
    begin
        if not Taken then begin
            Modules.Add(Enum::"LT UL XA Module"::Retail);
            OpenModules.Add(Enum::"LT UL XA Open Module"::Ticketing);
            Taken := true;
        end;
    end;

    procedure State(): Text
    var
        Module: Enum "LT UL XA Module";
        OpenModule: Enum "LT UL XA Open Module";
        First: Text;
        Second: Text;
        Third: Text;
    begin
        foreach Module in Modules do
            First += Format(Module.AsInteger()) + ';';
        foreach OpenModule in OpenModules do
            Second += Format(OpenModule.AsInteger()) + ';';
        foreach Module in MoreModules do
            Third += Format(Module.AsInteger()) + ';';
        exit(StrSubstNo('r=%1 f=%2 d=%3 m=%4:%5 o=%6:%7 x=%8:%9', Resolving, Filtered, Decided, Modules.Count(), First, OpenModules.Count(), Second, MoreModules.Count(), Third)
            + StrSubstNo(' k=%1 t=%2', Known, Taken));
    end;
}

// singleinstance-shared-on-purpose: see "LT UL XA Filter".
codeunit 98927 "LT UL XA Ask One"
{
    SingleInstance = true;

    var
        Resolving: Boolean;
        Filtered: Boolean;
        Decided: Boolean;
        Modules: List of [Enum "LT UL XA Module"];
        Known: Boolean;
        Taken: Boolean;
        KeyLbl: Label 'LT.UL.Ask', Locked = true;

    procedure FillInAsk()
    begin
        if not Known then begin
            Modules.Add(Enum::"LT UL XA Module"::Retail);
            Known := true;
        end;
    end;

    procedure Decide()
    begin
        if not Decided then begin
            Modules.Add(Enum::"LT UL XA Module"::Restaurant);
            Decided := true;
        end;
    end;

    procedure TakeModules()
    begin
        if not Taken then begin
            Modules.Add(Enum::"LT UL XA Module"::Membership);
            Taken := true;
        end;
    end;

    procedure State(): Text
    var
        Module: Enum "LT UL XA Module";
        Result: Text;
    begin
        foreach Module in Modules do
            Result += Format(Module.AsInteger()) + ';';
        exit(StrSubstNo('r=%1 f=%2 d=%3 m=%4:%5 k=%6 t=%7 l=%8', Resolving, Filtered, Decided, Modules.Count(), Result, Known, Taken, KeyLbl));
    end;
}

table 98925 "LT UL XA Ask Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 98928 "LT UL XA Login Subs 2"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        One: Codeunit "LT UL XA One";
        Three: Codeunit "LT UL XA Three";
        Row: Record "LT UL XA Ask Row";
    begin
        One.Decide();
        Three.Fill();
        if GuiAllowed() then begin
            Row.Init();
            Row.Note := 'login';
            Row.Insert();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure AfterSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        AskOne: Codeunit "LT UL XA Ask One";
    begin
        if TableId = Database::"LT UL XA Ask Row" then
            AskOne.FillInAsk();
    end;
}

codeunit 98929 "LT UL XA Login Subs 3"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        AskOne: Codeunit "LT UL XA Ask One";
    begin
        AskOne.Decide();
    end;
}
