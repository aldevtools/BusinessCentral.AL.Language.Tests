// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 65010-65018, codeunits 65019-65020 and enum 65011 of cross-app fixture A and the table extensions of fixture B
//   (tests/al-language-xapp-a/TrsXaObjects.al, tests/al-language-xapp-b/TrsXbExtensions.al); Base Application's Customer and Contact (extended by fixture B)
// Probe: al-runner (TransferFields of a removed source field into a live field of another type in the OnInsert trigger of the source, after
//   TransferFieldsRemovedCrossApp.al). The source table and the target table are tables of fixture A; the removed Code[10] field (65030) and the
//   live Code[20] field of the same number are fields of table extensions of fixture B, as the removed customer field and the live contact field of a
//   base application are fields of extensions of one app on two tables of another app. Every cell records: whether the call raised (code), the
//   target's key, Name, Keep and live fields, and for the source whether the record was temporary and whether a row with its key is stored.
// Facts (BC 29.0 on the local container, CI measures 27.5, 28.5 and 29.0): TransferFields from a record whose field of number N is declared
//   ObsoleteState = Removed (Code[10], in a table extension of one app) into a record whose field of the same number is live (Code[20], in a table
//   extension of the same app, on another table of fixture A), raises nothing in any of the 100 cells and gives the same result in every state of
//   the two records: the live target field keeps the value it had (blank after Init, Clear or in a chain, the seeded or stored value otherwise),
//   Name, Keep and the key are copied (the key is not copied with InitPrimaryKeyFields false), whatever was done to either record before.
//   - Target states (source built in memory): untouched, Init, Clear, Reset, Validate of another field, Get, Insert, a filter, temporary, assigned
//     from another record, a second call, seeded or not.
//   - Source states (target after Init, live field seeded): built, Insert with and without trigger, Get, Get and Modify, Get and an unsaved edit,
//     FindFirst, FindSet, FindLast, Reset, Init, Validate, assigned, temporary built, inserted or assigned from a stored row, the row modified or
//     deleted through another variable, the record deleted itself, Commit between Get and the call, Get after Commit, Rename, Next, SetLoadFields,
//     filled by TransferFields. The recorded source facts: temporary yes or no, a row with its key stored yes or no (also yes for a temporary
//     record assigned from a stored row, no for a stored record whose row was deleted).
//   - Triggers: Rec of the OnInsert trigger of the source, inline or passed by var to a codeunit; Rec in an OnAfterInsert subscriber. Call forms:
//     (Src, false) with the key set by hand and (Src, true, true), for a target after Init and for the OnInsert trigger.
//   - Chain: Insert(true) of the source runs OnInsert, which runs Init, TransferFields and Insert(true) of the target: also for two sources in a
//     row, after a Commit, with a Commit between, with the target and the source modified afterwards, and with a temporary source (its OnInsert
//     runs and the target row is stored; the source row is not stored). The same with Base Application's Customer and Contact (the contact is
//     created through the OnInsert of Customer, no error, the contact's live field is blank).
//   - Other pairs of removed source fields (target after Init, source after Get and Modify, OnInsert both routes): Code[10], Code[20], Text[30],
//     Text[140], Text[2048] and Code[100] into Code[5], Code[250], Text[5] and Text[2048]; Boolean, Integer, Date, Enum, Code[10], Code[20] and
//     Text[30] into live fields of the same type and into removed fields of the same number.
//   - A stored row cannot hold a value in a removed field, so no cell has the removed field filled.
// Not measured: a removed field with a value (no AL code can write one); a source of another table than the one with the OnInsert trigger.
// local object: the owner app of each removed field and the state of each record are under test.
// BC versions: 27, 28, 29 by CI

