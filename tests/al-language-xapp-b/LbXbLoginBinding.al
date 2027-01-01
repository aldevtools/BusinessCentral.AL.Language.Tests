// Holders of XApp B that keep objects of XApp A (al-runner issue 10624); see XApp A, LbXaLoginBinding.al. The login
// subscriber runs for every test codeunit: it only binds two subscribers of events that only the LB tests raise and fills
// one List, and writes nothing to the database.

codeunit 52400 "LT LB XB Hold Other"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub Other";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Bound := BindSubscription(Sub);
    end;
}

codeunit 52401 "LT LB XB Hold OtherG"
{
    SingleInstance = true;

    var
        Sub: Codeunit "LT LB XA Sub OtherG";
        Bound: Boolean;

    procedure BindAtLogin()
    begin
        Bound := BindSubscription(Sub);
    end;
}

// singleinstance-shared-on-purpose: what the second test codeunit sees of the first one's List.Add is the probe.
codeunit 52402 "LT LB XB Hold List"
{
    SingleInstance = true;

    var
        L: List of [Text];

    procedure FillAtLogin()
    var
        Keeper: Codeunit "LT LB XA Keeper";
    begin
        L.Add('login');
        Keeper.KeepOther(L);
    end;

    procedure Add(T: Text)
    begin
        L.Add(T);
    end;

    procedure Join(): Text
    var
        S: Text;
        R: Text;
    begin
        foreach S in L do
            R += S + ';';
        exit(R);
    end;
}

codeunit 52405 "LT LB XB Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Other: Codeunit "LT LB XB Hold Other";
        OtherG: Codeunit "LT LB XB Hold OtherG";
        HList: Codeunit "LT LB XB Hold List";
    begin
        Other.BindAtLogin();
        OtherG.BindAtLogin();
        HList.FillAtLogin();
    end;
}
