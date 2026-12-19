// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "CSL Row" of ClearAllSharedRow.al (84476); self-contained objects 84504 to 84511
//   (formatter, SingleInstance codeunit, nested codeunit, store, two owners, holder and tests of this file)
// Probe: al-runner issue 10622 (runner PR 10983, review round 1, HIGH 1); measured on BC 27.5, 28.5 and 29.0 by a local observation of a
//   standalone app, then asserted. Corpus CI has not run these cases yet.
// Shape: one Dictionary of [Text, Text] that a SingleInstance codeunit ("CSL DT Sess") keeps for the session, and a second variable that holds the same
//   dict object. The store ("CSL DT Store") is a codeunit with a TableNo, a temporary record (two rows), the SingleInstance codeunit, a
//   nested plain codeunit ("CSL DT Nest", global NL) and a global L. Owners hold the store and an Integer: "CSL DT TN Owner" (a TableNo)
//   and "CSL DT Plain Owner". Modes of Prepare: own (L := Sess.GetList()), ownvar (Sess.Fetch(L) with a var parameter, Target := C),
//   nest (the nested codeunit takes the SingleInstance list through a var parameter), both (L and NL both share it), none (L and NL
//   hold lists of their own: the control). The test codeunit holds TL; TestGlobal tests set TL := Sess.GetList().
//   State text: sess, L, nest (or TL, own) as count/first value (count and the value of key k; "-" when empty), tmp (rows of the temporary record), cnt (owner Integer).
//   Each test reads before and after ClearAll, then adds to the reset side ("holder added") and reads, then adds through the
//   SingleInstance codeunit ("sess added") and reads. Share_*_NoClear tests do the two adds without a ClearAll.
// Facts (the same on 27.5, 28.5 and 29.0):
//   - Without ClearAll the holder and the SingleInstance codeunit share the one dict: an add through either is read through the
//     other (count 3 to 4 to 5 for a list of three; 2 to 3 to 4 for a dictionary of two). This holds for L := Sess.GetList(), for
//     Sess.Fetch(L), for the nested codeunit's NL, for L and NL together, and for the test codeunit's TL.
//   - ClearAll in the owner (with or without a TableNo) or in the store itself resets L and NL to an empty dict (count 0).
//     The SingleInstance codeunit keeps every entry (same count, same first value). The reset variable and the kept dict are then
//     two objects: an add through L is not seen by the SingleInstance codeunit and an add through the SingleInstance codeunit is not
//     seen by L. The temporary record keeps its rows (tmp=2); the owner's Integer goes back to 0.
//   - L and NL that both shared the SingleInstance dict are reset to two empty objects: an add through L is not seen by NL.
//   - Control without sharing: the store's own L and NL are reset to empty; the SingleInstance codeunit keeps its entries.
//     A plain holder that holds the SingleInstance codeunit and an own dict: ClearAll empties the own one, the SingleInstance one
//     keeps its entries (Direct_Holder).
//   - A global of the test codeunit that shares the SingleInstance dict (TL) is not reset by ClearAll in an owner or in the store:
//     it stays shared. ClearAll in the test codeunit itself resets TL to an empty dict and detaches it from the SingleInstance one.
//   - Clear(L) in the store on the shared L: L is empty, the SingleInstance codeunit keeps its entries, the two are detached
//     (Own_ClearL). Clear(L) on a store whose L is empty and whose NL shares: no effect on NL (Nest_ClearL_NoEffect).
// Not measured: ClearAll or Clear on the SingleInstance codeunit itself or on its variable in the holder, a dict whose elements are
//   records or codeunits, other element types, a dict shared through an interface or a Variant, a SingleInstance owner or store, a page
//   or report owner, ClearAll in a subscriber.
// BC versions: 27, 28, 29

// local object: fills, extends and reads one Dictionary of [Text, Text] variable, so every holder reports it the same way
codeunit 84504 "CSL DT Fmt"
{
    procedure Fill(var X: Dictionary of [Text, Text])
    begin
        X.Add('k', 'v');
        X.Add('k2', 'v2');
    end;

    procedure AddOne(var X: Dictionary of [Text, Text]; Which: Integer)
    begin
        X.Add('k' + Format(2 + Which), 'v' + Format(2 + Which));
    end;

    procedure Info(var X: Dictionary of [Text, Text]): Text
    var
        V: Text;
    begin
        if not X.Get('k', V) then
            exit(Format(X.Count()) + '/-');
        exit(Format(X.Count()) + '/' + Format(V));
    end;
}

