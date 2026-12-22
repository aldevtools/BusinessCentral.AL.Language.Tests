// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Probe: what ends the "saved" state of the Blob of a record variable (Y49BlobCompareSaves.al measures what starts it).
// Object ids: table 92947, tableextension 92947, codeunit 92947. Fixtures used: Probe Observer (codeunit 69160).
//
// Row 2 holds the Blobs 'wxyz' and row 3 holds 'abc'. A record variable A saved 'abc' into row 20 by Insert. After one step
// each of the three Blobs (plain, Compressed = false, table extension) of A or of the step's target C is compared through
// RecordRef.Field(n).Value with '=' against row 2 read with Get, and against row 3 read with Get and CalcFields. 'TT' is a
// value that still stands for its stored row (equal to any unread one), 'FT' a value compared by its bytes.

table 92947 "LT Y49 Blob Move Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Bin; Blob) { }
        field(4; BinU; Blob) { Compressed = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 92947 "LT Y49 Blob Move Row Ext" extends "LT Y49 Blob Move Row"
{
    fields
    {
        field(92947; BinE; Blob) { }
    }
}

codeunit 92947 "LT Y49 Blob Save Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Global: Record "LT Y49 Blob Move Row";

    local procedure Write(var Row: Record "LT Y49 Blob Move Row"; Content: Text)
    var
        O1: OutStream;
        O2: OutStream;
        O3: OutStream;
    begin
        Row.Bin.CreateOutStream(O1);
        O1.WriteText(Content);
        Row.BinU.CreateOutStream(O2);
        O2.WriteText(Content);
        Row.BinE.CreateOutStream(O3);
        O3.WriteText(Content);
    end;

    local procedure NewRow(var Row: Record "LT Y49 Blob Move Row"; Id: Integer; Content: Text)
    begin
        Row.Init();
        Row.Id := Id;
        Write(Row, Content);
        Row.Insert();
    end;

    local procedure Save(var A: Record "LT Y49 Blob Move Row")
    var
        Row: Record "LT Y49 Blob Move Row";
    begin
        Row.DeleteAll();
        NewRow(Row, 2, 'wxyz');
        NewRow(Row, 3, 'abc');
        Commit();
        Clear(A);
        NewRow(A, 20, 'abc');
    end;

    local procedure Got(var A: Record "LT Y49 Blob Move Row"): Text
    var
        U: Record "LT Y49 Blob Move Row";
        L: Record "LT Y49 Blob Move Row";
        RA: RecordRef;
        RU: RecordRef;
        RL: RecordRef;
        Res: Text;
        No: Integer;
        Nos: List of [Integer];
    begin
        U.Get(2);
        L.Get(3);
        L.CalcFields(Bin, BinU, BinE);
        RA.GetTable(A);
        RU.GetTable(U);
        RL.GetTable(L);
        Nos.Add(2);
        Nos.Add(4);
        Nos.Add(92947);
        foreach No in Nos do
            Res += Letter(RA.Field(No).Value = RU.Field(No).Value) + Letter(RA.Field(No).Value = RL.Field(No).Value) + '.';
        exit(Res);
    end;

    local procedure Letter(Equal: Boolean): Text
    begin
        if Equal then
            exit('T');
        exit('F');
    end;

    local procedure ByValue(A: Record "LT Y49 Blob Move Row"): Text
    begin
        exit(Got(A));
    end;

    local procedure Pair(var A: Record "LT Y49 Blob Move Row"; var C: Record "LT Y49 Blob Move Row"): Text
    var
        RA: RecordRef;
        RC: RecordRef;
    begin
        RA.GetTable(A);
        RC.GetTable(C);
        exit(Letter(RA.Field(2).Value = RC.Field(2).Value) + Letter(RA.Field(4).Value = RC.Field(4).Value) +
            Letter(RA.Field(92947).Value = RC.Field(92947).Value));
    end;

    local procedure TempGot(var T: Record "LT Y49 Blob Move Row" temporary): Text
    var
        U: Record "LT Y49 Blob Move Row";
        L: Record "LT Y49 Blob Move Row";
        RT: RecordRef;
        RU: RecordRef;
        RL: RecordRef;
        Res: Text;
        No: Integer;
        Nos: List of [Integer];
    begin
        U.Get(2);
        L.Get(3);
        L.CalcFields(Bin, BinU, BinE);
        RT.GetTable(T);
        RU.GetTable(U);
        RL.GetTable(L);
        Nos.Add(2);
        Nos.Add(4);
        Nos.Add(92947);
        foreach No in Nos do
            Res += Letter(RT.Field(No).Value = RU.Field(No).Value) + Letter(RT.Field(No).Value = RL.Field(No).Value) + '.';
        exit(Res);
    end;

    // CLAIM: a write of the value into a field of another record ends the state for the target only.
    [Test]
    procedure Blob_WrittenIntoAnotherRecord_ComparesItsBytes_SourceKeepsItsState()
    var
        A: Record "LT Y49 Blob Move Row";
        C: Record "LT Y49 Blob Move Row";
        RA: RecordRef;
        RC: RecordRef;
        V: Variant;
    begin
        Save(A);
        Clear(C);
        C.TransferFields(A);
        Observer.Observe('transferfields C', Got(C));
        Observer.Observe('transferfields A', Got(A));
        Save(A);
        Clear(C);
        C.TransferFields(A, true);
        Observer.Observe('transferfields-flag C', Got(C));
        Observer.Observe('transferfields-flag A', Got(A));
        Save(A);
        Clear(C);
        C.TransferFields(A, true);
        Write(A, 'zzzz');
        Observer.Observe('transferfields-then-source-written', Got(C));
        Save(A);
        Clear(C);
        C.Bin := A.Bin;
        C.BinU := A.BinU;
        C.BinE := A.BinE;
        Observer.Observe('field-assignment C', Got(C));
        Observer.Observe('field-assignment A', Got(A));
        Save(A);
        Clear(C);
        C.Validate(Bin, A.Bin);
        C.Validate(BinU, A.BinU);
        C.Validate(BinE, A.BinE);
        Observer.Observe('record-validate C', Got(C));
        Observer.Observe('record-validate A', Got(A));
        Save(A);
        Clear(C);
        Commit();
        C.Validate(Bin, A.Bin);
        C.Validate(BinU, A.BinU);
        C.Validate(BinE, A.BinE);
        Observer.Observe('record-validate-after-commit', Got(C));
        Save(A);
        Clear(C);
        Save(Global);
        C.Validate(Bin, Global.Bin);
        C.Validate(BinU, Global.BinU);
        C.Validate(BinE, Global.BinE);
        Observer.Observe('record-validate-global', Got(C));
        Save(A);
        Clear(C);
        RA.GetTable(A);
        RC.GetTable(C);
        RC.Field(2).Value := RA.Field(2).Value;
        RC.Field(4).Value := RA.Field(4).Value;
        RC.Field(92947).Value := RA.Field(92947).Value;
        RC.SetTable(C);
        Observer.Observe('fieldref-value C', Got(C));
        Observer.Observe('fieldref-value A', Got(A));
        Save(A);
        Clear(C);
        RA.GetTable(A);
        RC.GetTable(C);
        RC.Field(2).Validate(RA.Field(2).Value);
        RC.Field(4).Validate(RA.Field(4).Value);
        RC.Field(92947).Validate(RA.Field(92947).Value);
        RC.SetTable(C);
        Observer.Observe('fieldref-validate C', Got(C));
        Observer.Observe('fieldref-validate A', Got(A));
        Observer.Expect('transferfields C', 'FT.FT.FT.');
        Observer.Expect('transferfields A', 'TT.TT.TT.');
        Observer.Expect('transferfields-flag C', 'FT.FT.FT.');
        Observer.Expect('transferfields-flag A', 'TT.TT.TT.');
        Observer.Expect('transferfields-then-source-written', 'FT.FT.FT.');
        Observer.Expect('field-assignment C', 'FT.FT.FT.');
        Observer.Expect('field-assignment A', 'TT.TT.TT.');
        Observer.Expect('record-validate C', 'FT.FT.FT.');
        Observer.Expect('record-validate A', 'TT.TT.TT.');
        Observer.Expect('record-validate-after-commit', 'FT.FT.FT.');
        Observer.Expect('record-validate-global', 'FT.FT.FT.');
        Observer.Expect('fieldref-value C', 'FT.FT.FT.');
        Observer.Expect('fieldref-value A', 'TT.TT.TT.');
        Observer.Expect('fieldref-validate C', 'FT.FT.FT.');
        Observer.Expect('fieldref-validate A', 'TT.TT.TT.');
        Observer.Verify();
    end;

    // CLAIM: a write of the field's own value ends the state, a Validate without a value keeps it.
    [Test]
    procedure Blob_WrittenIntoItsOwnField_EndsTheState_ValidateWithoutValueDoesNot()
    var
        A: Record "LT Y49 Blob Move Row";
        C: Record "LT Y49 Blob Move Row";
        RA: RecordRef;
        RC: RecordRef;
        V: Variant;
    begin
        Save(A);
        Clear(C);
        A.Bin := A.Bin;
        A.BinU := A.BinU;
        A.BinE := A.BinE;
        Observer.Observe('own-assignment', Got(A));
        Save(A);
        Clear(C);
        A.Validate(Bin, A.Bin);
        A.Validate(BinU, A.BinU);
        A.Validate(BinE, A.BinE);
        Observer.Observe('own-record-validate', Got(A));
        Save(A);
        Clear(C);
        RA.GetTable(A);
        RA.Field(2).Value := RA.Field(2).Value;
        RA.Field(4).Value := RA.Field(4).Value;
        RA.Field(92947).Value := RA.Field(92947).Value;
        RA.SetTable(A);
        Observer.Observe('own-fieldref-value', Got(A));
        Save(A);
        Clear(C);
        RA.GetTable(A);
        RA.Field(2).Validate(RA.Field(2).Value);
        RA.Field(4).Validate(RA.Field(4).Value);
        RA.Field(92947).Validate(RA.Field(92947).Value);
        RA.SetTable(A);
        Observer.Observe('own-fieldref-validate', Got(A));
        Save(A);
        Clear(C);
        A.Validate(Bin);
        A.Validate(BinU);
        A.Validate(BinE);
        Observer.Observe('record-validate-without-value', Got(A));
        Save(A);
        Clear(C);
        RA.GetTable(A);
        RA.Field(2).Validate();
        RA.Field(4).Validate();
        RA.Field(92947).Validate();
        RA.SetTable(A);
        Observer.Observe('fieldref-validate-without-value', Got(A));
        Observer.Expect('own-assignment', 'FT.FT.FT.');
        Observer.Expect('own-record-validate', 'FT.FT.FT.');
        Observer.Expect('own-fieldref-value', 'FT.FT.FT.');
        Observer.Expect('own-fieldref-validate', 'FT.FT.FT.');
        Observer.Expect('record-validate-without-value', 'TT.TT.TT.');
        Observer.Expect('fieldref-validate-without-value', 'TT.TT.TT.');
        Observer.Verify();
    end;

    // CLAIM: moving the whole record, Delete, a rollback and a failed save keep the state.
    [Test]
    procedure Blob_RecordMovedDeletedOrRolledBack_KeepsTheState()
    var
        A: Record "LT Y49 Blob Move Row";
        C: Record "LT Y49 Blob Move Row";
        RA: RecordRef;
        RC: RecordRef;
        V: Variant;
    begin
        Save(A);
        Clear(C);
        Observer.Observe('by-value', ByValue(A));
        Save(A);
        Clear(C);
        Observer.Observe('by-var', Got(A));
        Save(A);
        Clear(C);
        C.Copy(A);
        Observer.Observe('record-copy', Got(C));
        Save(A);
        Clear(C);
        V := A;
        C := V;
        Observer.Observe('variant', Got(C));
        Save(A);
        Clear(C);
        C := A;
        Observer.Observe('record-assignment', Got(C));
        Save(A);
        Clear(C);
        A.Delete();
        Observer.Observe('delete', Got(A));
        Save(A);
        Clear(C);
        C.SetRange(Id, 20);
        C.DeleteAll();
        Observer.Observe('deleteall', Got(A));
        Save(A);
        Clear(C);
        asserterror Error('x');
        Observer.Observe('rollback', Got(A));
        Save(A);
        Clear(C);
        if A.Insert() then
            Error('inserted');
        Observer.Observe('failed-insert', Got(A));
        Save(A);
        Clear(C);
        C.Get(20);
        C.Delete();
        if A.Modify() then
            Error('modified');
        Observer.Observe('failed-modify', Got(A));
        Observer.Expect('by-value', 'TT.TT.TT.');
        Observer.Expect('by-var', 'TT.TT.TT.');
        Observer.Expect('record-copy', 'TT.TT.TT.');
        Observer.Expect('variant', 'TT.TT.TT.');
        Observer.Expect('record-assignment', 'TT.TT.TT.');
        Observer.Expect('delete', 'TT.TT.TT.');
        Observer.Expect('deleteall', 'TT.TT.TT.');
        Observer.Expect('rollback', 'TT.TT.TT.');
        Observer.Expect('failed-insert', 'TT.TT.TT.');
        Observer.Expect('failed-modify', 'TT.TT.TT.');
        Observer.Verify();
    end;

    // CLAIM: two Blobs their variables saved are equal exactly when their bytes are.
    [Test]
    procedure Blob_TwoSavedValues_CompareTheirBytes()
    var
        A: Record "LT Y49 Blob Move Row";
        C: Record "LT Y49 Blob Move Row";
    begin
        Save(A);
        NewRow(C, 21, 'abc');
        Observer.Observe('same bytes', Pair(A, C));
        Save(A);
        NewRow(C, 21, 'xyz');
        Observer.Observe('other bytes', Pair(A, C));
        Observer.Expect('same bytes', 'TTT');
        Observer.Expect('other bytes', 'FFF');
        Observer.Verify();
    end;

    // CLAIM: temporary records end and keep the state as database records do.
    [Test]
    procedure Blob_TemporarySaved_WriteEndsAndDeleteKeeps()
    var
        A: Record "LT Y49 Blob Move Row" temporary;
        C: Record "LT Y49 Blob Move Row" temporary;
        Row: Record "LT Y49 Blob Move Row";
    begin
        Save(Row);
        A.Id := 20;
        Write(Row, 'abc');
        A.Bin := Row.Bin;
        A.BinU := Row.BinU;
        A.BinE := Row.BinE;
        A.Insert();
        C.Bin := A.Bin;
        C.BinU := A.BinU;
        C.BinE := A.BinE;
        Observer.Observe('assignment target', TempGot(C));
        Observer.Observe('assignment source', TempGot(A));
        A.Delete();
        Observer.Observe('delete', TempGot(A));
        Observer.Expect('assignment target', 'FT.FT.FT.');
        Observer.Expect('assignment source', 'TT.TT.TT.');
        Observer.Expect('delete', 'TT.TT.TT.');
        Observer.Verify();
    end;

    // Two record variables that hold one Blob value. Three letters for field Bin of one variable: equal to row 2 ('wxyz') read
    // with Get, to row 3 ('abc') read with Get, and to row 3 read with CalcFields. 'TTT' is a saved value, 'FFT' a loaded one.
    local procedure Got3(var R: Record "LT Y49 Blob Move Row"): Text
    var
        U: Record "LT Y49 Blob Move Row";
        S: Record "LT Y49 Blob Move Row";
        L: Record "LT Y49 Blob Move Row";
        RR: RecordRef;
        RU: RecordRef;
        RS: RecordRef;
        RL: RecordRef;
    begin
        U.Get(2);
        S.Get(3);
        L.Get(3);
        L.CalcFields(Bin);
        RR.GetTable(R);
        RU.GetTable(U);
        RS.GetTable(S);
        RL.GetTable(L);
        exit(Letter(RR.Field(2).Value = RU.Field(2).Value) + Letter(RR.Field(2).Value = RS.Field(2).Value) +
            Letter(RR.Field(2).Value = RL.Field(2).Value));
    end;

    // A is row 1 ('abc') read with Get and CalcFields and never saved, or row 20 that A itself inserted with 'abc'.
    local procedure Start(var A: Record "LT Y49 Blob Move Row"; Saved: Boolean)
    var
        Row: Record "LT Y49 Blob Move Row";
    begin
        Save(A);
        NewRow(Row, 1, 'abc');
        NewRow(Row, 4, 'old');
        if not Saved then begin
            A.Get(1);
            A.CalcFields(Bin);
        end;
        Commit();
    end;

    // Hands A's Blob to C. For Modify, C is row 4, or A's own row where the whole record moved.
    local procedure HandOver(var A: Record "LT Y49 Blob Move Row"; var C: Record "LT Y49 Blob Move Row"; How: Text; Modify: Boolean)
    begin
        Clear(C);
        if Modify then
            C.Get(4)
        else
            C.Id := 40;
        case How of
            'validate':
                C.Validate(Bin, A.Bin);
            'assign':
                C.Bin := A.Bin;
            'transfer':
                C.TransferFields(A, false);
            'copy':
                C.Copy(A);
            'record':
                C := A;
        end;
        if not Modify and (How in ['copy', 'record']) then
            C.Id := 40;
    end;

    local procedure Store(var C: Record "LT Y49 Blob Move Row"; Modify: Boolean)
    begin
        if Modify then
            C.Modify()
        else
            C.Insert();
    end;

    // One line per step: A's letters, a slash, C's letters.
    local procedure Both(var A: Record "LT Y49 Blob Move Row"; var C: Record "LT Y49 Blob Move Row"): Text
    begin
        exit(Got3(A) + '/' + Got3(C));
    end;

    local procedure Holders(var A: Record "LT Y49 Blob Move Row"; Saved: Boolean; How: Text; Modify: Boolean; StepName: Text): Text
    var
        C: Record "LT Y49 Blob Move Row";
        Res: Text;
    begin
        Start(A, Saved);
        HandOver(A, C, How, Modify);
        if StepName = '' then
            exit(Both(A, C));
        Store(C, Modify);
        Res := Both(A, C);
        case StepName of
            'calc target':
                C.CalcFields(Bin);
            'write source':
                C.Bin := A.Bin;
            'calc source':
                A.CalcFields(Bin);
        end;
        exit(Res + ' ' + Both(A, C));
    end;

    local procedure Check(Expected: Text; Actual: Text; Name: Text)
    begin
        Observer.Observe(Name, Actual);
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    // CLAIM: a save by the second variable does not give the first one, which never saved, the saved state.
    [Test]
    procedure Blob_LoadedValueHandedOverAndSavedByTheTarget_SourceStaysLoaded()
    var
        A: Record "LT Y49 Blob Move Row";
        How: Text;
        Ways: List of [Text];
        Modify: Boolean;
    begin
        Ways.Add('validate');
        Ways.Add('assign');
        Ways.Add('transfer');
        Ways.Add('copy');
        Ways.Add('record');
        foreach How in Ways do
            for Modify := false to true do
                Check('FFT/TTT FFT/TTT', Holders(A, false, How, Modify, 'calc source'), How + Format(Modify));
        Check('FFT/TTT FFT/TTT', Holders(Global, false, 'copy', false, 'calc source'), 'global copy');
        Check('FFT/TTT FFT/TTT', Holders(Global, false, 'copy', true, 'calc source'), 'global copy Modify');
        Observer.Verify();
    end;

    // CLAIM: after a save, a field write gives the target a loaded value; Copy and ':=' give it the saved one.
    [Test]
    procedure Blob_SavedValueHandedOver_WholeRecordKeepsTheStateFieldWriteDoesNot()
    var
        A: Record "LT Y49 Blob Move Row";
    begin
        Check('TTT/FFT', Holders(A, true, 'validate', false, ''), 'validate');
        Check('TTT/FFT', Holders(A, true, 'assign', false, ''), 'assign');
        Check('TTT/FFT', Holders(A, true, 'transfer', false, ''), 'transfer');
        Check('TTT/TTT', Holders(A, true, 'copy', false, ''), 'copy');
        Check('TTT/TTT', Holders(A, true, 'record', false, ''), 'record');
        Check('TTT/TTT', Holders(Global, true, 'copy', false, ''), 'global copy');
        Observer.Verify();
    end;

    // CLAIM: after Copy or ':=' of a saved record, each variable's CalcFields or field write ends only its own state.
    [Test]
    procedure Blob_SavedRecordCopied_EachVariableEndsOnlyItsOwnState()
    var
        A: Record "LT Y49 Blob Move Row";
        How: Text;
        Ways: List of [Text];
        Modify: Boolean;
    begin
        Ways.Add('copy');
        Ways.Add('record');
        foreach How in Ways do
            for Modify := false to true do begin
                Check('TTT/TTT TTT/FFT', Holders(A, true, How, Modify, 'calc target'), How + ' calc target ' + Format(Modify));
                Check('TTT/TTT TTT/FFT', Holders(A, true, How, Modify, 'write source'), How + ' write source ' + Format(Modify));
                Check('TTT/TTT FFT/TTT', Holders(A, true, How, Modify, 'calc source'), How + ' calc source ' + Format(Modify));
            end;
        Check('TTT/TTT TTT/FFT', Holders(Global, true, 'copy', false, 'calc target'), 'global copy calc target');
        Check('TTT/TTT FFT/TTT', Holders(Global, true, 'copy', false, 'calc source'), 'global copy calc source');
        Observer.Verify();
    end;
}
