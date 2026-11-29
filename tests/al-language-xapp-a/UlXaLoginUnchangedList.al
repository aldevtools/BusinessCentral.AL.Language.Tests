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