// local object: the SingleInstance codeunit that keeps one Dictionary of [Text, Text] for the whole session
codeunit 84505 "CSL DT Sess"
{
    SingleInstance = true;

    var
        C: Dictionary of [Text, Text];

    procedure Init()
    var
        F: Codeunit "CSL DT Fmt";
    begin
        Clear(C);
        F.Fill(C);
    end;

    procedure GetList(): Dictionary of [Text, Text]
    begin
        exit(C);
    end;

    procedure Fetch(var Target: Dictionary of [Text, Text])
    begin
        Target := C;
    end;

    procedure Info(): Text
    var
        F: Codeunit "CSL DT Fmt";
    begin
        exit(F.Info(C));
    end;

    procedure AddOne()
    var
        F: Codeunit "CSL DT Fmt";
    begin
        F.AddOne(C, 2);
    end;
}

// local object: a plain codeunit nested in the store; its global NL is what the nested cells share with the SingleInstance codeunit
codeunit 84506 "CSL DT Nest"
{
    var
        NL: Dictionary of [Text, Text];

    procedure Take(var Source: Dictionary of [Text, Text])
    begin
        NL := Source;
    end;

    procedure Own()
    var
        F: Codeunit "CSL DT Fmt";
    begin
        F.Fill(NL);
    end;

    procedure Info(): Text
    var
        F: Codeunit "CSL DT Fmt";
    begin
        exit(F.Info(NL));
    end;

    procedure AddOne()
    var
        F: Codeunit "CSL DT Fmt";
    begin
        F.AddOne(NL, 1);
    end;
}

// local object: the store, a codeunit with a TableNo and a temporary record; its global L is what the own cells share with the SingleInstance codeunit
codeunit 84507 "CSL DT Store"
{
    TableNo = "CSL Row";

    var
        Tmp: Record "CSL Row" temporary;
        Sess: Codeunit "CSL DT Sess";
        Nest: Codeunit "CSL DT Nest";
        L: Dictionary of [Text, Text];

    procedure Prepare(Mode: Text)
    var
        Loc: Dictionary of [Text, Text];
        F: Codeunit "CSL DT Fmt";
    begin
        Tmp.DeleteAll();
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Tmp.Insert();
        case Mode of
            'own':
                L := Sess.GetList();
            'ownvar':
                Sess.Fetch(L);
            'nest':
                begin
                    Loc := Sess.GetList();
                    Nest.Take(Loc);
                end;
            'both':
                begin
                    L := Sess.GetList();
                    Nest.Take(L);
                end;
            'none':
                begin
                    F.Fill(L);
                    Nest.Own();
                end;
        end;
    end;

    procedure State(): Text
    var
        F: Codeunit "CSL DT Fmt";
    begin
        exit('sess=' + Sess.Info() + ' L=' + F.Info(L) + ' nest=' + Nest.Info() + ' tmp=' + Format(Tmp.Count()));
    end;

    procedure AddViaHolder(Mode: Text)
    var
        F: Codeunit "CSL DT Fmt";
    begin
        if Mode = 'nest' then
            Nest.AddOne()
        else
            F.AddOne(L, 1);
    end;

    procedure ResetSelf()
    begin
        ClearAll();
    end;

    procedure ClearL()
    begin
        Clear(L);
    end;
}

// local object: owner of the store (with a TableNo)
codeunit 84508 "CSL DT TN Owner"
{
    TableNo = "CSL Row";

    var
        Store: Codeunit "CSL DT Store";
        Cnt: Integer;

    procedure Prepare(Mode: Text)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure AddViaHolder(Mode: Text)
    begin
        Store.AddViaHolder(Mode);
    end;

    procedure ResetOwner()
    begin
        ClearAll();
    end;
}

// local object: owner of the store (without a TableNo)
codeunit 84509 "CSL DT Plain Owner"
{
    var
        Store: Codeunit "CSL DT Store";
        Cnt: Integer;

    procedure Prepare(Mode: Text)
    begin
        Store.Prepare(Mode);
        Cnt := 7;
    end;

    procedure State(): Text
    begin
        exit(Store.State() + ' cnt=' + Format(Cnt));
    end;

    procedure AddViaHolder(Mode: Text)
    begin
        Store.AddViaHolder(Mode);
    end;

    procedure ResetOwner()
    begin
        ClearAll();
    end;
}

