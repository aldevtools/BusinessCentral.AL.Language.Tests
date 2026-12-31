// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope. Which variable of several plain Inserts can still keep the stored spelling of an equal key in a later Modify.
// Fixtures used: own tables 99812 to 99816, page 99813, codeunits 99812 (tests) and 99813 to 99815 (subscriber, run targets),
//   all local to this file group.
// Probe: for al-runner pull request 12606. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it
//   on all versions.
// Pairs, stored/assigned: 1 Straße/Strasse, 2 'AB'/'AB '.
// A cell is two letters for the row and then the variable after Modify with the assigned spelling: k = stored, n = assigned.
//   A digit after it says whether Database.LastUsedRowVersion changed during the step.
// Rule measured: a send gives the row version to the variable of the last queued plain Insert only. The fifth queued row sends
//   the queue, and so do the steps marked kn below.
// ModifyAll and DeleteAll: an installed app that turns a database trigger on for the table (GetDatabaseTableTriggerSetup, for
//   example Tests-TestLibraries or Data Archive) switches BC from one SQL statement to row by row. "FC SendSub" has such a
//   subscriber in this file group and "FC SendRow" has none; both paths give the same result here.
// Not measured: AutoIncrement and Media tables, List and Worksheet second saves, and Windows (BC 28.5 on Linux only).
// BC versions: 27, 28, 29
codeunit 99812 "Write Collation Sends"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        StoredKey: Text;
        AssignedKey: Text;

    local procedure Pair(P: Integer)
    begin
        if P = 1 then begin
            StoredKey := 'Straße';
            AssignedKey := 'Strasse';
        end else begin
            StoredKey := 'AB';
            AssignedKey := 'AB ';
        end;
    end;

    local procedure Code1(T: Text): Text
    begin
        if T = StoredKey then
            exit('k');
        if T = AssignedKey then
            exit('n');
        exit('?' + T);
    end;

    local procedure Changed(Before: BigInteger): Text
    begin
        if Database.LastUsedRowVersion() <> Before then
            exit('1');
        exit('0');
    end;

    local procedure Clean()
    var
        Row: Record "FC SendRow";
        Other: Record "FC SendOther";
        Sub: Record "FC SendSub";
        Stamp: Record "FC SendStamp";
        Trg: Record "FC SendTrg";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Sub.DeleteAll();
        Stamp.DeleteAll();
        Trg.DeleteAll();
    end;

    local procedure Check(Observed: Text; Expected: Text)
    begin
        if Observed <> Expected then
            Error('Expected <%1>, observed <%2>', Expected, Observed);
    end;

    // ---- one step after one plain Insert ----
    [TryFunction]
    local procedure TryRead(var Row: Record "FC SendRow")
    begin
        Row.FindFirst();
    end;

    [TryFunction]
    local procedure TryNothing()
    begin
    end;

    [TryFunction]
    local procedure TryFieldError(var Row: Record "FC SendRow")
    begin
        Row.FieldError(K);
    end;

    local procedure Step(Name: Text; var W: Record "FC SendRow"; var Prepared: Record "FC SendRow"; Id: Guid)
    var
        N: Integer;
    begin
        case Name of
            'next':
                N := W.Next();
            'prev':
                N := W.Next(-1);
            'findlt':
                if W.Find('<') then;
            'findgt':
                if W.Find('>') then;
            'findeq':
                if W.Find('=') then;
            'findmin':
                if W.Find('-') then;
            'findmax':
                if W.Find('+') then;
            'findfirst':
                if W.FindFirst() then;
            'findlast':
                if W.FindLast() then;
            'findset':
                if W.FindSet() then;
            'get':
                if W.Get(StoredKey) then;
            'getmiss':
                if W.Get('NOPE') then;
            'getsysid':
                if W.GetBySystemId(Id) then;
            'isempty':
                if W.IsEmpty() then;
            'count':
                N := W.Count();
            'countapprox':
                N := W.CountApprox();
            'calcfields':
                W.CalcFields(Cnt);
            'calcfieldsother':
                W.CalcFields(CntO);
            'calcsums':
                W.CalcSums(G);
            'autocalcset':
                W.SetAutoCalcFields(Cnt);
            'autocalcget':
                begin
                    W.SetAutoCalcFields(Cnt);
                    if W.Get('zzlast') then;
                end;
            'locktable':
                W.LockTable();
            'readiso':
                W.ReadIsolation := IsolationLevel::UpdLock;
            'selectlatest':
                SelectLatestVersion();
            'validate':
                W.Validate(G, 5);
            'testfield':
                W.TestField(K);
            'relation':
                W.Validate(Rel, 'zzlast');
            'relationother':
                W.Validate(RelO, 'other');
            'fielderror':
                if TryFieldError(W) then;
            'commit':
                Commit();
            'rename':
                Prepared.Rename('zzlast2');
            'delete':
                Prepared.Delete();
            'modifyother':
                begin
                    Prepared.G := 3;
                    Prepared.Modify();
                end;
            'runempty':
                Codeunit.Run(Codeunit::"FC SendEmpty");
            'runreader':
                Codeunit.Run(Codeunit::"FC SendReader");
            'tryread':
                if TryRead(W) then;
            'trynothing':
                if TryNothing() then;
        end;
    end;

    local procedure StepCell(P: Integer; Name: Text): Text
    var
        V: Record "FC SendRow";
        C: Record "FC SendRow";
        W: Record "FC SendRow";
        Seed: Record "FC SendRow";
        Prepared: Record "FC SendRow";
        Q: Record "FC SendRow";
        Other: Record "FC SendOther";
        Id: Guid;
        Lur: BigInteger;
        Flag: Text;
    begin
        Pair(P);
        Clean();
        Other.K := 'other';
        if not Other.Insert() then
            Error('seed');
        Seed.K := '0first';
        if not Seed.Insert() then
            Error('seed');
        Id := Seed.SystemId;
        Clear(Seed);
        Seed.K := 'zzlast';
        if not Seed.Insert() then
            Error('seed');
        Prepared.Get('zzlast');

        V.K := CopyStr(StoredKey, 1, 20);
        V.F := 1;
        V.Insert();
        Lur := Database.LastUsedRowVersion();
        if Name <> 'norestore' then
            C := V;
        W.K := '0first';
        Step(Name, W, Prepared, Id);
        Flag := Changed(Lur);
        if Name <> 'norestore' then
            V := C;
        V.K := CopyStr(AssignedKey, 1, 20);
        V.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(V.K) + Flag);
    end;

    local procedure Sends(Name: Text)
    begin
        Check(StepCell(1, Name) + ' ' + StepCell(2, Name), 'kn1 kn1');
    end;

    local procedure DoesNotSend(Name: Text)
    begin
        Check(StepCell(1, Name) + ' ' + StepCell(2, Name), 'nn0 nn0');
    end;

    [Test]
    procedure NoStepDoesNotSend()
    begin
        DoesNotSend('none');
    end;

    [Test]
    procedure NoStepWithoutRestoreDoesNotSend()
    begin
        DoesNotSend('norestore');
    end;

    [Test]
    procedure NextSends()
    begin
        Sends('next');
    end;

    [Test]
    procedure NextBackSends()
    begin
        Sends('prev');
    end;

    [Test]
    procedure FindLessSends()
    begin
        Sends('findlt');
    end;

    [Test]
    procedure FindGreaterSends()
    begin
        Sends('findgt');
    end;

    [Test]
    procedure FindEqualSends()
    begin
        Sends('findeq');
    end;

    [Test]
    procedure FindMinusSends()
    begin
        Sends('findmin');
    end;

    [Test]
    procedure FindPlusSends()
    begin
        Sends('findmax');
    end;

    [Test]
    procedure FindFirstSends()
    begin
        Sends('findfirst');
    end;

    [Test]
    procedure FindLastSends()
    begin
        Sends('findlast');
    end;

    [Test]
    procedure FindSetSends()
    begin
        Sends('findset');
    end;

    [Test]
    procedure GetOfTheInsertedRowSends()
    begin
        Sends('get');
    end;

    [Test]
    procedure GetOfAMissingRowSends()
    begin
        Sends('getmiss');
    end;

    [Test]
    procedure GetBySystemIdSends()
    begin
        Sends('getsysid');
    end;

    [Test]
    procedure IsEmptySends()
    begin
        Sends('isempty');
    end;

    [Test]
    procedure CountSends()
    begin
        Sends('count');
    end;

    [Test]
    procedure CountApproxSends()
    begin
        Sends('countapprox');
    end;

    [Test]
    procedure CalcFieldsOnTheSameTableSends()
    begin
        Sends('calcfields');
    end;

    [Test]
    procedure CalcFieldsOnAnotherTableDoesNotSend()
    begin
        DoesNotSend('calcfieldsother');
    end;

    [Test]
    procedure CalcSumsSends()
    begin
        Sends('calcsums');
    end;

    [Test]
    procedure SetAutoCalcFieldsDoesNotSend()
    begin
        DoesNotSend('autocalcset');
    end;

    [Test]
    procedure GetWithAutoCalcFieldsSends()
    begin
        Sends('autocalcget');
    end;

    [Test]
    procedure LockTableDoesNotSend()
    begin
        DoesNotSend('locktable');
    end;

    [Test]
    procedure ReadIsolationDoesNotSend()
    begin
        DoesNotSend('readiso');
    end;

    [Test]
    procedure SelectLatestVersionDoesNotSend()
    begin
        DoesNotSend('selectlatest');
    end;

    [Test]
    procedure ValidateDoesNotSend()
    begin
        DoesNotSend('validate');
    end;

    [Test]
    procedure TestFieldDoesNotSend()
    begin
        DoesNotSend('testfield');
    end;

    [Test]
    procedure ValidateOfARelationOnTheSameTableDoesNotSend()
    begin
        DoesNotSend('relation');
    end;

    [Test]
    procedure ValidateOfARelationOnAnotherTableDoesNotSend()
    begin
        DoesNotSend('relationother');
    end;

    [Test]
    procedure CaughtFieldErrorDoesNotSend()
    begin
        DoesNotSend('fielderror');
    end;

    [Test]
    procedure CommitSends()
    begin
        Sends('commit');
    end;

    [Test]
    procedure RenameOfAnotherRowSends()
    begin
        Sends('rename');
    end;

    [Test]
    procedure DeleteOfAnotherRowSends()
    begin
        Sends('delete');
    end;

    [Test]
    procedure ModifyOfAnotherRowSends()
    begin
        Sends('modifyother');
    end;

    [Test]
    procedure RunOfAnEmptyCodeunitDoesNotSend()
    begin
        DoesNotSend('runempty');
    end;

    [Test]
    procedure RunOfAReadingCodeunitSends()
    begin
        Sends('runreader');
    end;

    [Test]
    procedure TryFunctionThatReadsSends()
    begin
        Sends('tryread');
    end;

    [Test]
    procedure EmptyTryFunctionDoesNotSend()
    begin
        DoesNotSend('trynothing');
    end;

    // ---- several queued rows ----
    local procedure KeyOf(I: Integer; Target: Integer): Text[20]
    begin
        if I = Target then
            exit(CopyStr(StoredKey, 1, 20));
        exit(CopyStr('F' + Format(100 + I), 1, 20));
    end;

    local procedure BatchCell(N: Integer; Target: Integer; Name: Text): Text
    var
        R: array[9] of Record "FC SendRow";
        W: Record "FC SendRow";
        Prepared: Record "FC SendRow";
        Q: Record "FC SendRow";
        I: Integer;
        Dummy: Integer;
    begin
        Clean();
        W.K := '0first';
        W.F := 500;
        if not W.Insert() then
            Error('seed');
        Clear(W);
        W.K := 'zzlast';
        W.F := 501;
        if not W.Insert() then
            Error('seed');
        if Name in ['none', 'count', 'findfirst', 'next', 'commit', 'modifyall', 'rename', 'getcached', 'getcachedlatest', 'getcachedlock'] then
            Prepared.Get('zzlast');
        for I := 1 to N do begin
            R[I].K := KeyOf(I, Target);
            if I = Target then
                R[I].F := 1
            else
                R[I].F := 100 + I;
            R[I].Insert();
        end;
        Clear(W);
        case Name of
            'count':
                Dummy := W.Count();
            'findfirst':
                if W.FindFirst() then;
            'next':
                begin
                    W.K := '0first';
                    Dummy := W.Next();
                end;
            'commit':
                Commit();
            'modifyall':
                begin
                    W.SetRange(F, 999);
                    W.ModifyAll(F, 7);
                end;
            'rename':
                Prepared.Rename('zzlast2');
            'getunread', 'getcached':
                if W.Get('zzlast') then;
            'getmiss':
                if W.Get('NOPE') then;
            'getown':
                if W.Get(R[1].K) then;
            'getcachedlatest':
                begin
                    SelectLatestVersion();
                    if W.Get('zzlast') then;
                end;
            'getcachedlock':
                begin
                    W.LockTable();
                    if W.Get('zzlast') then;
                end;
        end;
        R[Target].K := CopyStr(AssignedKey, 1, 20);
        R[Target].Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(R[Target].K));
    end;

    // one group per number of queued rows, one cell per modified row
    local procedure Batches(P: Integer; Sizes: List of [Integer]; Name: Text) Result: Text
    var
        N: Integer;
        T: Integer;
    begin
        Pair(P);
        foreach N in Sizes do begin
            Result += '|';
            for T := 1 to N do begin
                if T > 1 then
                    Result += ' ';
                Result += BatchCell(N, T, Name);
            end;
        end;
    end;

    local procedure AllSizes() Sizes: List of [Integer]
    begin
        Sizes.Add(2);
        Sizes.Add(3);
        Sizes.Add(4);
        Sizes.Add(6);
        Sizes.Add(7);
        Sizes.Add(9);
    end;

    local procedure LastRowKeeps(Name: Text)
    var
        Expected: Text;
    begin
        Expected := '|nn kn|nn nn kn|nn nn nn kn|nn nn nn nn kn kn|nn nn nn nn kn nn kn|nn nn nn nn kn nn nn nn kn';
        Check(Batches(1, AllSizes(), Name), Expected);
        Check(Batches(2, AllSizes(), Name), Expected);
    end;

    local procedure OnlyTheFifthKeeps(Name: Text)
    var
        Expected: Text;
    begin
        Expected := '|nn nn|nn nn nn|nn nn nn nn|nn nn nn nn kn nn|nn nn nn nn kn nn nn|nn nn nn nn kn nn nn nn nn';
        Check(Batches(1, AllSizes(), Name), Expected);
        Check(Batches(2, AllSizes(), Name), Expected);
    end;

    [Test]
    procedure QueuedRowsWithoutAStepOnlyTheFifthKeeps()
    begin
        OnlyTheFifthKeeps('none');
    end;

    [Test]
    procedure CountSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('count');
    end;

    [Test]
    procedure FindFirstSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('findfirst');
    end;

    [Test]
    procedure NextSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('next');
    end;

    [Test]
    procedure CommitSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('commit');
    end;

    [Test]
    procedure ModifyAllOverNoRowSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('modifyall');
    end;

    [Test]
    procedure RenameOfAnotherRowSendsAndOnlyTheLastRowKeeps()
    begin
        LastRowKeeps('rename');
    end;

    [Test]
    procedure GetOfARowReadBeforeTheInsertsDoesNotSend()
    begin
        OnlyTheFifthKeeps('getcached');
    end;

    local procedure SmallSizes() Sizes: List of [Integer]
    begin
        Sizes.Add(1);
        Sizes.Add(2);
        Sizes.Add(3);
    end;

    local procedure SmallBatches(Name: Text; Expected: Text)
    begin
        Check(Batches(1, SmallSizes(), Name), Expected);
        Check(Batches(2, SmallSizes(), Name), Expected);
    end;

    [Test]
    procedure GetOfARowNeverReadSends()
    begin
        SmallBatches('getunread', '|kn|nn kn|nn nn kn');
    end;

    [Test]
    procedure GetOfAMissingKeySendsAQueue()
    begin
        SmallBatches('getmiss', '|kn|nn kn|nn nn kn');
    end;

    [Test]
    procedure GetOfTheFirstQueuedRowSends()
    begin
        SmallBatches('getown', '|kn|nn kn|nn nn kn');
    end;

    [Test]
    procedure GetOfAReadRowAfterSelectLatestVersionSends()
    begin
        SmallBatches('getcachedlatest', '|kn|nn kn|nn nn kn');
    end;

    [Test]
    procedure GetOfAReadRowAfterLockTableDoesNotSend()
    begin
        SmallBatches('getcachedlock', '|nn|nn nn|nn nn nn');
    end;

    // ---- the queue is per table and RecordRef inserts count ----
    // a = plain Insert on the table, b = on another table, r = RecordRef Insert on the table. Result: cell of the first row,
    // then one digit per insert: whether LastUsedRowVersion changed.
    local procedure PatternCell(P: Integer; Pattern: Text): Text
    var
        V: Record "FC SendRow";
        First: Record "FC SendRow";
        Q: Record "FC SendRow";
        Other: Record "FC SendOther";
        Ref: RecordRef;
        Lur: BigInteger;
        Flags: Text;
        I: Integer;
    begin
        Pair(P);
        Clean();
        Lur := Database.LastUsedRowVersion();
        for I := 1 to StrLen(Pattern) do begin
            case CopyStr(Pattern, I, 1) of
                'a':
                    begin
                        Clear(V);
                        if I = 1 then begin
                            V.K := CopyStr(StoredKey, 1, 20);
                            V.F := 1;
                        end else
                            V.K := CopyStr('F' + Format(100 + I), 1, 20);
                        V.Insert();
                        if I = 1 then
                            First := V;
                    end;
                'b':
                    begin
                        Clear(Other);
                        Other.K := CopyStr('O' + Format(100 + I), 1, 20);
                        Other.Insert();
                    end;
                'r':
                    begin
                        Ref.Open(Database::"FC SendRow");
                        Ref.Field(1).Value := 'R' + Format(100 + I);
                        Ref.Insert();
                        Ref.Close();
                    end;
            end;
            Flags += Changed(Lur);
            Lur := Database.LastUsedRowVersion();
        end;
        First.K := CopyStr(AssignedKey, 1, 20);
        First.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(First.K) + '/' + Flags);
    end;

    [Test]
    procedure InsertsIntoAnotherTableDoNotFillTheQueue()
    begin
        Check(PatternCell(1, 'aaaab') + ' ' + PatternCell(2, 'aaaab'), 'nn/00000 nn/00000');
    end;

    [Test]
    procedure RecordRefInsertsFillTheSameQueue()
    begin
        Check(PatternCell(1, 'arrrr') + ' ' + PatternCell(2, 'arrrr'), 'nn/00001 nn/00001');
    end;

    // ---- a table with OnInsert and a table with an SQLTimestamp field: 1 and 3 queued rows ----
    local procedure TrgCell(N: Integer; Target: Integer; Name: Text): Text
    var
        R: array[3] of Record "FC SendTrg";
        W: Record "FC SendTrg";
        Prepared: Record "FC SendTrg";
        Q: Record "FC SendTrg";
        I: Integer;
        Dummy: Integer;
    begin
        Clean();
        W.K := '0first';
        W.F := 500;
        if not W.Insert() then
            Error('seed');
        Clear(W);
        W.K := 'zzlast';
        W.F := 501;
        if not W.Insert() then
            Error('seed');
        Prepared.Get('zzlast');
        for I := 1 to N do begin
            R[I].K := KeyOf(I, Target);
            if I = Target then
                R[I].F := 1
            else
                R[I].F := 100 + I;
            R[I].Insert();
        end;
        Clear(W);
        case Name of
            'count':
                Dummy := W.Count();
            'findfirst':
                if W.FindFirst() then;
            'next':
                begin
                    W.K := '0first';
                    Dummy := W.Next();
                end;
            'getcached':
                if W.Get('zzlast') then;
            'commit':
                Commit();
            'modifyall':
                begin
                    W.SetRange(F, 999);
                    W.ModifyAll(F, 7);
                end;
            'rename':
                Prepared.Rename('zzlast2');
        end;
        R[Target].K := CopyStr(AssignedKey, 1, 20);
        R[Target].Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(R[Target].K));
    end;

    local procedure StampCell(N: Integer; Target: Integer; Name: Text): Text
    var
        R: array[3] of Record "FC SendStamp";
        W: Record "FC SendStamp";
        Prepared: Record "FC SendStamp";
        Q: Record "FC SendStamp";
        I: Integer;
        Dummy: Integer;
    begin
        Clean();
        W.K := '0first';
        W.F := 500;
        if not W.Insert() then
            Error('seed');
        Clear(W);
        W.K := 'zzlast';
        W.F := 501;
        if not W.Insert() then
            Error('seed');
        Prepared.Get('zzlast');
        for I := 1 to N do begin
            R[I].K := KeyOf(I, Target);
            if I = Target then
                R[I].F := 1
            else
                R[I].F := 100 + I;
            R[I].Insert();
        end;
        Clear(W);
        case Name of
            'count':
                Dummy := W.Count();
            'findfirst':
                if W.FindFirst() then;
            'next':
                begin
                    W.K := '0first';
                    Dummy := W.Next();
                end;
            'getcached':
                if W.Get('zzlast') then;
            'commit':
                Commit();
            'modifyall':
                begin
                    W.SetRange(F, 999);
                    W.ModifyAll(F, 7);
                end;
            'rename':
                Prepared.Rename('zzlast2');
        end;
        R[Target].K := CopyStr(AssignedKey, 1, 20);
        R[Target].Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(R[Target].K));
    end;

    local procedure OtherTable(P: Integer; Stamp: Boolean) Result: Text
    var
        Name: Text;
        T: Integer;
    begin
        Pair(P);
        foreach Name in 'none,getcached,count,findfirst,next,commit,modifyall,rename'.Split(',') do begin
            Result += '|';
            if Stamp then
                Result += StampCell(1, 1, Name)
            else
                Result += TrgCell(1, 1, Name);
            for T := 1 to 3 do
                if Stamp then
                    Result += ' ' + StampCell(3, T, Name)
                else
                    Result += ' ' + TrgCell(3, T, Name);
        end;
    end;

    local procedure OtherTableExpected(): Text
    begin
        exit('|nn nn nn nn|nn nn nn nn|kn nn nn kn|kn nn nn kn|kn nn nn kn|kn nn nn kn|kn nn nn kn|kn nn nn kn');
    end;

    [Test]
    procedure TableWithOnInsertQueuesAndSendsTheSameWay()
    begin
        Check(OtherTable(1, false), OtherTableExpected());
        Check(OtherTable(2, false), OtherTableExpected());
    end;

    [Test]
    procedure TableWithSqlTimestampQueuesAndSendsTheSameWay()
    begin
        Check(OtherTable(1, true), OtherTableExpected());
        Check(OtherTable(2, true), OtherTableExpected());
    end;

    // ---- ModifyAll and DeleteAll over no row and over another row, on both paths ----
    local procedure BulkCell(P: Integer; Op: Text): Text
    var
        V: Record "FC SendRow";
        C: Record "FC SendRow";
        W: Record "FC SendRow";
        Seed: Record "FC SendRow";
        Q: Record "FC SendRow";
        Lur: BigInteger;
        Flag: Text;
    begin
        Pair(P);
        Clean();
        Seed.K := 'zzlast';
        Seed.F := 2;
        if not Seed.Insert() then
            Error('seed');
        V.K := CopyStr(StoredKey, 1, 20);
        V.F := 1;
        V.Insert();
        Lur := Database.LastUsedRowVersion();
        C := V;
        if Op in ['modifynone', 'deletenone'] then
            W.SetRange(F, 999)
        else
            W.SetRange(F, 2);
        if Op in ['modifynone', 'modifyother'] then
            W.ModifyAll(G, 7)
        else
            W.DeleteAll();
        Flag := Changed(Lur);
        V := C;
        V.K := CopyStr(AssignedKey, 1, 20);
        V.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(V.K) + Flag);
    end;

    local procedure SubscribedCell(P: Integer; Op: Text): Text
    var
        V: Record "FC SendSub";
        C: Record "FC SendSub";
        W: Record "FC SendSub";
        Seed: Record "FC SendSub";
        Q: Record "FC SendSub";
        Lur: BigInteger;
        Flag: Text;
    begin
        Pair(P);
        Clean();
        Seed.K := 'zzlast';
        Seed.F := 2;
        if not Seed.Insert() then
            Error('seed');
        V.K := CopyStr(StoredKey, 1, 20);
        V.F := 1;
        V.Insert();
        Lur := Database.LastUsedRowVersion();
        C := V;
        if Op in ['modifynone', 'deletenone'] then
            W.SetRange(F, 999)
        else
            W.SetRange(F, 2);
        if Op in ['modifynone', 'modifyother'] then
            W.ModifyAll(G, 7)
        else
            W.DeleteAll();
        Flag := Changed(Lur);
        V := C;
        V.K := CopyStr(AssignedKey, 1, 20);
        V.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(V.K) + Flag);
    end;

    local procedure Bulk(Op: Text)
    begin
        Check(BulkCell(1, Op) + ' ' + BulkCell(2, Op), 'kn1 kn1');
        Check(SubscribedCell(1, Op) + ' ' + SubscribedCell(2, Op), 'kn1 kn1');
    end;

    [Test]
    procedure ModifyAllOverNoRowSends()
    begin
        Bulk('modifynone');
    end;

    [Test]
    procedure ModifyAllOverAnotherRowSends()
    begin
        Bulk('modifyother');
    end;

    [Test]
    procedure DeleteAllOverNoRowSends()
    begin
        Bulk('deletenone');
    end;

    [Test]
    procedure DeleteAllOverAnotherRowSends()
    begin
        Bulk('deleteother');
    end;

    // ---- a row read into a variable, through a temporary record and back ----
    local procedure TempRow(P: Integer; How: Text): Text
    var
        V: Record "FC SendRow";
        T: Record "FC SendRow" temporary;
        W: Record "FC SendRow";
        Q: Record "FC SendRow";
    begin
        Pair(P);
        Clean();
        V.K := CopyStr(StoredKey, 1, 20);
        V.F := 1;
        if not V.Insert() then
            Error('seed');
        Clear(V);
        V.Get(StoredKey);
        if How = 'direct' then
            W := V
        else begin
            T := V;
            T.Insert();
            Clear(T);
            if How = 'findfirst' then
                T.FindFirst()
            else
                T.Get(StoredKey);
            W := T;
        end;
        case How of
            'latest':
                SelectLatestVersion();
            'commit':
                Commit();
            'reread':
                if Q.Get(StoredKey) then;
        end;
        W.K := CopyStr(AssignedKey, 1, 20);
        W.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(W.K));
    end;

    local procedure TempStamp(P: Integer; How: Text): Text
    var
        V: Record "FC SendStamp";
        T: Record "FC SendStamp" temporary;
        W: Record "FC SendStamp";
        Q: Record "FC SendStamp";
    begin
        Pair(P);
        Clean();
        V.K := CopyStr(StoredKey, 1, 20);
        V.F := 1;
        if not V.Insert() then
            Error('seed');
        Clear(V);
        V.Get(StoredKey);
        if How = 'direct' then
            W := V
        else begin
            T := V;
            T.Insert();
            Clear(T);
            if How = 'findfirst' then
                T.FindFirst()
            else
                T.Get(StoredKey);
            W := T;
        end;
        case How of
            'latest':
                SelectLatestVersion();
            'commit':
                Commit();
            'reread':
                if Q.Get(StoredKey) then;
        end;
        W.K := CopyStr(AssignedKey, 1, 20);
        W.Modify();
        Q.SetRange(F, 1);
        Q.FindFirst();
        exit(Code1(Q.K) + Code1(W.K));
    end;

    local procedure RoundTrip(How: Text)
    begin
        Check(TempStamp(1, How) + ' ' + TempStamp(2, How), 'kn kn');
        Check(TempRow(1, How) + ' ' + TempRow(2, How), 'kn kn');
    end;

    [Test]
    procedure DirectCopyKeepsTheStoredKey()
    begin
        RoundTrip('direct');
    end;

    [Test]
    procedure TemporaryGetRoundTripKeepsTheStoredKey()
    begin
        RoundTrip('get');
    end;

    [Test]
    procedure TemporaryFindFirstRoundTripKeepsTheStoredKey()
    begin
        RoundTrip('findfirst');
    end;

    [Test]
    procedure TemporaryRoundTripThenSelectLatestVersionKeepsTheStoredKey()
    begin
        RoundTrip('latest');
    end;

    [Test]
    procedure TemporaryRoundTripThenCommitKeepsTheStoredKey()
    begin
        RoundTrip('commit');
    end;

    [Test]
    procedure TemporaryRoundTripThenRereadKeepsTheStoredKey()
    begin
        RoundTrip('reread');
    end;

    // ---- a page that saves a respelled key, then saves again ----
    local procedure PageCell(P: Integer; ViaValidate: Boolean; Follow: Text) Result: Text
    var
        Row: Record "FC SendRow";
        Card: TestPage "FC SendCard";
        Id: Guid;
    begin
        Pair(P);
        Clean();
        Row.K := CopyStr(StoredKey, 1, 20);
        Row.F := 1;
        if not Row.Insert() then
            Error('seed');
        Id := Row.SystemId;
        Commit();
        Card.OpenEdit();
        Card.GoToKey(CopyStr(StoredKey, 1, 20));
        Card.Choose.SetValue(P);
        if ViaValidate then
            Card.Save.SetValue(1)
        else
            Card.SaveAction.Invoke();
        Result := Code1(Card.K.Value);
        case Follow of
            'save2':
                Card.SaveAgain.Invoke();
            'modify':
                Card.ModifyRow.Invoke();
            'setvalue':
                Card.G.SetValue(5);
        end;
        Card.Close();
        Row.GetBySystemId(Id);
        Result := Code1(Row.K) + Result;
    end;

    local procedure PageCells(Follow: Text)
    begin
        Check(PageCell(1, false, Follow) + ' ' + PageCell(2, false, Follow), 'kn kn');
        Check(PageCell(1, true, Follow) + ' ' + PageCell(2, true, Follow), 'kn kn');
    end;

    [Test]
    procedure PageSaveKeepsTheStoredKey()
    begin
        PageCells('close');
    end;

    [Test]
    procedure PageSecondSaveKeepsTheStoredKey()
    begin
        PageCells('save2');
    end;

    [Test]
    procedure ModifyAfterAPageSaveKeepsTheStoredKey()
    begin
        PageCells('modify');
    end;

    [Test]
    procedure EditAfterAPageSaveKeepsTheStoredKey()
    begin
        PageCells('setvalue');
    end;
}
