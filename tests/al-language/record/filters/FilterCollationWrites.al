// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope. A stored row whose key is one spelling, written through a buffer that carries another spelling: Modify, Delete,
//   ModifyAll and DeleteAll, never read, read by Get or FindFirst, or read and then given the other spelling; single and second
//   key field, Text and Code, database and temporary records, RunTrigger true and false.
// Fixtures used: Probe Observer (codeunit 69160); own tables 99802-99805 and codeunit 99802 (FilterCollationWriteTables.al),
//   test codeunit 99803
// Probe: for al-runner pull request 12606. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it
//   on all versions.
// Pairs, stored/buffer: 1 Strasse/Straße, 2 Straße/Strasse, 3 Baek/Bæk, 4 Bæk/Baek, 5 a/A, 6 a/á.
// Operations: 1 Modify and 2 Delete without a read; 3 Modify and 4 Delete after Get by the buffer spelling; 5 ModifyAll and
//   6 DeleteAll filtered on it; 7 Modify and 8 Delete after FindFirst filtered on it; 9 Modify and 10 Delete after reading the
//   row, then assigning the buffer spelling to the key.
// Not measured: related table fields after a key spelling changes (Rename is in FilterCollationPairs.al), SystemId, a page or
//   RecordRef route, xRec as a page gives it, and Windows (BC 28.5 on Linux only).
// BC versions: 27, 28, 29
codeunit 99803 "Write Collation Pairs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Pairs(): List of [Text]
    begin
        exit('Strasse/Straße,Straße/Strasse,Baek/Bæk,Bæk/Baek,a/A,a/á'.Split(','));
    end;

    local procedure SeedText(var R: Record "FC WriteText"; S1: Text)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.K := 'Zulu';
        R.F := 7;
        R.Insert();
        R.K := CopyStr(S1, 1, 20);
        R.F := 1;
        R.Insert();
    end;

    local procedure TextCase(var R: Record "FC WriteText"; S1: Text; S2: Text; Op: Integer; Trg: Boolean): Text
    var
        Log: Codeunit "FC WriteLog";
        Ok: Boolean;
        Extra: Text;
        Buf: Text;
        Trace: Text;
        KeyText: Text;
        N: Integer;
        FV: Integer;
    begin
        SeedText(R, S1);
        Clear(R);
        Log.Reset();
        Ok := true;
        case Op of
            1, 2:
                begin
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 1 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            3, 4:
                if R.Get(CopyStr(S2, 1, 20)) then begin
                    Extra := ' g=' + R.K;
                    R.F := 2;
                    if Op = 3 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end else
                    Extra := ' noGet';
            9, 10:
                begin
                    R.SetRange(K, CopyStr(S1, 1, 20));
                    R.FindFirst();
                    R.SetRange(K);
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 9 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            5, 6:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if Op = 5 then
                        R.ModifyAll(F, 2, Trg)
                    else
                        R.DeleteAll(Trg);
                end;
            7, 8:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if R.FindFirst() then begin
                        Extra := ' g=' + R.K;
                        R.F := 2;
                        if Op = 7 then
                            Ok := R.Modify(Trg)
                        else
                            Ok := R.Delete(Trg);
                    end else
                        Extra := ' noFind';
                end;
        end;
        Buf := R.K;
        Trace := Log.Get();
        R.Reset();
        N := R.Count();
        if R.FindFirst() then begin
            KeyText := R.K;
            FV := R.F;
        end;
        if (Op in [1, 2]) and not Ok then begin
            SeedText(R, S1);
            Clear(R);
            R.K := CopyStr(S2, 1, 20);
            R.F := 2;
            asserterror
                if Op = 1 then
                    R.Modify(Trg)
                else
                    R.Delete(Trg);
            Extra += ' ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        end;
        exit(Format(Ok, 0, 9) + Extra + ' n=' + Format(N) + ' k=' + KeyText + ' f=' + Format(FV) + ' b=' + Buf + Trace);
    end;

    local procedure SeedCode(var R: Record "FC WriteCode"; S1: Text)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.K := 'Zulu';
        R.F := 7;
        R.Insert();
        R.K := CopyStr(S1, 1, 20);
        R.F := 1;
        R.Insert();
    end;

    local procedure CodeCase(var R: Record "FC WriteCode"; S1: Text; S2: Text; Op: Integer; Trg: Boolean): Text
    var
        Log: Codeunit "FC WriteLog";
        Ok: Boolean;
        Extra: Text;
        Buf: Text;
        Trace: Text;
        KeyText: Text;
        N: Integer;
        FV: Integer;
    begin
        SeedCode(R, S1);
        Clear(R);
        Log.Reset();
        Ok := true;
        case Op of
            1, 2:
                begin
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 1 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            3, 4:
                if R.Get(CopyStr(S2, 1, 20)) then begin
                    Extra := ' g=' + R.K;
                    R.F := 2;
                    if Op = 3 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end else
                    Extra := ' noGet';
            9, 10:
                begin
                    R.SetRange(K, CopyStr(S1, 1, 20));
                    R.FindFirst();
                    R.SetRange(K);
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 9 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            5, 6:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if Op = 5 then
                        R.ModifyAll(F, 2, Trg)
                    else
                        R.DeleteAll(Trg);
                end;
            7, 8:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if R.FindFirst() then begin
                        Extra := ' g=' + R.K;
                        R.F := 2;
                        if Op = 7 then
                            Ok := R.Modify(Trg)
                        else
                            Ok := R.Delete(Trg);
                    end else
                        Extra := ' noFind';
                end;
        end;
        Buf := R.K;
        Trace := Log.Get();
        R.Reset();
        N := R.Count();
        if R.FindFirst() then begin
            KeyText := R.K;
            FV := R.F;
        end;
        if (Op in [1, 2]) and not Ok then begin
            SeedCode(R, S1);
            Clear(R);
            R.K := CopyStr(S2, 1, 20);
            R.F := 2;
            asserterror
                if Op = 1 then
                    R.Modify(Trg)
                else
                    R.Delete(Trg);
            Extra += ' ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        end;
        exit(Format(Ok, 0, 9) + Extra + ' n=' + Format(N) + ' k=' + KeyText + ' f=' + Format(FV) + ' b=' + Buf + Trace);
    end;

    local procedure SeedTwoText(var R: Record "FC WriteTwo Text"; S1: Text)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.A := 1;
        R.K := 'Zulu';
        R.F := 7;
        R.Insert();
        R.K := CopyStr(S1, 1, 20);
        R.F := 1;
        R.Insert();
    end;

    local procedure TwoTextCase(var R: Record "FC WriteTwo Text"; S1: Text; S2: Text; Op: Integer; Trg: Boolean): Text
    var
        Log: Codeunit "FC WriteLog";
        Ok: Boolean;
        Extra: Text;
        Buf: Text;
        Trace: Text;
        KeyText: Text;
        N: Integer;
        FV: Integer;
    begin
        SeedTwoText(R, S1);
        Clear(R);
        Log.Reset();
        Ok := true;
        case Op of
            1, 2:
                begin
                    R.A := 1;
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 1 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            3, 4:
                if R.Get(1, CopyStr(S2, 1, 20)) then begin
                    Extra := ' g=' + R.K;
                    R.F := 2;
                    if Op = 3 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end else
                    Extra := ' noGet';
            9, 10:
                begin
                    R.SetRange(K, CopyStr(S1, 1, 20));
                    R.FindFirst();
                    R.SetRange(K);
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 9 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            5, 6:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if Op = 5 then
                        R.ModifyAll(F, 2, Trg)
                    else
                        R.DeleteAll(Trg);
                end;
            7, 8:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if R.FindFirst() then begin
                        Extra := ' g=' + R.K;
                        R.F := 2;
                        if Op = 7 then
                            Ok := R.Modify(Trg)
                        else
                            Ok := R.Delete(Trg);
                    end else
                        Extra := ' noFind';
                end;
        end;
        Buf := R.K;
        Trace := Log.Get();
        R.Reset();
        N := R.Count();
        if R.FindFirst() then begin
            KeyText := R.K;
            FV := R.F;
        end;
        if (Op in [1, 2]) and not Ok then begin
            SeedTwoText(R, S1);
            Clear(R);
            R.A := 1;
            R.K := CopyStr(S2, 1, 20);
            R.F := 2;
            asserterror
                if Op = 1 then
                    R.Modify(Trg)
                else
                    R.Delete(Trg);
            Extra += ' ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        end;
        exit(Format(Ok, 0, 9) + Extra + ' n=' + Format(N) + ' k=' + KeyText + ' f=' + Format(FV) + ' b=' + Buf + Trace);
    end;

    local procedure SeedTwoCode(var R: Record "FC WriteTwo Code"; S1: Text)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.A := 1;
        R.K := 'Zulu';
        R.F := 7;
        R.Insert();
        R.K := CopyStr(S1, 1, 20);
        R.F := 1;
        R.Insert();
    end;

    local procedure TwoCodeCase(var R: Record "FC WriteTwo Code"; S1: Text; S2: Text; Op: Integer; Trg: Boolean): Text
    var
        Log: Codeunit "FC WriteLog";
        Ok: Boolean;
        Extra: Text;
        Buf: Text;
        Trace: Text;
        KeyText: Text;
        N: Integer;
        FV: Integer;
    begin
        SeedTwoCode(R, S1);
        Clear(R);
        Log.Reset();
        Ok := true;
        case Op of
            1, 2:
                begin
                    R.A := 1;
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 1 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            3, 4:
                if R.Get(1, CopyStr(S2, 1, 20)) then begin
                    Extra := ' g=' + R.K;
                    R.F := 2;
                    if Op = 3 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end else
                    Extra := ' noGet';
            9, 10:
                begin
                    R.SetRange(K, CopyStr(S1, 1, 20));
                    R.FindFirst();
                    R.SetRange(K);
                    R.K := CopyStr(S2, 1, 20);
                    R.F := 2;
                    if Op = 9 then
                        Ok := R.Modify(Trg)
                    else
                        Ok := R.Delete(Trg);
                end;
            5, 6:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if Op = 5 then
                        R.ModifyAll(F, 2, Trg)
                    else
                        R.DeleteAll(Trg);
                end;
            7, 8:
                begin
                    R.SetRange(K, CopyStr(S2, 1, 20));
                    if R.FindFirst() then begin
                        Extra := ' g=' + R.K;
                        R.F := 2;
                        if Op = 7 then
                            Ok := R.Modify(Trg)
                        else
                            Ok := R.Delete(Trg);
                    end else
                        Extra := ' noFind';
                end;
        end;
        Buf := R.K;
        Trace := Log.Get();
        R.Reset();
        N := R.Count();
        if R.FindFirst() then begin
            KeyText := R.K;
            FV := R.F;
        end;
        if (Op in [1, 2]) and not Ok then begin
            SeedTwoCode(R, S1);
            Clear(R);
            R.A := 1;
            R.K := CopyStr(S2, 1, 20);
            R.F := 2;
            asserterror
                if Op = 1 then
                    R.Modify(Trg)
                else
                    R.Delete(Trg);
            Extra += ' ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        end;
        exit(Format(Ok, 0, 9) + Extra + ' n=' + Format(N) + ' k=' + KeyText + ' f=' + Format(FV) + ' b=' + Buf + Trace);
    end;

    local procedure TextAll(var R: Record "FC WriteText") Result: Text
    var
        Pair: Text;
        P: Integer;
        Op: Integer;
    begin
        foreach Pair in Pairs() do begin
            P += 1;
            for Op := 1 to 10 do
                Result += Format(P) + '.' + Format(Op) + 'T ' + TextCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, true) + '~' +
                    Format(P) + '.' + Format(Op) + 'F ' + TextCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, false) + '~';
        end;
    end;

    local procedure CodeAll(var R: Record "FC WriteCode") Result: Text
    var
        Pair: Text;
        P: Integer;
        Op: Integer;
    begin
        foreach Pair in Pairs() do begin
            P += 1;
            for Op := 1 to 10 do
                Result += Format(P) + '.' + Format(Op) + 'T ' + CodeCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, true) + '~' +
                    Format(P) + '.' + Format(Op) + 'F ' + CodeCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, false) + '~';
        end;
    end;

    local procedure TwoTextAll(var R: Record "FC WriteTwo Text") Result: Text
    var
        Pair: Text;
        P: Integer;
        Op: Integer;
    begin
        foreach Pair in Pairs() do begin
            P += 1;
            for Op := 1 to 10 do
                Result += Format(P) + '.' + Format(Op) + 'T ' + TwoTextCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, true) + '~' +
                    Format(P) + '.' + Format(Op) + 'F ' + TwoTextCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, false) + '~';
        end;
    end;

    local procedure TwoCodeAll(var R: Record "FC WriteTwo Code") Result: Text
    var
        Pair: Text;
        P: Integer;
        Op: Integer;
    begin
        foreach Pair in Pairs() do begin
            P += 1;
            for Op := 1 to 10 do
                Result += Format(P) + '.' + Format(Op) + 'T ' + TwoCodeCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, true) + '~' +
                    Format(P) + '.' + Format(Op) + 'F ' + TwoCodeCase(R, Pair.Split('/').Get(1), Pair.Split('/').Get(2), Op, false) + '~';
        end;
    end;

    // The loops above give a row 'P.OpT' (RunTrigger true) and a row 'P.OpF' (false) per pair P and operation. This keeps one row per
    // pair and operation and adds a 'noTrigger' row only where RunTrigger false gave more than the other row without its trigger log.
    local procedure Fold(Result: Text; NotFound: Text) Folded: Text
    var
        Parts: List of [Text];
        Row: Text;
        Other: Text;
        I: Integer;
    begin
        Parts := Result.Replace(NotFound, 'NF ').Split('~');
        I := 1;
        while I < Parts.Count() do begin
            Row := Parts.Get(I);
            Other := CopyStr(Parts.Get(I + 1), StrPos(Parts.Get(I + 1), ' ') + 1);
            Folded += CopyStr(Row, 1, StrPos(Row, ' ') - 2) + CopyStr(Row, StrPos(Row, ' ')) + '~';
            Row := CopyStr(Row, StrPos(Row, ' ') + 1);
            if StrPos(Row, ' [') > 0 then
                Row := CopyStr(Row, 1, StrPos(Row, ' [') - 1);
            if Row <> Other then
                Folded += 'noTrigger ' + Other + '~';
            I += 2;
        end;
    end;

    local procedure NotFoundText(TableName: Text; FirstKey: Text): Text
    begin
        exit('The ' + TableName + ' does not exist. Identification fields and values: ' + FirstKey);
    end;

    local procedure Line(P: Integer; Op: Integer; Row: Text): Text
    begin
        exit(Format(P) + '.' + Format(Op) + ' ' + Row + '~');
    end;

    // The stored spelling A and the buffer spelling B are one key. Kept is the stored spelling after a read, a change of the key
    // to B and Modify.
    local procedure OneKey(P: Integer; A: Text; B: Text; Kept: Text; Sibling: Text): Text
    begin
        exit(
            Line(P, 1, StrSubstNo('true n=2 k=%1 f=2 b=%1 [M %1>%1 2>2]', B)) +
            Line(P, 2, StrSubstNo('true n=1 k=%2 f=7 b=%1 [D %1>%1 2>2]', B, Sibling)) +
            Line(P, 3, StrSubstNo('true g=%1 n=2 k=%1 f=2 b=%1 [M %1>%1 2>2]', A)) +
            Line(P, 4, StrSubstNo('true g=%1 n=1 k=%2 f=7 b=%1 [D %1>%1 2>2]', A, Sibling)) +
            Line(P, 5, StrSubstNo('true n=2 k=%1 f=2 b= [M %1>%1 2>2]', A)) +
            Line(P, 6, StrSubstNo('true n=1 k=%2 f=7 b= [D %1>%1 1>1]', A, Sibling)) +
            Line(P, 7, StrSubstNo('true g=%1 n=2 k=%1 f=2 b=%1 [M %1>%1 2>2]', A)) +
            Line(P, 8, StrSubstNo('true g=%1 n=1 k=%2 f=7 b=%1 [D %1>%1 2>2]', A, Sibling)) +
            Line(P, 9, StrSubstNo('true n=2 k=%1 f=2 b=%2 [M %2>%2 2>2]', Kept, B)) +
            Line(P, 10, StrSubstNo('true n=1 k=%2 f=7 b=%1 [D %1>%1 2>2]', B, Sibling)));
    end;

    local procedure TwoKeys(P: Integer; A: Text; B: Text): Text
    begin
        exit(
            Line(P, 1, StrSubstNo('false DB:RecordNotFound: NF K=''%2'' n=2 k=%1 f=1 b=%2 [M %2>%2 2>2]', A, B)) +
            Line(P, 2, StrSubstNo('false DB:RecordNotFound: NF K=''%2'' n=2 k=%1 f=1 b=%2 [D %2>%2 2>2]', A, B)) +
            Line(P, 3, StrSubstNo('true noGet n=2 k=%1 f=1 b=', A)) +
            Line(P, 4, StrSubstNo('true noGet n=2 k=%1 f=1 b=', A)) +
            Line(P, 5, StrSubstNo('true n=2 k=%1 f=1 b=', A)) +
            Line(P, 6, StrSubstNo('true n=2 k=%1 f=1 b=', A)) +
            Line(P, 7, StrSubstNo('true noFind n=2 k=%1 f=1 b=', A)) +
            Line(P, 8, StrSubstNo('true noFind n=2 k=%1 f=1 b=', A)) +
            Line(P, 9, StrSubstNo('false n=2 k=%1 f=1 b=%2 [M %2>%2 2>2]', A, B)) +
            Line(P, 10, StrSubstNo('false n=2 k=%1 f=1 b=%2 [D %2>%2 2>2]', A, B)));
    end;

    local procedure TextExpected(Temporary: Boolean): Text
    var
        Kept: List of [Text];
    begin
        if Temporary then
            Kept := 'Straße,Strasse,Bæk,Baek'.Split(',')
        else
            Kept := 'Strasse,Straße,Baek,Bæk'.Split(',');
        exit(
            OneKey(1, 'Strasse', 'Straße', Kept.Get(1), 'Zulu') + OneKey(2, 'Straße', 'Strasse', Kept.Get(2), 'Zulu') +
            OneKey(3, 'Baek', 'Bæk', Kept.Get(3), 'Zulu') + OneKey(4, 'Bæk', 'Baek', Kept.Get(4), 'Zulu') +
            TwoKeys(5, 'a', 'A') + TwoKeys(6, 'a', 'á'));
    end;

    local procedure CodeExpected(Temporary: Boolean): Text
    var
        Kept: List of [Text];
    begin
        if Temporary then
            Kept := 'BÆK,BAEK'.Split(',')
        else
            Kept := 'BAEK,BÆK'.Split(',');
        exit(
            TwoKeys(1, 'STRASSE', 'STRAßE') + TwoKeys(2, 'STRAßE', 'STRASSE') +
            OneKey(3, 'BAEK', 'BÆK', Kept.Get(1), 'ZULU') + OneKey(4, 'BÆK', 'BAEK', Kept.Get(2), 'ZULU') +
            OneKey(5, 'A', 'A', 'A', 'ZULU') + TwoKeys(6, 'A', 'Á'));
    end;

    local procedure Check(Observed: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Observed);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure TextKeyWrites()
    var
        R: Record "FC WriteText";
    begin
        Check(Fold(TextAll(R), NotFoundText(R.TableCaption(), '')), TextExpected(false));
    end;

    [Test]
    procedure TemporaryTextKeyWrites()
    var
        R: Record "FC WriteText" temporary;
    begin
        Check(Fold(TextAll(R), NotFoundText(R.TableCaption(), '')), TextExpected(true));
    end;

    [Test]
    procedure CodeKeyWrites()
    var
        R: Record "FC WriteCode";
    begin
        Check(Fold(CodeAll(R), NotFoundText(R.TableCaption(), '')), CodeExpected(false));
    end;

    [Test]
    procedure TemporaryCodeKeyWrites()
    var
        R: Record "FC WriteCode" temporary;
    begin
        Check(Fold(CodeAll(R), NotFoundText(R.TableCaption(), '')), CodeExpected(true));
    end;

    [Test]
    procedure TextSecondKeyFieldWrites()
    var
        R: Record "FC WriteTwo Text";
    begin
        Check(Fold(TwoTextAll(R), NotFoundText(R.TableCaption(), 'A=''1'',')), TextExpected(false));
    end;

    [Test]
    procedure TemporaryTextSecondKeyFieldWrites()
    var
        R: Record "FC WriteTwo Text" temporary;
    begin
        Check(Fold(TwoTextAll(R), NotFoundText(R.TableCaption(), 'A=''1'',')), TextExpected(true));
    end;

    [Test]
    procedure CodeSecondKeyFieldWrites()
    var
        R: Record "FC WriteTwo Code";
    begin
        Check(Fold(TwoCodeAll(R), NotFoundText(R.TableCaption(), 'A=''1'',')), CodeExpected(false));
    end;

    [Test]
    procedure TemporaryCodeSecondKeyFieldWrites()
    var
        R: Record "FC WriteTwo Code" temporary;
    begin
        Check(Fold(TwoCodeAll(R), NotFoundText(R.TableCaption(), 'A=''1'',')), CodeExpected(true));
    end;
}