// local object: a plain codeunit that holds the SingleInstance codeunit, an own Dictionary of [Text, Text] and an Integer, and nothing else
codeunit 84510 "CSL DT Holder"
{
    var
        Sess: Codeunit "CSL DT Sess";
        Own: Dictionary of [Text, Text];
        Cnt: Integer;

    procedure Prepare()
    var
        F: Codeunit "CSL DT Fmt";
    begin
        F.Fill(Own);
        Cnt := 7;
    end;

    procedure State(): Text
    var
        F: Codeunit "CSL DT Fmt";
    begin
        exit('sess=' + Sess.Info() + ' own=' + F.Info(Own) + ' cnt=' + Format(Cnt));
    end;

    procedure ResetHolder()
    begin
        ClearAll();
    end;
}

codeunit 84511 "CSL DT Tests"
{
    Subtype = Test;

    var
        TL: Dictionary of [Text, Text];
        F: Codeunit "CSL DT Fmt";

    [Test]
    procedure Share_Own_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('own');
        Observer.Observe('before', Owner.State());
        Owner.AddViaHolder('own');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('holder added', 'sess=3/v L=3/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('sess added', 'sess=4/v L=4/v nest=0/- tmp=2 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Own_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('own');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('own');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        Owner.Prepare('own');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('own');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('own');
        Observer.Observe('before', Store.State());
        Store.ResetSelf();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('own');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure Share_OwnVar_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('ownvar');
        Observer.Observe('before', Owner.State());
        Owner.AddViaHolder('ownvar');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('holder added', 'sess=3/v L=3/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('sess added', 'sess=4/v L=4/v nest=0/- tmp=2 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure OwnVar_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('ownvar');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('ownvar');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure OwnVar_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        Owner.Prepare('ownvar');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('ownvar');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure OwnVar_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('ownvar');
        Observer.Observe('before', Store.State());
        Store.ResetSelf();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('ownvar');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure Share_Nest_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('nest');
        Observer.Observe('before', Owner.State());
        Owner.AddViaHolder('nest');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=0/- nest=2/v tmp=2 cnt=7');
        Observer.Expect('holder added', 'sess=3/v L=0/- nest=3/v tmp=2 cnt=7');
        Observer.Expect('sess added', 'sess=4/v L=0/- nest=4/v tmp=2 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('nest');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('nest');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=0/- nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=0/- nest=1/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=0/- nest=1/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        Owner.Prepare('nest');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('nest');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=0/- nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=0/- nest=1/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=0/- nest=1/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('nest');
        Observer.Observe('before', Store.State());
        Store.ResetSelf();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('nest');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=0/- nest=2/v tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=0/- nest=1/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=0/- nest=1/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure Share_Both_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('both');
        Observer.Observe('before', Owner.State());
        Owner.AddViaHolder('both');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2 cnt=7');
        Observer.Expect('holder added', 'sess=3/v L=3/v nest=3/v tmp=2 cnt=7');
        Observer.Expect('sess added', 'sess=4/v L=4/v nest=4/v tmp=2 cnt=7');
        Observer.Verify();
    end;

    [Test]
    procedure Both_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('both');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('both');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Both_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        Owner.Prepare('both');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('both');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('both');
        Observer.Observe('before', Store.State());
        Store.ResetSelf();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('both');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure None_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        Owner.Prepare('none');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('none');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure None_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        Owner.Prepare('none');
        Observer.Observe('before', Owner.State());
        Owner.ResetOwner();
        Observer.Observe('after', Owner.State());
        Owner.AddViaHolder('none');
        Observer.Observe('holder added', Owner.State());
        Sess.AddOne();
        Observer.Observe('sess added', Owner.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2 cnt=7');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2 cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure None_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('none');
        Observer.Observe('before', Store.State());
        Store.ResetSelf();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('none');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=2/v tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure TestGlobal_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        TL := Sess.GetList();
        Owner.Prepare('none');
        Observer.Observe('before', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        F.AddOne(TL, 1);
        Observer.Observe('holder added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Sess.AddOne();
        Observer.Observe('sess added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Observer.Expect('before', 'sess=2/v TL=2/v');
        Observer.Expect('holder added', 'sess=3/v TL=3/v');
        Observer.Expect('sess added', 'sess=4/v TL=4/v');
        Observer.Verify();
    end;

    [Test]
    procedure TestGlobal_OwnerTableNo()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT TN Owner";
    begin
        Sess.Init();
        TL := Sess.GetList();
        Owner.Prepare('none');
        Observer.Observe('before', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Owner.ResetOwner();
        Observer.Observe('after', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        F.AddOne(TL, 1);
        Observer.Observe('holder added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Sess.AddOne();
        Observer.Observe('sess added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Observer.Expect('before', 'sess=2/v TL=2/v');
        Observer.Expect('after', 'sess=2/v TL=2/v');
        Observer.Expect('holder added', 'sess=3/v TL=3/v');
        Observer.Expect('sess added', 'sess=4/v TL=4/v');
        Observer.Verify();
    end;

    [Test]
    procedure TestGlobal_OwnerPlain()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Owner: Codeunit "CSL DT Plain Owner";
    begin
        Sess.Init();
        TL := Sess.GetList();
        Owner.Prepare('none');
        Observer.Observe('before', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Owner.ResetOwner();
        Observer.Observe('after', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        F.AddOne(TL, 1);
        Observer.Observe('holder added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Sess.AddOne();
        Observer.Observe('sess added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Observer.Expect('before', 'sess=2/v TL=2/v');
        Observer.Expect('after', 'sess=2/v TL=2/v');
        Observer.Expect('holder added', 'sess=3/v TL=3/v');
        Observer.Expect('sess added', 'sess=4/v TL=4/v');
        Observer.Verify();
    end;

    [Test]
    procedure TestGlobal_Store()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        TL := Sess.GetList();
        Store.Prepare('none');
        Observer.Observe('before', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Store.ResetSelf();
        Observer.Observe('after', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        F.AddOne(TL, 1);
        Observer.Observe('holder added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Sess.AddOne();
        Observer.Observe('sess added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Observer.Expect('before', 'sess=2/v TL=2/v');
        Observer.Expect('after', 'sess=2/v TL=2/v');
        Observer.Expect('holder added', 'sess=3/v TL=3/v');
        Observer.Expect('sess added', 'sess=4/v TL=4/v');
        Observer.Verify();
    end;

    [Test]
    procedure TestGlobal_TestCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
    begin
        Sess.Init();
        TL := Sess.GetList();
        Observer.Observe('before', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        ClearAll();
        Observer.Observe('after', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        F.AddOne(TL, 1);
        Observer.Observe('holder added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Sess.AddOne();
        Observer.Observe('sess added', 'sess=' + Sess.Info() + ' TL=' + F.Info(TL));
        Observer.Expect('before', 'sess=2/v TL=2/v');
        Observer.Expect('after', 'sess=2/v TL=0/-');
        Observer.Expect('holder added', 'sess=2/v TL=1/-');
        Observer.Expect('sess added', 'sess=3/v TL=1/-');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Holder()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        H: Codeunit "CSL DT Holder";
    begin
        Sess.Init();
        H.Prepare();
        Observer.Observe('before', H.State());
        H.ResetHolder();
        Observer.Observe('after', H.State());
        Sess.AddOne();
        Observer.Observe('sess added', H.State());
        Observer.Expect('before', 'sess=2/v own=2/v cnt=7');
        Observer.Expect('after', 'sess=2/v own=0/- cnt=0');
        Observer.Expect('sess added', 'sess=3/v own=0/- cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_ClearL()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('own');
        Observer.Observe('before', Store.State());
        Store.ClearL();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('own');
        Observer.Observe('holder added', Store.State());
        Sess.AddOne();
        Observer.Observe('sess added', Store.State());
        Observer.Expect('before', 'sess=2/v L=2/v nest=0/- tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=0/- tmp=2');
        Observer.Expect('holder added', 'sess=2/v L=1/- nest=0/- tmp=2');
        Observer.Expect('sess added', 'sess=3/v L=1/- nest=0/- tmp=2');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_ClearL_NoEffect()
    var
        Observer: Codeunit "Probe Observer";
        Sess: Codeunit "CSL DT Sess";
        Store: Codeunit "CSL DT Store";
    begin
        Sess.Init();
        Store.Prepare('nest');
        Observer.Observe('before', Store.State());
        Store.ClearL();
        Observer.Observe('after', Store.State());
        Store.AddViaHolder('nest');
        Observer.Observe('holder added', Store.State());
        Observer.Expect('before', 'sess=2/v L=0/- nest=2/v tmp=2');
        Observer.Expect('after', 'sess=2/v L=0/- nest=2/v tmp=2');
        Observer.Expect('holder added', 'sess=3/v L=0/- nest=3/v tmp=2');
        Observer.Verify();
    end;

}
