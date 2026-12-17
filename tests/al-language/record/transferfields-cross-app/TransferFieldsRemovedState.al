// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the tables, codeunits and enums of cross-app fixture A (ids 65010-65020, 65222-65239 and 65266-65270) and the table extensions of fixture B
//   (tests/al-language-xapp-a/TrsXaObjects.al, tests/al-language-xapp-b/TrsXbExtensions.al); Base Application's Customer and Contact (extended by fixture B)
// Probe: al-runner (TransferFields of a removed source field into a live field of another type in the OnInsert trigger of the source, after
//   TransferFieldsRemovedCrossApp.al). The source table and the target table are tables of fixture A; the removed Code[10] field (65030) and the
//   live Code[20] field of the same number are fields of table extensions of fixture B, as the removed customer field and the live contact field of a
//   base application are fields of extensions of one app on two tables of another app. Every cell records: whether the call raised (code), the
//   target's key, Name, Keep and live fields, and for the source whether the record was temporary and whether a row with its key is stored.
// Facts (BC 29.0 on the local container, CI measures 27.5, 28.5 and 29.0): TransferFields from a record whose field of number N is declared
//   ObsoleteState = Removed (Code[10], in a table extension of one app) into a record whose field of the same number is live (Code[20], in a table
//   extension of the same app, on another table of fixture A), raises nothing in any of the first 100 cells and gives the same result in every state of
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
// Round 2 (54 more cells, at the end of the codeunit; BC 29.0 local): no cell raises either, and the live target field keeps its value in all of them.
//   - Both sides not plain: source stored (Get) or temporary, target stored (Get) or temporary, seeded; the stored target's own value (OLD, KEEP) stays.
//   - The real chain, own tables: after Insert(true) created the target, Modify(true) of the source runs a codeunit (or inline code) that reads the
//     stored target with Get, calls TransferFields and Modify; twice, seeded or not: Name is copied, the live field keeps its value.
//   - The real Customer and Contact: Customer.Modify(true) with the changed field set from AL does not run the contact update at all (xRec holds the
//     same values as Rec inside the trigger when Modify is called from AL code, so the check for a needed update is false); it runs when the
//     contact's name is blank, and then Contact.TransferFields(Customer) on the stored contact keeps the live Code[20] field (blank or KEEP), twice.
//   - Frames: TransferFields in a procedure and in OnInsert, OnModify and a field's OnValidate of the target table; Rec and xRec in OnModify, Rec in
//     OnDelete, OnRename (xRec too) and a field's OnValidate of the source table. xRec in OnModify and OnRename holds the new values here too.
//   - By value: source, target and both as a by-value parameter: the copy is changed, the caller's variable is not (the target) or is (a var target).
//   - Non-extensible enum: a removed enum field into a live and into a removed field of the same enum, a live second enum field as the control.
//   - Own tables (both tables and the fields of both in one app): the pairs of the earlier cells, in four states.
//   - A page: Rec of a card in OnAfterGetRecord, and in an action invoked by a TestPage.
// Round 3, block A (19 more cells, at the end of the codeunit; BC 29.0 local): no cell raises, and the live target field keeps its value in all of them.
//   - The Rec of a procedure of the source's own table as the source (Target.TransferFields(Rec)): source built or after Get, target after Init seeded or not: Name,
//     Keep and the key are copied, the live field keeps its value (KEEP or blank).
//   - The Rec of a codeunit with TableNo as the source (the codeunit builds the target after Init, seeded or not) and as the target (the caller's record after Init, seeded or
//     not), started with Codeunit.Run(Id, Rec), the source built or read with Get: the same result; the caller's target shows the copy afterwards.
//   - A card's Rec as the target, in OnAfterGetRecord and in an action invoked by a TestPage, the source read with Get, the stored row seeded or not: Rec holds the copy (key
//     C1, live field KEEP or blank), the stored row is unchanged (no Modify), no row with the copied key is stored.
//   - Unseeded runs of the mixed pairs: (stored source, temporary target), (temporary, stored), (temporary, temporary): the live field of the target keeps its value (blank, OLD, blank).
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

    // ---- round 2 ----

    local procedure Initialize2()
    var
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        EL: Record "REC TRS Enum Live";
        ER: Record "REC TRS Enum Rem";
        OS: Record "REC TRS Own Src";
        OC5: Record "REC TRS Own Code5";
        OC250: Record "REC TRS Own Code250";
        OT5: Record "REC TRS Own Text5";
        OT2048: Record "REC TRS Own Text2048";
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        FS.DeleteAll(false);
        FT.DeleteAll(false);
        ES.DeleteAll(false);
        EL.DeleteAll(false);
        ER.DeleteAll(false);
        OS.DeleteAll(false);
        OC5.DeleteAll(false);
        OC250.DeleteAll(false);
        OT5.DeleteAll(false);
        OT2048.DeleteAll(false);
        FrameMode.SetAll(0, 0, '');
    end;

    local procedure SnapMain(var T: Record "REC TRS Main Tgt"): Text
    begin
        exit('tmp=' + Format(T.IsTemporary()) + ' ' + T."No." + '|' + T.Name + '|' + Format(T.Keep) + '|' + T."TRS Prior No.");
    end;

    // The source or the target (or both) as a by-value parameter: the call works on the copy; the caller reads its own variable afterwards.
    local procedure ByValSource(var T: Record "REC TRS Main Tgt"; S: Record "REC TRS Src")
    begin
        RunMain('', T, S, 0);
    end;

    local procedure ByValTarget(T: Record "REC TRS Main Tgt"; var S: Record "REC TRS Src")
    begin
        RunMain('', T, S, 0);
    end;

    local procedure ByValBoth(T: Record "REC TRS Main Tgt"; S: Record "REC TRS Src")
    begin
        RunMain('', T, S, 0);
    end;

    local procedure FrmFill(var S: Record "REC TRS Frm Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
    end;

    local procedure FrmStoreSrc()
    var
        S: Record "REC TRS Frm Src";
    begin
        FrmFill(S);
        S.Insert(false);
    end;

    local procedure FrmStoreTgt()
    var
        T: Record "REC TRS Frm Tgt";
    begin
        T."No." := 'C1';
        T.Name := 'OLD';
        T.Insert(false);
    end;

    local procedure FrmSnap(var T: Record "REC TRS Frm Tgt"): Text
    begin
        exit('tmp=' + Format(T.IsTemporary()) + ' ' + T."No." + '|' + T.Name + '|' + Format(T.Keep) + '|' + T."TRS Prior No.");
    end;

    [TryFunction]
    local procedure TryPull(var T: Record "REC TRS Frm Tgt"; var S: Record "REC TRS Frm Src")
    begin
        T.Pull(S);
    end;

    local procedure FrmSrcFacts(var S: Record "REC TRS Frm Src")
    var
        Chk: Record "REC TRS Frm Src";
    begin
        Observer.Observe('source', 'temporary=' + Format(S.IsTemporary()) + ' stored=' + Format(Chk.Get(S."No.")));
    end;

    // The procedure of the target table: the error code, the target and the facts of the source.
    local procedure FrmPull(var T: Record "REC TRS Frm Tgt"; var S: Record "REC TRS Frm Src")
    var
        Ok: Boolean;
        Err: Text;
    begin
        Ok := TryPull(T, S);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        Observer.Observe('target', FrmSnap(T));
        FrmSrcFacts(S);
    end;

    // Insert(true), Modify(true) or Validate(Name) of the frame target in a runner codeunit (the operation is in the frame mode).
    local procedure FrmTgtRun(var T: Record "REC TRS Frm Tgt")
    var
        Runner: Codeunit "REC TRS Frm Tgt Runner";
        Chk: Record "REC TRS Frm Tgt";
        Ok: Boolean;
        Err: Text;
    begin
        Commit();
        Ok := Runner.Run(T);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        Observer.Observe('target', FrmSnap(T));
        if Chk.Get('C1') then
            Observer.Observe('stored C1', FrmSnap(Chk))
        else
            Observer.Observe('stored C1', 'no row');
    end;

    // Modify(true), Delete(true), Rename or Validate(Name) of the frame source in a runner codeunit: the error code and the rows left.
    local procedure FrmSrcRun(var S: Record "REC TRS Frm Src")
    var
        Runner: Codeunit "REC TRS Frm Src Runner";
        Chk: Record "REC TRS Frm Src";
        Ok: Boolean;
        Err: Text;
    begin
        Commit();
        Ok := Runner.Run(S);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        if Chk.Get('C1') then
            Observer.Observe('source C1', Chk.Name)
        else
            Observer.Observe('source C1', 'no row');
        if Chk.Get('C9') then
            Observer.Observe('source C9', Chk.Name)
        else
            Observer.Observe('source C9', 'no row');
    end;

    local procedure EnumFill(var S: Record "REC TRS Enum Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S."TRS E2" := S."TRS E2"::Two;
    end;

    local procedure EnumStoreSrc()
    var
        S: Record "REC TRS Enum Src";
    begin
        EnumFill(S);
        S.Insert(false);
    end;

    [TryFunction]
    local procedure TryEnumLive(var T: Record "REC TRS Enum Live"; var S: Record "REC TRS Enum Src")
    begin
        T.TransferFields(S);
    end;

    [TryFunction]
    local procedure TryEnumRem(var T: Record "REC TRS Enum Rem"; var S: Record "REC TRS Enum Src")
    begin
        T.TransferFields(S);
    end;

    // Kind 1: target with both enum fields live; kind 2: target with the first removed and the second live. The target's live fields are seeded with the other value.
    local procedure EnumRun(Kind: Integer; var S: Record "REC TRS Enum Src")
    var
        L: Record "REC TRS Enum Live";
        R: Record "REC TRS Enum Rem";
        Ok: Boolean;
        Err: Text;
    begin
        case Kind of
            1:
                begin
                    L.Init();
                    L."TRS E1" := L."TRS E1"::Two;
                    L."TRS E2" := L."TRS E2"::One;
                    Ok := TryEnumLive(L, S);
                    if not Ok then
                        Err := GetLastErrorCode();
                    Observer.Observe('error', Err);
                    Observer.Observe('target', 'E1=' + Format(L."TRS E1", 0, 9) + ' E2=' + Format(L."TRS E2", 0, 9) + ' ' + L."No." + '|' + L.Name);
                end;
            2:
                begin
                    R.Init();
                    R."TRS E2" := R."TRS E2"::One;
                    Ok := TryEnumRem(R, S);
                    if not Ok then
                        Err := GetLastErrorCode();
                    Observer.Observe('error', Err);
                    Observer.Observe('target', 'E2=' + Format(R."TRS E2", 0, 9) + ' ' + R."No." + '|' + R.Name);
                end;
        end;
        Observer.Observe('source', 'E2=' + Format(S."TRS E2", 0, 9));
    end;

    local procedure OwnFill(var S: Record "REC TRS Own Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
    end;

    local procedure OwnStoreSrc()
    var
        S: Record "REC TRS Own Src";
    begin
        OwnFill(S);
        S.Insert(false);
    end;

    local procedure OwnSrcFacts(var S: Record "REC TRS Own Src")
    var
        Chk: Record "REC TRS Own Src";
    begin
        Observer.Observe('source', 'temporary=' + Format(S.IsTemporary()) + ' stored=' + Format(Chk.Get(S."No.")));
    end;

    local procedure OwnChainInsert(var S: Record "REC TRS Own Src")
    var
        Runner: Codeunit "REC TRS Own Insert Runner";
        Ok: Boolean;
        Err: Text;
    begin
        Commit();
        Ok := Runner.Run(S);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('insert error', Err);
    end;

    // The real chain, my own: insert (the target row is created by OnInsert), optionally seed the target, then two Modify of the source (OnModify reads the stored target).
    local procedure FrmChain(Frame: Integer; Seed: Boolean)
    var
        FS: Record "REC TRS Frm Src";
        T: Record "REC TRS Main Tgt";
        Mode: Codeunit "REC TRS Frame Mode";
        Runner: Codeunit "REC TRS Frm Src Runner";
        Ok: Boolean;
        Err: Text;
    begin
        Mode.SetAll(Frame, 5, '');
        FrmFill(FS);
        Commit();
        Ok := Runner.Run(FS);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('insert error', Err);
        Observer.Observe('stored after insert', KindStored(0, 'C1'));
        if Seed then begin
            T.Get('C1');
            T."TRS Prior No." := 'KEEP';
            T.Modify(false);
        end;
        Mode.SetAll(Frame, 1, '');
        FS.Get('C1');
        FS.Name := 'Eve';
        Commit();
        Clear(Err);
        Ok := Runner.Run(FS);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('first modify error', Err);
        Observer.Observe('stored after first modify', KindStored(0, 'C1'));
        FS.Get('C1');
        FS.Name := 'Zed';
        Commit();
        Clear(Err);
        Ok := Runner.Run(FS);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('second modify error', Err);
        Observer.Observe('stored after second modify', KindStored(0, 'C1'));
    end;

    local procedure BlankContactName(No: Code[20])
    var
        Cont: Record Contact;
    begin
        Cont.Get(No);
        Cont.Name := '';
        Cont.Modify(false);
    end;

    local procedure ContactCity(No: Code[20]): Text
    var
        Cont: Record Contact;
    begin
        if Cont.Get(No) then
            exit(Cont.City);
    end;

    local procedure ContactFacts(No: Code[20]): Text
    var
        Cont: Record Contact;
    begin
        if not Cont.Get(No) then
            exit('no contact');
        exit(Cont.Name + '|' + Cont."TRS Prior No." + '|' + Format(Cont.Type));
    end;

    // The real Customer and Contact: after the insert created the contact, Customer.Modify(true) twice; the contact after each.
    local procedure RealModifyChain(CustNo: Code[20]; Name: Text[100]; Seed: Boolean; Blank: Boolean)
    var
        Cust: Record Customer;
        Cont: Record Contact;
        Rel: Record "Contact Business Relation";
        Sub: Codeunit "REC TRS Real Subscriber";
        Log: Codeunit "REC TRS Real Log";
        ContNo: Code[20];
    begin
        BindSubscription(Sub);
        Log.Take();
        Cont.SetRange(Name, Name);
        Observer.Observe('contacts after insert', Format(Cont.Count()));
        if not Cont.FindFirst() then
            exit;
        ContNo := Cont."No.";
        Observer.Observe('contact after insert', ContactFacts(ContNo));
        Rel.SetRange("Link to Table", Rel."Link to Table"::Customer);
        Rel.SetRange("No.", CustNo);
        Observer.Observe('relations of the customer', Format(Rel.Count()));
        if Rel.FindFirst() then
            Observer.Observe('relation points to the contact', Format(Rel."Contact No." = ContNo));
        if Seed then begin
            Cont."TRS Prior No." := 'KEEP';
            Cont.Modify(false);
            Observer.Observe('contact seeded', ContactFacts(ContNo));
        end;
        if Blank then
            BlankContactName(ContNo);
        Cust.Get(CustNo);
        Cust.Name := CopyStr(Name + ' Eve', 1, 100);
        Cust.City := 'Berlin';
        Cust.Modify(true);
        Observer.Observe('log first modify', Log.Take());
        Observer.Observe('contact city', ContactCity(ContNo));
        Observer.Observe('customer after first modify', Cust.Name);
        Observer.Observe('contact after first modify', ContactFacts(ContNo));
        if Blank then
            BlankContactName(ContNo);
        Cust.Get(CustNo);
        Cust.Name := CopyStr(Name + ' Zed', 1, 100);
        Cust.Modify(true);
        Observer.Observe('log second modify', Log.Take());
        Observer.Observe('customer after second modify', Cust.Name);
        Observer.Observe('contact after second modify', ContactFacts(ContNo));
    end;

    // Opens the card on the source table in a runner codeunit (and invokes the action when the frame says 22).
    local procedure PageRun()
    var
        Runner: Codeunit "REC TRS Page Runner";
        Ok: Boolean;
        Err: Text;
    begin
        Commit();
        Ok := Runner.Run();
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('page error', Err);
    end;

    [TryFunction]
    local procedure TryOwnOC5(var T: Record "REC TRS Own Code5"; var S: Record "REC TRS Own Src"; Arg: Integer)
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
    local procedure TryOwnOC250(var T: Record "REC TRS Own Code250"; var S: Record "REC TRS Own Src"; Arg: Integer)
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
    local procedure TryOwnOT5(var T: Record "REC TRS Own Text5"; var S: Record "REC TRS Own Src"; Arg: Integer)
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
    local procedure TryOwnOT2048(var T: Record "REC TRS Own Text2048"; var S: Record "REC TRS Own Src"; Arg: Integer)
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
    local procedure OwnKindTF(Kind: Integer; var S: Record "REC TRS Own Src"; Seed: Boolean; Arg: Integer): Text
    var
        Ok: Boolean;
        Err: Text;
        OC5: Record "REC TRS Own Code5";
        OC250: Record "REC TRS Own Code250";
        OT5: Record "REC TRS Own Text5";
        OT2048: Record "REC TRS Own Text2048";
    begin
        case Kind of
            1:
                begin
                    OC5.Init();
                    if Arg = 1 then
                        OC5."No." := 'K1';
                    if Seed then begin
                    OC5."TRS F11" := 'S5';
                    OC5."TRS F12" := 'S5';
                    OC5."TRS F13" := 'S5';
                    OC5."TRS F14" := 'S5';
                    OC5."TRS F15" := 'S5';
                    OC5."TRS F16" := 'S5';
                    end;
                    Ok := TryOwnOC5(OC5, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(OC5.IsTemporary()) + ' ' + OC5."No." + '|' + OC5.Name + '|' + Format(OC5.Keep) + '|' + Format(OC5."TRS F11", 0, 9) + '|' + Format(OC5."TRS F12", 0, 9) + '|' + Format(OC5."TRS F13", 0, 9) + '|' + Format(OC5."TRS F14", 0, 9) + '|' + Format(OC5."TRS F15", 0, 9) + '|' + Format(OC5."TRS F16", 0, 9));
                end;
            2:
                begin
                    OC250.Init();
                    if Arg = 1 then
                        OC250."No." := 'K1';
                    if Seed then begin
                    OC250."TRS F11" := 'S250';
                    OC250."TRS F12" := 'S250';
                    OC250."TRS F13" := 'S250';
                    OC250."TRS F14" := 'S250';
                    OC250."TRS F15" := 'S250';
                    OC250."TRS F16" := 'S250';
                    end;
                    Ok := TryOwnOC250(OC250, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(OC250.IsTemporary()) + ' ' + OC250."No." + '|' + OC250.Name + '|' + Format(OC250.Keep) + '|' + Format(OC250."TRS F11", 0, 9) + '|' + Format(OC250."TRS F12", 0, 9) + '|' + Format(OC250."TRS F13", 0, 9) + '|' + Format(OC250."TRS F14", 0, 9) + '|' + Format(OC250."TRS F15", 0, 9) + '|' + Format(OC250."TRS F16", 0, 9));
                end;
            3:
                begin
                    OT5.Init();
                    if Arg = 1 then
                        OT5."No." := 'K1';
                    if Seed then begin
                    OT5."TRS F11" := 'T5';
                    OT5."TRS F12" := 'T5';
                    OT5."TRS F13" := 'T5';
                    OT5."TRS F14" := 'T5';
                    OT5."TRS F15" := 'T5';
                    OT5."TRS F16" := 'T5';
                    end;
                    Ok := TryOwnOT5(OT5, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(OT5.IsTemporary()) + ' ' + OT5."No." + '|' + OT5.Name + '|' + Format(OT5.Keep) + '|' + Format(OT5."TRS F11", 0, 9) + '|' + Format(OT5."TRS F12", 0, 9) + '|' + Format(OT5."TRS F13", 0, 9) + '|' + Format(OT5."TRS F14", 0, 9) + '|' + Format(OT5."TRS F15", 0, 9) + '|' + Format(OT5."TRS F16", 0, 9));
                end;
            4:
                begin
                    OT2048.Init();
                    if Arg = 1 then
                        OT2048."No." := 'K1';
                    if Seed then begin
                    OT2048."TRS F11" := 'T2048';
                    OT2048."TRS F12" := 'T2048';
                    OT2048."TRS F13" := 'T2048';
                    OT2048."TRS F14" := 'T2048';
                    OT2048."TRS F15" := 'T2048';
                    OT2048."TRS F16" := 'T2048';
                    end;
                    Ok := TryOwnOT2048(OT2048, S, Arg);
                    if not Ok then
                        Err := GetLastErrorCode();
                    exit('err=' + Err + ' ' + 'tmp=' + Format(OT2048.IsTemporary()) + ' ' + OT2048."No." + '|' + OT2048.Name + '|' + Format(OT2048.Keep) + '|' + Format(OT2048."TRS F11", 0, 9) + '|' + Format(OT2048."TRS F12", 0, 9) + '|' + Format(OT2048."TRS F13", 0, 9) + '|' + Format(OT2048."TRS F14", 0, 9) + '|' + Format(OT2048."TRS F15", 0, 9) + '|' + Format(OT2048."TRS F16", 0, 9));
                end;
        end;
    end;

    // The stored target of the kind with the key No, after the OnInsert route.
    local procedure OwnKindStored(Kind: Integer; No: Code[20]): Text
    var
        OC5: Record "REC TRS Own Code5";
        OC250: Record "REC TRS Own Code250";
        OT5: Record "REC TRS Own Text5";
        OT2048: Record "REC TRS Own Text2048";
    begin
        case Kind of
            1:
                begin
                    if not OC5.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(OC5.IsTemporary()) + ' ' + OC5."No." + '|' + OC5.Name + '|' + Format(OC5.Keep) + '|' + Format(OC5."TRS F11", 0, 9) + '|' + Format(OC5."TRS F12", 0, 9) + '|' + Format(OC5."TRS F13", 0, 9) + '|' + Format(OC5."TRS F14", 0, 9) + '|' + Format(OC5."TRS F15", 0, 9) + '|' + Format(OC5."TRS F16", 0, 9));
                end;
            2:
                begin
                    if not OC250.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(OC250.IsTemporary()) + ' ' + OC250."No." + '|' + OC250.Name + '|' + Format(OC250.Keep) + '|' + Format(OC250."TRS F11", 0, 9) + '|' + Format(OC250."TRS F12", 0, 9) + '|' + Format(OC250."TRS F13", 0, 9) + '|' + Format(OC250."TRS F14", 0, 9) + '|' + Format(OC250."TRS F15", 0, 9) + '|' + Format(OC250."TRS F16", 0, 9));
                end;
            3:
                begin
                    if not OT5.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(OT5.IsTemporary()) + ' ' + OT5."No." + '|' + OT5.Name + '|' + Format(OT5.Keep) + '|' + Format(OT5."TRS F11", 0, 9) + '|' + Format(OT5."TRS F12", 0, 9) + '|' + Format(OT5."TRS F13", 0, 9) + '|' + Format(OT5."TRS F14", 0, 9) + '|' + Format(OT5."TRS F15", 0, 9) + '|' + Format(OT5."TRS F16", 0, 9));
                end;
            4:
                begin
                    if not OT2048.Get(No) then
                        exit('no row');
                    exit('tmp=' + Format(OT2048.IsTemporary()) + ' ' + OT2048."No." + '|' + OT2048.Name + '|' + Format(OT2048.Keep) + '|' + Format(OT2048."TRS F11", 0, 9) + '|' + Format(OT2048."TRS F12", 0, 9) + '|' + Format(OT2048."TRS F13", 0, 9) + '|' + Format(OT2048."TRS F14", 0, 9) + '|' + Format(OT2048."TRS F15", 0, 9) + '|' + Format(OT2048."TRS F16", 0, 9));
                end;
        end;
    end;

    [Test]
    procedure Both_SourceStored_TargetStored_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceStored_TargetTemporary_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        TT."No." := 'X1';
        TT.Name := 'OLD';
        TT.Insert(false);
        TT.Get('X1');
        TT."TRS Prior No." := 'KEEP';
        RunMain('', TT, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceTemporary_TargetStored_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(ST);
        ST.Insert();
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=Yes stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceTemporary_TargetTemporary_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(ST);
        ST.Insert();
        TT."No." := 'X1';
        TT.Name := 'OLD';
        TT.Insert(false);
        TT.Get('X1');
        TT."TRS Prior No." := 'KEEP';
        RunMain('', TT, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=Yes stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_TrueTrue_TargetAfterInit_SourceAfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 2);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Arguments_False_TargetAfterInit_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        S.Name := 'Eve';
        S.Modify(false);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        RunMain('', T, S, 1);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No K1|Eve|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Source_Built()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValSource(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Expect('caller target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Source_AfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValSource(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Expect('caller target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Target_Built()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValTarget(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Expect('caller target', 'tmp=No ||0|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Target_AfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValTarget(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Expect('caller target', 'tmp=No ||0|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Both_Built()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(S);
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValBoth(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Expect('caller target', 'tmp=No ||0|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Both_AfterGet()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        T.Init();
        T."TRS Prior No." := 'KEEP';
        ByValBoth(T, S);
        Observer.Observe('caller target', SnapMain(T));
        SrcFacts(S);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Expect('caller target', 'tmp=No ||0|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_Procedure_SourceBuilt_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmFill(FS);
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        FrmPull(FT, FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_Procedure_SourceAfterGet_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FS.Get('C1');
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        FrmPull(FT, FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_OnInsert_SourceAfterGetInTrigger_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrameMode.SetAll(11, 1, 'C1');
        FT.Init();
        FT."No." := 'C1';
        FT."TRS Prior No." := 'KEEP';
        FrmTgtRun(FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|KEEP');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_OnModify_SourceAfterGetInTrigger_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrmStoreTgt();
        FrameMode.SetAll(12, 2, 'C1');
        FT.Get('C1');
        FT."TRS Prior No." := 'KEEP';
        FT.Name := 'Mod';
        FrmTgtRun(FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3|KEEP');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_OnValidate_SourceAfterGetInTrigger_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrameMode.SetAll(13, 3, 'C1');
        FT.Init();
        FT."No." := 'C1';
        FT."TRS Prior No." := 'KEEP';
        FrmTgtRun(FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('stored C1', 'no row');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnModify_Rec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(1, 1, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'MC1');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'Eve');
        Observer.Expect('source C9', 'no row');
        Observer.Expect('stored MC1', 'tmp=No MC1|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnModify_xRec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(2, 1, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'XC1');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'Eve');
        Observer.Expect('source C9', 'no row');
        Observer.Expect('stored XC1', 'tmp=No XC1|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnDelete_Rec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(3, 2, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'DC1');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'no row');
        Observer.Expect('source C9', 'no row');
        Observer.Expect('stored DC1', 'tmp=No DC1|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnRename_Rec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(4, 3, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'RC9');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'no row');
        Observer.Expect('source C9', 'Eve');
        Observer.Expect('stored RC9', 'tmp=No RC9|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnRename_xRec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(6, 3, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'QC1');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'no row');
        Observer.Expect('source C9', 'Eve');
        Observer.Expect('stored QC1', 'tmp=No QC1|Eve|3|');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_OnValidate_Rec()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrameMode.SetAll(5, 4, '');
        FrmStoreSrc();
        FS.Get('C1');
        FS.Name := 'Eve';
        FrmSrcRun(FS);
        ObserveStored(0, 'VC1');
        Observer.Expect('error', '');
        Observer.Expect('source C1', 'Adam');
        Observer.Expect('source C9', 'no row');
        Observer.Expect('stored VC1', 'tmp=No VC1|Zed|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_Fixed_Live_SourceBuilt_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        EnumFill(ES);
        EnumRun(1, ES);
        Observer.Expect('error', '');
        Observer.Expect('target', 'E1=1 E2=1 C1|Adam');
        Observer.Expect('source', 'E2=1');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_Fixed_Live_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        EnumStoreSrc();
        ES.Get('C1');
        ES.Name := 'Eve';
        ES.Modify(false);
        EnumRun(1, ES);
        Observer.Expect('error', '');
        Observer.Expect('target', 'E1=1 E2=1 C1|Eve');
        Observer.Expect('source', 'E2=1');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_Fixed_Removed_SourceBuilt_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        EnumFill(ES);
        EnumRun(2, ES);
        Observer.Expect('error', '');
        Observer.Expect('target', 'E2=1 C1|Adam');
        Observer.Expect('source', 'E2=1');
        Observer.Verify();
    end;

    [Test]
    procedure Enum_Fixed_Removed_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        EnumStoreSrc();
        ES.Get('C1');
        ES.Name := 'Eve';
        ES.Modify(false);
        EnumRun(2, ES);
        Observer.Expect('error', '');
        Observer.Expect('target', 'E2=1 C1|Eve');
        Observer.Expect('source', 'E2=1');
        Observer.Verify();
    end;

    [Test]
    procedure Own1_OC5_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnFill(OS);
        Observer.Observe('kind 1', OwnKindTF(1, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 1', 'err= tmp=No C1|Adam|3|S5|S5|S5|S5|S5|S5');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Own1_OC5_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnStoreSrc();
        OS.Get('C1');
        OS.Name := 'Eve';
        OS.Modify(false);
        Observer.Observe('kind 1', OwnKindTF(1, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 1', 'err= tmp=No C1|Eve|3|S5|S5|S5|S5|S5|S5');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Own1_OC5_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(0, 1, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(1, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own1_OC5_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(1, 1, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(1, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own2_OC250_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnFill(OS);
        Observer.Observe('kind 2', OwnKindTF(2, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 2', 'err= tmp=No C1|Adam|3|S250|S250|S250|S250|S250|S250');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Own2_OC250_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnStoreSrc();
        OS.Get('C1');
        OS.Name := 'Eve';
        OS.Modify(false);
        Observer.Observe('kind 2', OwnKindTF(2, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 2', 'err= tmp=No C1|Eve|3|S250|S250|S250|S250|S250|S250');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Own2_OC250_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(0, 2, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(2, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own2_OC250_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(1, 2, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(2, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own3_OT5_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnFill(OS);
        Observer.Observe('kind 3', OwnKindTF(3, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 3', 'err= tmp=No C1|Adam|3|T5|T5|T5|T5|T5|T5');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Own3_OT5_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnStoreSrc();
        OS.Get('C1');
        OS.Name := 'Eve';
        OS.Modify(false);
        Observer.Observe('kind 3', OwnKindTF(3, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 3', 'err= tmp=No C1|Eve|3|T5|T5|T5|T5|T5|T5');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Own3_OT5_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(0, 3, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(3, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own3_OT5_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(1, 3, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(3, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own4_OT2048_TargetAfterInit()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnFill(OS);
        Observer.Observe('kind 4', OwnKindTF(4, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 4', 'err= tmp=No C1|Adam|3|T2048|T2048|T2048|T2048|T2048|T2048');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Own4_OT2048_SourceAfterGetAndModify()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        OwnStoreSrc();
        OS.Get('C1');
        OS.Name := 'Eve';
        OS.Modify(false);
        Observer.Observe('kind 4', OwnKindTF(4, OS, true, 0));
        OwnSrcFacts(OS);
        Observer.Expect('kind 4', 'err= tmp=No C1|Eve|3|T2048|T2048|T2048|T2048|T2048|T2048');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Own4_OT2048_SourceInOnInsert()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(0, 4, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(4, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Own4_OT2048_SourceInOnInsertInline()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Mode.SetAll(1, 4, 0);
        OwnFill(OS);
        OwnChainInsert(OS);
        Observer.Observe('stored C1', OwnKindStored(4, 'C1'));
        Observer.Expect('insert error', '');
        Observer.Expect('stored C1', 'tmp=No C1|Adam|3||||||');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceStored_TargetStored_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        RunMain('', T, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|OLD');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_Modify_Codeunit_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmChain(7, false);
        Observer.Expect('insert error', '');
        Observer.Expect('stored after insert', 'tmp=No C1|Adam|3|');
        Observer.Expect('first modify error', '');
        Observer.Expect('stored after first modify', 'tmp=No C1|Eve|3|');
        Observer.Expect('second modify error', '');
        Observer.Expect('stored after second modify', 'tmp=No C1|Zed|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_Modify_Codeunit_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmChain(7, true);
        Observer.Expect('insert error', '');
        Observer.Expect('stored after insert', 'tmp=No C1|Adam|3|');
        Observer.Expect('first modify error', '');
        Observer.Expect('stored after first modify', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('second modify error', '');
        Observer.Expect('stored after second modify', 'tmp=No C1|Zed|3|KEEP');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_Modify_Inline_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmChain(8, false);
        Observer.Expect('insert error', '');
        Observer.Expect('stored after insert', 'tmp=No C1|Adam|3|');
        Observer.Expect('first modify error', '');
        Observer.Expect('stored after first modify', 'tmp=No C1|Eve|3|');
        Observer.Expect('second modify error', '');
        Observer.Expect('stored after second modify', 'tmp=No C1|Zed|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_Modify_Inline_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmChain(8, true);
        Observer.Expect('insert error', '');
        Observer.Expect('stored after insert', 'tmp=No C1|Adam|3|');
        Observer.Expect('first modify error', '');
        Observer.Expect('stored after first modify', 'tmp=No C1|Eve|3|KEEP');
        Observer.Expect('second modify error', '');
        Observer.Expect('stored after second modify', 'tmp=No C1|Zed|3|KEEP');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerModify_AfterInsert_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        RealSetup();
        RealCust(Cust, 'LTTRS5AU', 'LTTRS Adam5AU');
        RealInsert(Cust);
        RealModifyChain('LTTRS5AU', 'LTTRS Adam5AU', false, false);
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts after insert', '1');
        Observer.Expect('contact after insert', 'LTTRS Adam5AU||Company');
        Observer.Expect('relations of the customer', '1');
        Observer.Expect('relation points to the contact', 'Yes');
        Observer.Expect('log first modify', 'customer before modify name=LTTRS Adam5AU Eve xname=LTTRS Adam5AU Eve;customer after modify name=LTTRS Adam5AU Eve xname=LTTRS Adam5AU Eve;');
        Observer.Expect('contact city', '');
        Observer.Expect('customer after first modify', 'LTTRS Adam5AU Eve');
        Observer.Expect('contact after first modify', 'LTTRS Adam5AU||Company');
        Observer.Expect('log second modify', 'customer before modify name=LTTRS Adam5AU Zed xname=LTTRS Adam5AU Zed;customer after modify name=LTTRS Adam5AU Zed xname=LTTRS Adam5AU Zed;');
        Observer.Expect('customer after second modify', 'LTTRS Adam5AU Zed');
        Observer.Expect('contact after second modify', 'LTTRS Adam5AU||Company');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerModify_AfterInsert_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        RealSetup();
        RealCust(Cust, 'LTTRS5AS', 'LTTRS Adam5AS');
        RealInsert(Cust);
        RealModifyChain('LTTRS5AS', 'LTTRS Adam5AS', true, false);
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts after insert', '1');
        Observer.Expect('contact after insert', 'LTTRS Adam5AS||Company');
        Observer.Expect('relations of the customer', '1');
        Observer.Expect('relation points to the contact', 'Yes');
        Observer.Expect('contact seeded', 'LTTRS Adam5AS|KEEP|Company');
        Observer.Expect('log first modify', 'customer before modify name=LTTRS Adam5AS Eve xname=LTTRS Adam5AS Eve;customer after modify name=LTTRS Adam5AS Eve xname=LTTRS Adam5AS Eve;');
        Observer.Expect('contact city', '');
        Observer.Expect('customer after first modify', 'LTTRS Adam5AS Eve');
        Observer.Expect('contact after first modify', 'LTTRS Adam5AS|KEEP|Company');
        Observer.Expect('log second modify', 'customer before modify name=LTTRS Adam5AS Zed xname=LTTRS Adam5AS Zed;customer after modify name=LTTRS Adam5AS Zed xname=LTTRS Adam5AS Zed;');
        Observer.Expect('customer after second modify', 'LTTRS Adam5AS Zed');
        Observer.Expect('contact after second modify', 'LTTRS Adam5AS|KEEP|Company');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerModify_ContactNameBlank_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        RealSetup();
        RealCust(Cust, 'LTTRS5CU', 'LTTRS Adam5CU');
        RealInsert(Cust);
        RealModifyChain('LTTRS5CU', 'LTTRS Adam5CU', false, true);
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts after insert', '1');
        Observer.Expect('contact after insert', 'LTTRS Adam5CU||Company');
        Observer.Expect('relations of the customer', '1');
        Observer.Expect('relation points to the contact', 'Yes');
        Observer.Expect('log first modify', 'customer before modify name=LTTRS Adam5CU Eve xname=LTTRS Adam5CU Eve;before modify handled=No;after transfer name=LTTRS Adam5CU Eve prior= city=Berlin;after modify name=LTTRS Adam5CU Eve prior= old= city=Berlin;customer after modify name=LTTRS Adam5CU Eve xname=LTTRS Adam5CU Eve;');
        Observer.Expect('contact city', 'Berlin');
        Observer.Expect('customer after first modify', 'LTTRS Adam5CU Eve');
        Observer.Expect('contact after first modify', 'LTTRS Adam5CU Eve||Company');
        Observer.Expect('log second modify', 'customer before modify name=LTTRS Adam5CU Zed xname=LTTRS Adam5CU Zed;before modify handled=No;after transfer name=LTTRS Adam5CU Zed prior= city=Berlin;after modify name=LTTRS Adam5CU Zed prior= old= city=Berlin;customer after modify name=LTTRS Adam5CU Zed xname=LTTRS Adam5CU Zed;');
        Observer.Expect('customer after second modify', 'LTTRS Adam5CU Zed');
        Observer.Expect('contact after second modify', 'LTTRS Adam5CU Zed||Company');
        Observer.Verify();
    end;

    [Test]
    procedure Real_CustomerModify_ContactNameBlank_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        RealSetup();
        RealCust(Cust, 'LTTRS5CS', 'LTTRS Adam5CS');
        RealInsert(Cust);
        RealModifyChain('LTTRS5CS', 'LTTRS Adam5CS', true, true);
        Observer.Expect('insert error', 'not caught');
        Observer.Expect('contacts after insert', '1');
        Observer.Expect('contact after insert', 'LTTRS Adam5CS||Company');
        Observer.Expect('relations of the customer', '1');
        Observer.Expect('relation points to the contact', 'Yes');
        Observer.Expect('contact seeded', 'LTTRS Adam5CS|KEEP|Company');
        Observer.Expect('log first modify', 'customer before modify name=LTTRS Adam5CS Eve xname=LTTRS Adam5CS Eve;before modify handled=No;after transfer name=LTTRS Adam5CS Eve prior=KEEP city=Berlin;after modify name=LTTRS Adam5CS Eve prior=KEEP old= city=Berlin;customer after modify name=LTTRS Adam5CS Eve xname=LTTRS Adam5CS Eve;');
        Observer.Expect('contact city', 'Berlin');
        Observer.Expect('customer after first modify', 'LTTRS Adam5CS Eve');
        Observer.Expect('contact after first modify', 'LTTRS Adam5CS Eve|KEEP|Company');
        Observer.Expect('log second modify', 'customer before modify name=LTTRS Adam5CS Zed xname=LTTRS Adam5CS Zed;before modify handled=No;after transfer name=LTTRS Adam5CS Zed prior=KEEP city=Berlin;after modify name=LTTRS Adam5CS Zed prior=KEEP old= city=Berlin;customer after modify name=LTTRS Adam5CS Zed xname=LTTRS Adam5CS Zed;');
        Observer.Expect('customer after second modify', 'LTTRS Adam5CS Zed');
        Observer.Expect('contact after second modify', 'LTTRS Adam5CS Zed|KEEP|Company');
        Observer.Verify();
    end;

    [Test]
    procedure Page_AfterGetRecord_RecAsSource()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        FrameMode.SetAll(21, 1, '');
        PageRun();
        ObserveStored(0, 'GC1');
        Observer.Expect('page error', '');
        Observer.Expect('stored GC1', 'tmp=No GC1|Adam|3|');
        Observer.Verify();
    end;

    [Test]
    procedure Page_TestPageInvokedAction_RecAsSource()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        FrameMode.SetAll(22, 2, '');
        PageRun();
        ObserveStored(0, 'AC1');
        Observer.Expect('page error', '');
        Observer.Expect('stored AC1', 'tmp=No AC1|Adam|3|');
        Observer.Verify();
    end;

    // ---- Round 3, block A: Rec of a table procedure, of a codeunit with TableNo and of a page as the source or the target, and the unseeded runs of the mixed pairs

    local procedure FrmStoreTgtAt(No: Code[20]; Live: Code[20])
    var
        T: Record "REC TRS Frm Tgt";
    begin
        T."No." := No;
        T.Name := 'OLD';
        T."TRS Prior No." := Live;
        T.Insert(false);
    end;

    [TryFunction]
    local procedure TryPush(var S: Record "REC TRS Frm Src"; var T: Record "REC TRS Frm Tgt")
    begin
        S.PushTo(T);
    end;

    // The procedure of the source table (its Rec is the source): the error code, the target and the facts of the source.
    local procedure FrmPush(var S: Record "REC TRS Frm Src"; var T: Record "REC TRS Frm Tgt")
    var
        Ok: Boolean;
        Err: Text;
    begin
        Ok := TryPush(S, T);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        Observer.Observe('target', FrmSnap(T));
        FrmSrcFacts(S);
    end;

    // The codeunit with TableNo of the source table (its Rec is the source), started with Codeunit.Run(Id, Rec): the error code, the target the codeunit built, the facts of the source.
    local procedure RecSrcRun(var S: Record "REC TRS Frm Src")
    var
        Log: Codeunit "REC TRS Real Log";
        Ok: Boolean;
        Err: Text;
    begin
        Log.Take();
        Commit();
        Ok := Codeunit.Run(Codeunit::"REC TRS Rec Src Run", S);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        Observer.Observe('target', Log.Take());
        FrmSrcFacts(S);
    end;

    // The codeunit with TableNo of the target table (its Rec is the target), started with Codeunit.Run(Id, Rec): the error code, the caller's target afterwards, whether the source row is stored.
    local procedure RecTgtRun(var T: Record "REC TRS Frm Tgt"; KeyNo: Code[20])
    var
        FrameMode: Codeunit "REC TRS Frame Mode";
        Chk: Record "REC TRS Frm Src";
        Ok: Boolean;
        Err: Text;
    begin
        FrameMode.SetAll(32, 0, KeyNo);
        Commit();
        Ok := Codeunit.Run(Codeunit::"REC TRS Rec Tgt Run", T);
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('error', Err);
        Observer.Observe('target', FrmSnap(T));
        Observer.Observe('source', 'stored=' + Format(Chk.Get('C1')));
    end;

    // A card whose Rec is the target, in OnAfterGetRecord (frame 23) or in an action invoked by a TestPage (frame 24): the error code, the Rec the page held, the stored rows.
    local procedure PageTgtRun(Frame: Integer; KeyNo: Code[20])
    var
        FrameMode: Codeunit "REC TRS Frame Mode";
        Runner: Codeunit "REC TRS Tgt Page Runner";
        Log: Codeunit "REC TRS Real Log";
        Chk: Record "REC TRS Frm Tgt";
        Ok: Boolean;
        Err: Text;
    begin
        FrameMode.SetAll(Frame, 0, KeyNo);
        Log.Take();
        Commit();
        Ok := Runner.Run();
        if not Ok then
            Err := GetLastErrorCode();
        Observer.Observe('page error', Err);
        Observer.Observe('page rec', Log.Take());
        if Chk.Get('X1') then
            Observer.Observe('stored X1', FrmSnap(Chk))
        else
            Observer.Observe('stored X1', 'no row');
        Observer.Observe('stored C1', Format(Chk.Get('C1')));
    end;

    [Test]
    procedure SourceFrame_Procedure_SourceBuilt_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmFill(FS);
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        FrmPush(FS, FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_Procedure_SourceBuilt_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmFill(FS);
        FT.Init();
        FrmPush(FS, FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_Procedure_SourceAfterGet_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FS.Get('C1');
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        FrmPush(FS, FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_Procedure_SourceAfterGet_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FS.Get('C1');
        FT.Init();
        FrmPush(FS, FT);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_CodeunitTableNo_SourceBuilt_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmFill(FS);
        FrameMode.SetAll(31, 1, '');
        RecSrcRun(FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP;');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_CodeunitTableNo_SourceBuilt_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmFill(FS);
        FrameMode.SetAll(31, 0, '');
        RecSrcRun(FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|;');
        Observer.Expect('source', 'temporary=No stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_CodeunitTableNo_SourceAfterGet_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FS.Get('C1');
        FrameMode.SetAll(31, 1, '');
        RecSrcRun(FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP;');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SourceFrame_CodeunitTableNo_SourceAfterGet_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FS.Get('C1');
        FrameMode.SetAll(31, 0, '');
        RecSrcRun(FS);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|;');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_CodeunitTableNo_SourceBuilt_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        RecTgtRun(FT, '');
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_CodeunitTableNo_SourceBuilt_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FT.Init();
        RecTgtRun(FT, '');
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_CodeunitTableNo_SourceAfterGet_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FT.Init();
        FT."TRS Prior No." := 'KEEP';
        RecTgtRun(FT, 'C1');
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|KEEP');
        Observer.Expect('source', 'stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TargetFrame_CodeunitTableNo_SourceAfterGet_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FT.Init();
        RecTgtRun(FT, 'C1');
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|');
        Observer.Expect('source', 'stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Page_AfterGetRecord_RecAsTarget_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrmStoreTgtAt('X1', 'KEEP');
        PageTgtRun(23, 'C1');
        Observer.Expect('page error', '');
        Observer.Expect('page rec', 'tmp=No C1|Adam|3|KEEP;');
        Observer.Expect('stored X1', 'tmp=No X1|OLD|0|KEEP');
        Observer.Expect('stored C1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Page_AfterGetRecord_RecAsTarget_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrmStoreTgtAt('X1', '');
        PageTgtRun(23, 'C1');
        Observer.Expect('page error', '');
        Observer.Expect('page rec', 'tmp=No C1|Adam|3|;');
        Observer.Expect('stored X1', 'tmp=No X1|OLD|0|');
        Observer.Expect('stored C1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Page_InvokedAction_RecAsTarget_Seeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrmStoreTgtAt('X1', 'KEEP');
        PageTgtRun(24, 'C1');
        Observer.Expect('page error', '');
        Observer.Expect('page rec', 'tmp=No C1|Adam|3|KEEP;');
        Observer.Expect('stored X1', 'tmp=No X1|OLD|0|KEEP');
        Observer.Expect('stored C1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Page_InvokedAction_RecAsTarget_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        FrmStoreSrc();
        FrmStoreTgtAt('X1', '');
        PageTgtRun(24, 'C1');
        Observer.Expect('page error', '');
        Observer.Expect('page rec', 'tmp=No C1|Adam|3|;');
        Observer.Expect('stored X1', 'tmp=No X1|OLD|0|');
        Observer.Expect('stored C1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceStored_TargetTemporary_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        StoreSrc();
        S.Get('C1');
        TT."No." := 'X1';
        TT.Name := 'OLD';
        TT.Insert(false);
        TT.Get('X1');
        RunMain('', TT, S, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|');
        Observer.Expect('source', 'temporary=No stored=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceTemporary_TargetStored_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(ST);
        ST.Insert();
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        RunMain('', T, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=No C1|Adam|3|OLD');
        Observer.Expect('source', 'temporary=Yes stored=No');
        Observer.Verify();
    end;

    [Test]
    procedure Both_SourceTemporary_TargetTemporary_Unseeded()
    var
        S: Record "REC TRS Src";
        O: Record "REC TRS Src";
        ST: Record "REC TRS Src" temporary;
        T: Record "REC TRS Main Tgt";
        TT: Record "REC TRS Main Tgt" temporary;
        FS: Record "REC TRS Frm Src";
        FT: Record "REC TRS Frm Tgt";
        ES: Record "REC TRS Enum Src";
        OS: Record "REC TRS Own Src";
        Cust: Record Customer;
        FrameMode: Codeunit "REC TRS Frame Mode";
    begin
        Initialize();
        Initialize2();
        Fill(ST);
        ST.Insert();
        TT."No." := 'X1';
        TT.Name := 'OLD';
        TT.Insert(false);
        TT.Get('X1');
        RunMain('', TT, ST, 0);
        Observer.Expect('error', '');
        Observer.Expect('target', 'tmp=Yes C1|Adam|3|');
        Observer.Expect('source', 'temporary=Yes stored=No');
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

// local object: runners of round 2: they run one operation of the frame source, the frame target or the own source, or open the card, so that the test reads the error code
codeunit 65260 "REC TRS Frm Src Runner"
{
    TableNo = "REC TRS Frm Src";

    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
    begin
        case Mode.GetOp() of
            1:
                Rec.Modify(true);
            2:
                Rec.Delete(true);
            3:
                Rec.Rename('C9');
            4:
                Rec.Validate(Name, 'Zed');
            5:
                Rec.Insert(true);
        end;
    end;
}

codeunit 65261 "REC TRS Frm Tgt Runner"
{
    TableNo = "REC TRS Frm Tgt";

    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
    begin
        case Mode.GetOp() of
            1:
                Rec.Insert(true);
            2:
                Rec.Modify(true);
            3:
                Rec.Validate(Name, 'Zed');
        end;
    end;
}

codeunit 65262 "REC TRS Own Insert Runner"
{
    TableNo = "REC TRS Own Src";

    trigger OnRun()
    begin
        Rec.Insert(true);
    end;
}

codeunit 65263 "REC TRS Page Runner"
{
    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        P: TestPage "REC TRS Src Card";
    begin
        P.OpenEdit();
        if Mode.GetOp() = 2 then
            P.TransferNow.Invoke();
        P.Close();
    end;
}

// local object: records what the update of a contact from a customer does (bound by the cells of the real chain)
codeunit 65264 "REC TRS Real Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Lines;
        Lines := '';
        exit(R);
    end;
}

codeunit 65265 "REC TRS Real Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModifyCustomer(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "REC TRS Real Log";
    begin
        if RunTrigger then
            Log.Add('customer before modify name=' + Rec.Name + ' xname=' + xRec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyCustomer(var Rec: Record Customer; var xRec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "REC TRS Real Log";
    begin
        if RunTrigger then
            Log.Add('customer after modify name=' + Rec.Name + ' xname=' + xRec.Name);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CustCont-Update", 'OnBeforeOnModify', '', false, false)]
    local procedure OnBeforeOnModify(Customer: Record Customer; var ContactBusinessRelation: Record "Contact Business Relation"; var IsHandled: Boolean)
    var
        Log: Codeunit "REC TRS Real Log";
    begin
        Log.Add('before modify handled=' + Format(IsHandled));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CustCont-Update", 'OnAfterTransferFieldsFromCustToCont', '', false, false)]
    local procedure OnAfterTransfer(var Contact: Record Contact; Customer: Record Customer)
    var
        Log: Codeunit "REC TRS Real Log";
    begin
        Log.Add('after transfer name=' + Contact.Name + ' prior=' + Contact."TRS Prior No." + ' city=' + Contact.City);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CustCont-Update", 'OnAfterOnModify', '', false, false)]
    local procedure OnAfterOnModify(var Contact: Record Contact; var OldContact: Record Contact; var Customer: Record Customer)
    var
        Log: Codeunit "REC TRS Real Log";
    begin
        Log.Add('after modify name=' + Contact.Name + ' prior=' + Contact."TRS Prior No." + ' old=' + OldContact.Name + ' city=' + Contact.City);
    end;
}

// local object: round 3 block A: the codeunit with TableNo of the source table; its Rec is the source of TransferFields into a target it builds
codeunit 65280 "REC TRS Rec Src Run"
{
    TableNo = "REC TRS Frm Src";

    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Log: Codeunit "REC TRS Real Log";
        T: Record "REC TRS Frm Tgt";
    begin
        T.Init();
        if Mode.GetOp() = 1 then
            T."TRS Prior No." := 'KEEP';
        T.TransferFields(Rec);
        Log.Add('tmp=' + Format(T.IsTemporary()) + ' ' + T."No." + '|' + T.Name + '|' + Format(T.Keep) + '|' + T."TRS Prior No.");
    end;
}

// local object: round 3 block A: the codeunit with TableNo of the target table; its Rec is the target of TransferFields from a source it reads with Get or builds
codeunit 65281 "REC TRS Rec Tgt Run"
{
    TableNo = "REC TRS Frm Tgt";

    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Src: Record "REC TRS Frm Src";
    begin
        if Mode.GetKey() <> '' then
            Src.Get(Mode.GetKey())
        else begin
            Src."No." := 'C1';
            Src.Name := 'Adam';
            Src.Keep := 3;
        end;
        Rec.TransferFields(Src);
    end;
}

// local object: round 3 block A: opens the card of the frame target and invokes its action when the frame says so
codeunit 65282 "REC TRS Tgt Page Runner"
{
    trigger OnRun()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        P: TestPage "REC TRS Tgt Card";
    begin
        P.OpenEdit();
        if Mode.GetFrame() = 24 then
            P.TransferNow.Invoke();
        P.Close();
    end;
}

// local object: round 3 block A: a card whose Rec is the target of TransferFields from a stored source, in OnAfterGetRecord (frame 23) and in an action (frame 24)
page 65283 "REC TRS Tgt Card"
{
    PageType = Card;
    SourceTable = "REC TRS Frm Tgt";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Keep; Rec.Keep) { ApplicationArea = All; }
            field(Prior; Rec."TRS Prior No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TransferNow)
            {
                ApplicationArea = All;
                Caption = 'Transfer now';

                trigger OnAction()
                var
                    Mode: Codeunit "REC TRS Frame Mode";
                begin
                    if Mode.GetFrame() = 24 then
                        PullSource();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Mode: Codeunit "REC TRS Frame Mode";
    begin
        if Mode.GetFrame() = 23 then
            PullSource();
    end;

    local procedure PullSource()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Log: Codeunit "REC TRS Real Log";
        Src: Record "REC TRS Frm Src";
    begin
        Src.Get(Mode.GetKey());
        Rec.TransferFields(Src);
        Log.Add('tmp=' + Format(Rec.IsTemporary()) + ' ' + Rec."No." + '|' + Rec.Name + '|' + Format(Rec.Keep) + '|' + Rec."TRS Prior No.");
    end;
}