codeunit 65060 "REC TRS State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "REC TRS Mode";
        Sub: Codeunit "REC TRS Subscriber";

    local procedure Initialize()
    var
        S: Record "REC TRS Src";
        Main: Record "REC TRS Main Tgt";
        C5: Record "REC TRS Tgt Code5";
        C250: Record "REC TRS Tgt Code250";
        T5: Record "REC TRS Tgt Text5";
        T2048: Record "REC TRS Tgt Text2048";
        Live: Record "REC TRS Tgt Live";
        Rem: Record "REC TRS Tgt Removed";
    begin
        S.DeleteAll(false);
        Main.DeleteAll(false);
        C5.DeleteAll(false);
        C250.DeleteAll(false);
        T5.DeleteAll(false);
        T2048.DeleteAll(false);
        Live.DeleteAll(false);
        Rem.DeleteAll(false);
        Mode.SetAll(2, 0, 0);
    end;

    local procedure Fill(var S: Record "REC TRS Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
    end;

    local procedure StoreSrc()
    var
        S: Record "REC TRS Src";
    begin
        Fill(S);
        S.Insert(false);
    end;

    local procedure StoreSrcOnly(No: Code[20])
    var
        S: Record "REC TRS Src";
    begin
        S."No." := No;
        S.Insert(false);
    end;

    local procedure StoreTgt(No: Code[20]; Live: Code[20])
    var
        T: Record "REC TRS Main Tgt";
    begin
        T."No." := No;
        T.Name := 'Stored';
        T."TRS Prior No." := Live;
        T.Insert(false);
    end;

    local procedure SrcFacts(var S: Record "REC TRS Src")
    var
        Chk: Record "REC TRS Src";
    begin
        Observer.Observe('source', 'temporary=' + Format(S.IsTemporary()) + ' stored=' + Format(Chk.Get(S."No.")));
    end;

    // One call on the main kind: the error code, the target and the facts of the source.
    local procedure RunMain(Tag: Text; var T: Record "REC TRS Main Tgt"; var S: Record "REC TRS Src"; Arg: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        if Arg = 1 then
            T."No." := 'K1';
        Ok := TryMain(T, S, Arg);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe(Tag + 'error', Err);
        Observer.Observe(Tag + 'target', 'tmp=' + Format(T.IsTemporary()) + ' ' + T."No." + '|' + T.Name + '|' + Format(T.Keep) + '|' + T."TRS Prior No.");
        SrcFacts(S);
    end;

    local procedure TryInsert(var S: Record "REC TRS Src"): Boolean
    var
        Runner: Codeunit "REC TRS Insert Runner";
    begin
        exit(Runner.Run(S));
    end;

    local procedure ChainInsert(var S: Record "REC TRS Src")
    var
        Ok: Boolean;
        Err: Text;
    begin
        Commit();
        Ok := TryInsert(S);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('insert error', Err);
    end;

    // The same without the Commit and without catching an error: a raised error fails the test.
    local procedure DirectInsert(var S: Record "REC TRS Src")
    begin
        S.Insert(true);
        Observer.Observe('insert error', 'not caught');
    end;

    local procedure ObserveStored(Kind: Integer; No: Code[20])
    begin
        Observer.Observe('stored ' + No, KindStored(Kind, No));
    end;

    local procedure ObserveSrcStored(No: Code[20])
    var
        S: Record "REC TRS Src";
    begin
        if S.Get(No) then
            Observer.Observe('source row ' + No, S.Name + '|' + Format(S.Keep))
        else
            Observer.Observe('source row ' + No, 'no row');
    end;

    local procedure ObserveKind(Kind: Integer; var S: Record "REC TRS Src"; Seed: Boolean; Arg: Integer)
    begin
        Observer.Observe('kind ' + Format(Kind), KindTF(Kind, S, Seed, Arg));
        SrcFacts(S);
    end;

    [TryFunction]
    local procedure TryMain(var T: Record "REC TRS Main Tgt"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryC5(var T: Record "REC TRS Tgt Code5"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryC250(var T: Record "REC TRS Tgt Code250"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryT5(var T: Record "REC TRS Tgt Text5"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryT2048(var T: Record "REC TRS Tgt Text2048"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryLive(var T: Record "REC TRS Tgt Live"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    [TryFunction]
    local procedure TryRem(var T: Record "REC TRS Tgt Removed"; var S: Record "REC TRS Src"; Arg: Integer)
    begin
        case Arg of
            0:
                T.TransferFields(S);
            1:
                T.TransferFields(S, false);
            2:
                T.TransferFields(S, true, true);
        end;
    end;

    // Init a target of the kind, optionally seed its live fields, TransferFields from S with the call form Arg, and return the error code and the target.
    local procedure KindTF(Kind: Integer; var S: Record "REC TRS Src"; Seed: Boolean; Arg: Integer): Text
    var
        Ok: Boolean;
        Err: Text;
        Main: Record "REC TRS Main Tgt";
        C5: Record "REC TRS Tgt Code5";
        C250: Record "REC TRS Tgt Code250";
        T5: Record "REC TRS Tgt Text5";
        T2048: Record "REC TRS Tgt Text2048";
        Live: Record "REC TRS Tgt Live";
        Rem: Record "REC TRS Tgt Removed";
    begin
        case Kind of
            0:
                begin
                    Main.Init();
                    if Arg = 1 then
                        Main."No." := 'K1';
                    if Seed then begin
                    Main."TRS Prior No." := 'KEEP';
                    end;
                    Ok := TryMain(Main, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(Main.IsTemporary()) + ' ' + Main."No." + '|' + Main.Name + '|' + Format(Main.Keep) + '|' + Format(Main."TRS Prior No.", 0, 9));
                end;
            1:
                begin
                    C5.Init();
                    if Arg = 1 then
                        C5."No." := 'K1';
                    if Seed then begin
                    C5."TRS F11" := 'S5';
                    C5."TRS F12" := 'S5';
                    C5."TRS F13" := 'S5';
                    C5."TRS F14" := 'S5';
                    C5."TRS F15" := 'S5';
                    C5."TRS F16" := 'S5';
                    end;
                    Ok := TryC5(C5, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(C5.IsTemporary()) + ' ' + C5."No." + '|' + C5.Name + '|' + Format(C5.Keep) + '|' + Format(C5."TRS F11", 0, 9) + '|' + Format(C5."TRS F12", 0, 9) + '|' + Format(C5."TRS F13", 0, 9) + '|' + Format(C5."TRS F14", 0, 9) + '|' + Format(C5."TRS F15", 0, 9) + '|' + Format(C5."TRS F16", 0, 9));
                end;
            2:
                begin
                    C250.Init();
                    if Arg = 1 then
                        C250."No." := 'K1';
                    if Seed then begin
                    C250."TRS F11" := 'S250';
                    C250."TRS F12" := 'S250';
                    C250."TRS F13" := 'S250';
                    C250."TRS F14" := 'S250';
                    C250."TRS F15" := 'S250';
                    C250."TRS F16" := 'S250';
                    end;
                    Ok := TryC250(C250, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(C250.IsTemporary()) + ' ' + C250."No." + '|' + C250.Name + '|' + Format(C250.Keep) + '|' + Format(C250."TRS F11", 0, 9) + '|' + Format(C250."TRS F12", 0, 9) + '|' + Format(C250."TRS F13", 0, 9) + '|' + Format(C250."TRS F14", 0, 9) + '|' + Format(C250."TRS F15", 0, 9) + '|' + Format(C250."TRS F16", 0, 9));
                end;
            3:
                begin
                    T5.Init();
                    if Arg = 1 then
                        T5."No." := 'K1';
                    if Seed then begin
                    T5."TRS F11" := 'T5';
                    T5."TRS F12" := 'T5';
                    T5."TRS F13" := 'T5';
                    T5."TRS F14" := 'T5';
                    T5."TRS F15" := 'T5';
                    T5."TRS F16" := 'T5';
                    end;
                    Ok := TryT5(T5, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(T5.IsTemporary()) + ' ' + T5."No." + '|' + T5.Name + '|' + Format(T5.Keep) + '|' + Format(T5."TRS F11", 0, 9) + '|' + Format(T5."TRS F12", 0, 9) + '|' + Format(T5."TRS F13", 0, 9) + '|' + Format(T5."TRS F14", 0, 9) + '|' + Format(T5."TRS F15", 0, 9) + '|' + Format(T5."TRS F16", 0, 9));
                end;
            4:
                begin
                    T2048.Init();
                    if Arg = 1 then
                        T2048."No." := 'K1';
                    if Seed then begin
                    T2048."TRS F11" := 'T2048';
                    T2048."TRS F12" := 'T2048';
                    T2048."TRS F13" := 'T2048';
                    T2048."TRS F14" := 'T2048';
                    T2048."TRS F15" := 'T2048';
                    T2048."TRS F16" := 'T2048';
                    end;
                    Ok := TryT2048(T2048, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(T2048.IsTemporary()) + ' ' + T2048."No." + '|' + T2048.Name + '|' + Format(T2048.Keep) + '|' + Format(T2048."TRS F11", 0, 9) + '|' + Format(T2048."TRS F12", 0, 9) + '|' + Format(T2048."TRS F13", 0, 9) + '|' + Format(T2048."TRS F14", 0, 9) + '|' + Format(T2048."TRS F15", 0, 9) + '|' + Format(T2048."TRS F16", 0, 9));
                end;
            5:
                begin
                    Live.Init();
                    if Arg = 1 then
                        Live."No." := 'K1';
                    if Seed then begin
                    Live."TRS L21" := true;
                    Live."TRS L22" := 7;
                    Live."TRS L23" := 20250101D;
                    Live."TRS L24" := Enum::"REC TRS Kind"::Two;
                    Live."TRS L25" := 'C10';
                    Live."TRS L26" := 'C20';
                    Live."TRS L27" := 'T30';
                    end;
                    Ok := TryLive(Live, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(Live.IsTemporary()) + ' ' + Live."No." + '|' + Live.Name + '|' + Format(Live.Keep) + '|' + Format(Live."TRS L21", 0, 9) + '|' + Format(Live."TRS L22", 0, 9) + '|' + Format(Live."TRS L23", 0, 9) + '|' + Format(Live."TRS L24", 0, 9) + '|' + Format(Live."TRS L25", 0, 9) + '|' + Format(Live."TRS L26", 0, 9) + '|' + Format(Live."TRS L27", 0, 9));
                end;
            6:
                begin
                    Rem.Init();
                    if Arg = 1 then
                        Rem."No." := 'K1';
                    if Seed then begin
                    end;
                    Ok := TryRem(Rem, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(Rem.IsTemporary()) + ' ' + Rem."No." + '|' + Rem.Name + '|' + Format(Rem.Keep));
                end;
        end;
    end;

    // The stored target of the kind with the key No, after the OnInsert route.
    local procedure KindStored(Kind: Integer; No: Code[20]): Text
    var
        Main: Record "REC TRS Main Tgt";
        C5: Record "REC TRS Tgt Code5";
        C250: Record "REC TRS Tgt Code250";
        T5: Record "REC TRS Tgt Text5";
        T2048: Record "REC TRS Tgt Text2048";
        Live: Record "REC TRS Tgt Live";
        Rem: Record "REC TRS Tgt Removed";
    begin
        case Kind of
            0:
                begin
                    if not Main.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(Main.IsTemporary()) + ' ' + Main."No." + '|' + Main.Name + '|' + Format(Main.Keep) + '|' + Format(Main."TRS Prior No.", 0, 9));
                end;
            1:
                begin
                    if not C5.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(C5.IsTemporary()) + ' ' + C5."No." + '|' + C5.Name + '|' + Format(C5.Keep) + '|' + Format(C5."TRS F11", 0, 9) + '|' + Format(C5."TRS F12", 0, 9) + '|' + Format(C5."TRS F13", 0, 9) + '|' + Format(C5."TRS F14", 0, 9) + '|' + Format(C5."TRS F15", 0, 9) + '|' + Format(C5."TRS F16", 0, 9));
                end;
            2:
                begin
                    if not C250.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(C250.IsTemporary()) + ' ' + C250."No." + '|' + C250.Name + '|' + Format(C250.Keep) + '|' + Format(C250."TRS F11", 0, 9) + '|' + Format(C250."TRS F12", 0, 9) + '|' + Format(C250."TRS F13", 0, 9) + '|' + Format(C250."TRS F14", 0, 9) + '|' + Format(C250."TRS F15", 0, 9) + '|' + Format(C250."TRS F16", 0, 9));
                end;
            3:
                begin
                    if not T5.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(T5.IsTemporary()) + ' ' + T5."No." + '|' + T5.Name + '|' + Format(T5.Keep) + '|' + Format(T5."TRS F11", 0, 9) + '|' + Format(T5."TRS F12", 0, 9) + '|' + Format(T5."TRS F13", 0, 9) + '|' + Format(T5."TRS F14", 0, 9) + '|' + Format(T5."TRS F15", 0, 9) + '|' + Format(T5."TRS F16", 0, 9));
                end;
            4:
                begin
                    if not T2048.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(T2048.IsTemporary()) + ' ' + T2048."No." + '|' + T2048.Name + '|' + Format(T2048.Keep) + '|' + Format(T2048."TRS F11", 0, 9) + '|' + Format(T2048."TRS F12", 0, 9) + '|' + Format(T2048."TRS F13", 0, 9) + '|' + Format(T2048."TRS F14", 0, 9) + '|' + Format(T2048."TRS F15", 0, 9) + '|' + Format(T2048."TRS F16", 0, 9));
                end;
            5:
                begin
                    if not Live.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(Live.IsTemporary()) + ' ' + Live."No." + '|' + Live.Name + '|' + Format(Live.Keep) + '|' + Format(Live."TRS L21", 0, 9) + '|' + Format(Live."TRS L22", 0, 9) + '|' + Format(Live."TRS L23", 0, 9) + '|' + Format(Live."TRS L24", 0, 9) + '|' + Format(Live."TRS L25", 0, 9) + '|' + Format(Live."TRS L26", 0, 9) + '|' + Format(Live."TRS L27", 0, 9));
                end;
            6:
                begin
                    if not Rem.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(Rem.IsTemporary()) + ' ' + Rem."No." + '|' + Rem.Name + '|' + Format(Rem.Keep));
                end;
        end;
    end;

    // The setup the OnInsert of Customer needs to create a contact: a business relation for customers in the marketing setup.
    local procedure RealSetup()
    var
        Rel: Record "Business Relation";
        RMSetup: Record "Marketing Setup";
    begin
        if not Rel.Get('LTTRS') then begin
            Rel.Code := 'LTTRS';
            Rel.Description := 'TRS probe';
            Rel.Insert();
        end;
        if not RMSetup.Get() then
            RMSetup.Insert();
        RMSetup."Bus. Rel. Code for Customers" := 'LTTRS';
        RMSetup.Modify();
    end;

    local procedure RealCust(var Cust: Record Customer; No: Code[20]; Name: Text[100])
    begin
        Clear(Cust);
        Cust."No." := No;
        Cust.Name := Name;
    end;

    local procedure RealInsert(var Cust: Record Customer)
    begin
        Cust.Insert(true);
        Observer.Observe('insert error', 'not caught');
    end;

    local procedure ObserveContact(Name: Text[100])
    var
        Cont: Record Contact;
    begin
        Cont.SetRange(Name, Name);
        Observer.Observe('contacts named ' + Name, Format(Cont.Count()));
        if Cont.FindFirst() then
            Observer.Observe('contact ' + Name, Cont.Name + '|' + Cont."TRS Prior No." + '|' + Format(Cont.Type));
    end;

    local procedure RealTransfer(var Cust: Record Customer)
    var
        Cont: Record Contact;
    begin
        Cont.Init();
        Cont."TRS Prior No." := 'KEEP';
        Cont.TransferFields(Cust);
        Observer.Observe('contact', Cont."No." + '|' + Cont.Name + '|' + Cont."TRS Prior No.");
        Observer.Observe('source', 'temporary=' + Format(Cust.IsTemporary()));
    end;

    [Test]
    procedure Target_Untouched_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_Untouched()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Init();
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterInit_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_SeededThenCleared()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T."TRS Prior No." := 'KEEP';
        Clear(T);
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterClear_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        Clear(T);
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterReset_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T."TRS Prior No." := 'KEEP';
        T.Reset();
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterValidate_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Validate(Name, 'Old');
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|OLD');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterGet_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterInsert_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T."No." := 'X1';
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_Filtered_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.SetRange("No.", 'Z');
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_Temporary_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        TT."TRS Prior No." := 'KEEP';
        RunMain('', TT, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_Temporary_AfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        TT.Init();
        RunMain('', TT, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AssignedFromOther()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        StoreTgt('O1', 'OTHER');
        O2.Get('O1');
        T := O2;
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|OTHER');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_SecondCall_SourceChanged()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Init();
        RunMain('first ', T, S, 0);
        S.Name := 'Eve';
        RunMain('second ', T, S, 0);
        Observer.Expect('first error', '');
        Observer.Expect('first target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Expect('second error', '');
        Observer.Expect('second target', 'tmp=No C1|Eve|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Target_AfterTransferFromOtherTarget()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        StoreTgt('O1', 'OTHER');
        O2.Get('O1');
        T.TransferFields(O2);
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|OTHER');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Built_Insert_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        S.Insert(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Built_InsertWithTrigger_RouteOff_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        S.Insert(true);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGet_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGetAndModify_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGetAndModifyWithTrigger_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(true);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGetAndUnsavedEdit_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterSetRangeFindFirst_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.SetRange(Name, 'Adam');
        S.FindFirst();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterFindSet_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.FindSet();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterFindLast_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.FindLast();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGetThenReset_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Reset();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_BuiltThenReset_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        S.Reset();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterInit_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        S.Init();
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterGetThenInit_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Init();
        S."No." := 'C2';
        S.Name := 'Eve';
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C2|Eve|0|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterValidate_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        S.Validate("No.", 'C1');
        S.Validate(Name, 'Adam');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|0|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AssignedFromOther_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(O);
        S := O;
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AssignedFromStored_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        O.Get('C1');
        S := O;
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_TemporaryInserted_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(ST);
        ST.Insert();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=Yes stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_TemporaryBuilt_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(ST);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=Yes stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_TemporaryAssignedFromStored_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        O.Get('C1');
        ST := O;
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=Yes stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_RowModifiedByOtherAfterGet_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        O.Get('C1');
        O.Name := 'Eve';
        O.Modify(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_RowDeletedByOtherAfterGet_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        O.Get('C1');
        O.Delete(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_DeletedByItself_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Delete(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Source_CommitAfterGet_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        Commit();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_GetAfterCommit_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        Commit();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterRename_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Rename('C9');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C9|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_AfterNextOfTwoRows_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        O."No." := 'C2';
        O.Name := 'Eve';
        O.Insert(false);
        S.FindSet();
        S.Next();
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C2|Eve|0|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_PartiallyLoaded_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.SetLoadFields(Name);
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Source_FilledByTransferFields_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        O.Get('C1');
        S.TransferFields(O);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_OnInsert_RecInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 0, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_OnInsert_RecByVarToCodeunit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_OnAfterInsertSubscriber()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(2, 0, 0);
        BindSubscription(Sub);
        Fill(S);
        ChainInsert(S);
        UnbindSubscription(Sub);
        ObserveStored(0, 'S1X');
        Observer.Expect('insert error', '');
        Observer.Expect('stored S1X', 'tmp=No S1X|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Trigger_OnInsert_SourceInsertedWithoutTrigger()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        S.Insert(false);
        ObserveStored(0, 'C1');
        Observer.Expect('stored C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_False_TargetAfterInit_SourceBuilt()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 1);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No K1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_False_TargetAfterInit_SourceAfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 1);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No K1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_False_InOnInsert_Codeunit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 1);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'K1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored K1', 'tmp=No K1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_False_InOnInsert_Inline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 0, 1);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'K1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored K1', 'tmp=No K1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_TrueTrue_TargetAfterInit_SourceBuilt()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 2);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_TrueTrue_TargetAfterInit_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 2);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_TrueTrue_InOnInsert_Codeunit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 2);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_TrueTrue_InOnInsert_Inline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 0, 2);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_InsertWithTrigger()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        ObserveSrcStored('C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('source row C1', 'Adam|3');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_InsertWithoutTrigger_Control()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        S.Insert(false);
        ObserveStored(0, 'C1');
        Observer.Expect('stored C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TwoSourcesInARow()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        S."No." := 'C2';
        S.Name := 'Eve';
        ChainInsert(S);
        ObserveStored(0, 'C1');
        ObserveStored(0, 'C2');
        Observer.Expect('insert error', '');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('stored C2', 'tmp=No C2|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TwoSourcesTwoVariables()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        O."No." := 'C2';
        O.Name := 'Eve';
        ChainInsert(O);
        ObserveStored(0, 'C1');
        ObserveStored(0, 'C2');
        Observer.Expect('insert error', '');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('stored C2', 'tmp=No C2|Eve|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_AfterCommit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Commit();
        Fill(S);
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_CommitBetweenTwoSources()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        Commit();
        S."No." := 'C2';
        S.Name := 'Eve';
        ChainInsert(S);
        ObserveStored(0, 'C1');
        ObserveStored(0, 'C2');
        Observer.Expect('insert error', '');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('stored C2', 'tmp=No C2|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TargetModifiedAfterwards()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        T.Get('C1');
        T."TRS Prior No." := 'NEW';
        T.Modify(true);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_SourceModifiedAfterwards()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        ChainInsert(S);
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(true);
        ObserveStored(0, 'C1');
        ObserveSrcStored('C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('source row C1', 'Eve|3');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TemporarySourceInsertWithTrigger()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(ST);
        ChainInsert(ST);
        ObserveStored(0, 'C1');
        ObserveSrcStored('C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('source row C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TemporarySourceInsertWithoutTrigger()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(ST);
        ST.Insert(false);
        ObserveStored(0, 'C1');
        Observer.Expect('stored C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_SourceVariableUsedBeforeForAGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        StoreSrcOnly('Z9');
        S.Get('Z9');
        S."No." := 'C1';
        S.Name := 'Adam';
        ChainInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_NoCommit_InsertWithTrigger_Direct()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        DirectInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_NoCommit_Inline_Direct()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 0, 0);
        Fill(S);
        DirectInsert(S);
        ObserveStored(0, 'C1');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_NoCommit_TemporarySource_Direct()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(ST);
        DirectInsert(ST);
        ObserveStored(0, 'C1');
        ObserveSrcStored('C1');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('source row C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_NoCommit_TwoSourcesInARow_Direct()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 0, 0);
        Fill(S);
        DirectInsert(S);
        S."No." := 'C2';
        S.Name := 'Eve';
        DirectInsert(S);
        ObserveStored(0, 'C1');
        ObserveStored(0, 'C2');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|');
        Observer.Expect('stored C2', 'tmp=No C2|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Pair1_C5_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(1, S, true, 0);
        Observer.Expect('kind 1', 'err= tmp=No C1|Adam|3|S5|S5|S5|S5|S5|S5');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair1_C5_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(1, S, true, 0);
        Observer.Expect('kind 1', 'err= tmp=No C1|Eve|3|S5|S5|S5|S5|S5|S5');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair1_C5_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 1, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(1, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair1_C5_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 1, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(1, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair2_C250_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(2, S, true, 0);
        Observer.Expect('kind 2', 'err= tmp=No C1|Adam|3|S250|S250|S250|S250|S250|S250');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair2_C250_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(2, S, true, 0);
        Observer.Expect('kind 2', 'err= tmp=No C1|Eve|3|S250|S250|S250|S250|S250|S250');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair2_C250_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 2, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(2, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair2_C250_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 2, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(2, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair3_T5_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(3, S, true, 0);
        Observer.Expect('kind 3', 'err= tmp=No C1|Adam|3|T5|T5|T5|T5|T5|T5');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair3_T5_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(3, S, true, 0);
        Observer.Expect('kind 3', 'err= tmp=No C1|Eve|3|T5|T5|T5|T5|T5|T5');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair3_T5_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 3, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(3, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair3_T5_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 3, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(3, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair4_T2048_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(4, S, true, 0);
        Observer.Expect('kind 4', 'err= tmp=No C1|Adam|3|T2048|T2048|T2048|T2048|T2048|T2048');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair4_T2048_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(4, S, true, 0);
        Observer.Expect('kind 4', 'err= tmp=No C1|Eve|3|T2048|T2048|T2048|T2048|T2048|T2048');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair4_T2048_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 4, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(4, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair4_T2048_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 4, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(4, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair5_Live_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(5, S, true, 0);
        Observer.Expect('kind 5', 'err= tmp=No C1|Adam|3|true|7|2025-01-01|1|C10|C20|T30');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair5_Live_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(5, S, true, 0);
        Observer.Expect('kind 5', 'err= tmp=No C1|Eve|3|true|7|2025-01-01|1|C10|C20|T30');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair5_Live_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 5, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(5, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|false|0||0|||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair5_Live_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 5, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(5, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|false|0||0|||');
        Observer.Verify();
    end;

    [Test]
    procedure Pair6_Rem_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Fill(S);
        ObserveKind(6, S, true, 0);
        Observer.Expect('kind 6', 'err= tmp=No C1|Adam|3');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Pair6_Rem_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        ObserveKind(6, S, true, 0);
        Observer.Expect('kind 6', 'err= tmp=No C1|Eve|3');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Pair6_Rem_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(0, 6, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(6, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3');
        Observer.Verify();
    end;

    [Test]
    procedure Pair6_Rem_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        Mode.SetAll(1, 6, 0);
        Fill(S);
        ChainInsert(S);
        ObserveStored(6, 'C1');
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerInsertWithTrigger_ContactCreated()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        RealSetup();
        RealCust(Cust, 'LTTRS11', 'LTTRS Adam1');
        RealInsert(Cust);
        ObserveContact('LTTRS Adam1');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts named LTTRS Adam1', '1');
        Observer.Expect('contact LTTRS Adam1', 'LTTRS Adam1||Company');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerAfterGetAndModify_ContactAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        RealSetup();
        RealCust(Cust, 'LTTRS221', 'LTTRS Adam2');
        RealInsert(Cust);
        Cust.Get('LTTRS221');
        Cust.Name := 'Eve';
        Cust.Modify(false);
        RealTransfer(Cust);
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contact', 'LTTRS221|Eve|KEEP');
        Observer.Expect('source', 'temporary=No');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerBuilt_ContactAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        RealCust(Cust, 'LTTRS31', 'LTTRS Adam3');
        RealTransfer(Cust);
        Observer.Expect('contact', 'LTTRS31|LTTRS Adam3|KEEP');
        Observer.Expect('source', 'temporary=No');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerInsertWithTrigger_TwoInARow()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        O2: Record "REC TRS Main Tgt";
        Cust: Record Customer;
    begin
        Initialize();
        RealSetup();
        RealCust(Cust, 'LTTRS41', 'LTTRS Adam4');
        RealInsert(Cust);
        RealCust(Cust, 'LTTRS42', 'LTTRS Eve4');
        RealInsert(Cust);
        ObserveContact('LTTRS Adam4');
        ObserveContact('LTTRS Eve4');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts named LTTRS Adam4', '1');
        Observer.Expect('contact LTTRS Adam4', 'LTTRS Adam4||Company');
        Observer.Expect('contacts named LTTRS Eve4', '1');
        Observer.Expect('contact LTTRS Eve4', 'LTTRS Eve4||Company');
        Observer.Verify();
    end;
}

// local object: runs the Insert(true) of the source so that the test can read the error and the rows left
codeunit 65062 "REC TRS Insert Runner"
{
    TableNo = "REC TRS Src";

    trigger OnRun()
    begin
        Rec.Insert(true);
    end;
}

codeunit 65063 "REC TRS Cust Insert Runner"
{
    TableNo = Customer;

    trigger OnRun()
    begin
        Rec.Insert(true);
    end;
}

// Copies the customer into the main target in OnAfterInsert when bound.
codeunit 65061 "REC TRS Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"REC TRS Src", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertSource(var Rec: Record "REC TRS Src")
    var
        T: Record "REC TRS Main Tgt";
    begin
        T.Init();
        T.TransferFields(Rec);
        T."No." := 'S1X';
        T.Insert(true);
    end;
}
