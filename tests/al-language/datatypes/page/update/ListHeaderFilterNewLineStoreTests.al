// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// A List on the new, empty line that a header filter leaves: an action assigns "No." and Note of Rec and stores with
//   CurrPage.SaveRecord (name ends in S), CurrPage.Update(true) (U) or the end of the action (E). Keys: Bef = A1, Bet = K001A,
//   Mid = K023A, Aft = Z9. Stored row in the view (TNRC, NViewStv) or outside it (TRC, ViewStv, ViewMarked), or changed by
//   OnInsert, an insert subscriber, table extension code or AutoIncrement.
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C = OnAfterGetRecord/CurrRecord,
//   W = OnNewRecord, A/a = start/end of the action, I = OnInsert, S = subscriber, E = table extension, R1-3 = rows 1 to 3 in turn);
//   db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineReviewObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 80171 "NLA Store Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowPlain: Record "NLA Row";
        RowInsBatch: Record "NLA InsBatch";
        RowInsKeyA: Record "NLA InsKeyA";
        RowSubKey: Record "NLA SubKey";
        RowExt: Record "NLA Ext Row";
        RowAuto: Record "NLA Auto";
    begin
        RowPlain.DeleteAll();
        RowInsBatch.DeleteAll();
        RowInsKeyA.DeleteAll();
        RowSubKey.DeleteAll();
        RowExt.DeleteAll();
        RowAuto.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    local procedure SeedInsBatch(Count: Integer)
    var
        Row: Record "NLA InsBatch";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredInsBatch() Result: Text
    var
        Row: Record "NLA InsBatch";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedInsKeyA(Count: Integer)
    var
        Row: Record "NLA InsKeyA";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredInsKeyA() Result: Text
    var
        Row: Record "NLA InsKeyA";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedSubKey(Count: Integer)
    var
        Row: Record "NLA SubKey";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredSubKey() Result: Text
    var
        Row: Record "NLA SubKey";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedExt(Count: Integer)
    var
        Row: Record "NLA Ext Row";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredExt() Result: Text
    var
        Row: Record "NLA Ext Row";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedAuto(Count: Integer)
    var
        Row: Record "NLA Auto";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := I * 10;
            Row.Batch := 1;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredAuto() Result: Text
    var
        Row: Record "NLA Auto";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (Row.Note <> '') or (Row."No." mod 10 <> 0) then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    // AutoIncrement does not give the same number in every run: the number of the stored row is written as <new>.
    local procedure Mask(Value: Text): Text
    var
        Row: Record "NLA Auto";
    begin
        Row.SetRange(Note, 'x');
        if Row.FindFirst() then
            exit(Value.Replace(Format(Row."No."), '<new>'));
        exit(Value);
    end;

    [Test]
    procedure a_TNRC_3_BefS()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefS, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefS.Invoke();
        Observer.Observe('2ABefS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABefS', 'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_BefU()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefU, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefU.Invoke();
        Observer.Observe('2ABefU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABefU', 'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;R_A1/x;R1-3;R_A1/x;R_A1/x;C_A1/x;');
        Observer.Expect('3First', 'true,A1/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_BefE()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefE, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefE.Invoke();
        Observer.Observe('2ABefE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABefE', 'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;R1-3;R_A1/x;R_A1/x;C_A1/x;');
        Observer.Expect('3First', 'true,A1/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_BetS()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABetS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_BetU()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABetU', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_BetE()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetE, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetE.Invoke();
        Observer.Observe('2ABetE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABetE', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_AftS()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftS, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftS.Invoke();
        Observer.Observe('2AAftS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AAftS', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_AftU()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftU, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftU.Invoke();
        Observer.Observe('2AAftU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AAftU', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_3_AftE()
    // CLAIM: page TNRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftE, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftE.Invoke();
        Observer.Observe('2AAftE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AAftE', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BefS()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefS, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefS.Invoke();
        Observer.Observe('2ABefS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABefS', '//0:R_;A_;a_A1/x;R1;R_A1/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BefU()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefU, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefU.Invoke();
        Observer.Observe('2ABefU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABefU', 'K001//0:R_;A_;a_A1/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BefE()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABefE, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefE.Invoke();
        Observer.Observe('2ABefE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABefE', 'K001//0:R_;A_;a_A1/x;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A1/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BetS()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BetU()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetU', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_BetE()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetE, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetE.Invoke();
        Observer.Observe('2ABetE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetE', 'K002//0:R_;A_;a_K001A/x;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_AftS()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftS, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftS.Invoke();
        Observer.Observe('2AAftS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AAftS', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_AftU()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftU, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftU.Invoke();
        Observer.Observe('2AAftU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AAftU', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_3_AftE()
    // CLAIM: page TRC, 3 row(s) in the view; OpenEdit, then header filter 1, action AAftE, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AAftE.Invoke();
        Observer.Observe('2AAftE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AAftE', 'K003//0:R_;A_;a_Z9/x;R3-1;R3;R3;C3;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_InsBatch_3_BetS()
    // CLAIM: page InsBatch, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R InsBatch";
        Moved: Boolean;
    begin
        Initialize();
        SeedInsBatch(3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredInsBatch());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;I;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/2/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_InsBatch_3_BetU()
    // CLAIM: page InsBatch, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R InsBatch";
        Moved: Boolean;
    begin
        Initialize();
        SeedInsBatch(3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredInsBatch());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetU', 'K002//0:R_;A_;I;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/2/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_InsKeyA_3_BetU()
    // CLAIM: page InsKeyA, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R InsKeyA";
        Moved: Boolean;
    begin
        Initialize();
        SeedInsKeyA(3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredInsKeyA());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetU', 'K001//0:R_;A_;I;a_A5/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;A5/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_SubKey_3_BetS()
    // CLAIM: page SubKey, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R SubKey";
        Moved: Boolean;
    begin
        Initialize();
        SeedSubKey(3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredSubKey());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;S;a_Z6/x;R3;R_Z6/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z6/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_Ext_3_BetS()
    // CLAIM: page Ext, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R Ext";
        Moved: Boolean;
    begin
        Initialize();
        SeedExt(3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;E;a_K001A/x+e;R2;R_K001A/x+e;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x+e/8');
        Observer.Verify();
    end;

    [Test]
    procedure a_Auto_3_NoneS()
    // CLAIM: page Auto, 3 row(s) in the view; OpenEdit, then header filter 1, action AAutoNoneS, First.
    var
        P: TestPage "NLA R Auto";
        Moved: Boolean;
    begin
        Initialize();
        SeedAuto(3);
        P.OpenEdit();
        Observer.Observe('open', Mask(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take()));
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', Mask(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take()));
        P.AAutoNoneS.Invoke();
        Observer.Observe('2AAutoNoneS', Mask(P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take()));
        Moved := P.First();
        Observer.Observe('3First', Mask(Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take()));
        P.Close();
        Observer.Observe('end', Mask(Log.Take()));
        Observer.Observe('db', Mask(StoredAuto()));
        Observer.Expect('open', '0//0:O;C_0;C_0;');
        Observer.Expect('1f1', '0//0:V;v;R_10;R_20;R_30;R_10;R_10;C_10;C_0;');
        Observer.Expect('2AAutoNoneS', '0//0:R_0;A_0;a_<new>/x;R_30;R_<new>/x;');
        Observer.Expect('3First', 'true,10//0:R_10;R_10;C_10;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;<new>/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_ViewMarked_3_BetS()
    // CLAIM: page Marked, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_ViewMarked_3_BetU()
    // CLAIM: page Marked, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetU', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_ViewMarked_3_BetE()
    // CLAIM: page Marked, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetE, First.
    var
        P: TestPage "NLA R Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetE.Invoke();
        Observer.Observe('2ABetE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetE', 'K002//0:R_;A_;a_K001A/x;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_ViewStv_3_BetS()
    // CLAIM: page Stv, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R Stv";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetS', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_ViewStv_3_BetU()
    // CLAIM: page Stv, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetU, First.
    var
        P: TestPage "NLA R Stv";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetU.Invoke();
        Observer.Observe('2ABetU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ABetU', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_NViewStv_3_BetS()
    // CLAIM: page NStv, 3 row(s) in the view; OpenEdit, then header filter 1, action ABetS, First.
    var
        P: TestPage "NLA R NStv";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABetS.Invoke();
        Observer.Observe('2ABetS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/0:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ABetS', 'K001A/x/0:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_39_MidS()
    // CLAIM: page TNRC, 39 row(s) in the view; OpenEdit, then header filter 1, action AMidS, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AMidS.Invoke();
        Observer.Observe('2AMidS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2AMidS', 'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;K023A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_39_MidU()
    // CLAIM: page TNRC, 39 row(s) in the view; OpenEdit, then header filter 1, action AMidU, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AMidU.Invoke();
        Observer.Observe('2AMidU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2AMidU', 'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;R_K023A/x;R24-39;R_K023A/x;R23-4;R_K023A/x;R4-1;R_K023A/x;R_K023A/x;C_K023A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;K023A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_39_MidE()
    // CLAIM: page TNRC, 39 row(s) in the view; OpenEdit, then header filter 1, action AMidE, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AMidE.Invoke();
        Observer.Observe('2AMidE', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2AMidE', 'K023A/x/4:R_/new;A_/new;a_K023A/x;R_K023A/x;R24-39;R_K023A/x;R23-4;R_K023A/x;R4-1;R_K023A/x;R_K023A/x;C_K023A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;K023A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TNRC_39_BefU()
    // CLAIM: page TNRC, 39 row(s) in the view; OpenEdit, then header filter 1, action ABefU, First.
    var
        P: TestPage "NLA R TNRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ABefU.Invoke();
        Observer.Observe('2ABefU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2ABefU', 'A1/x/4:R_/new;A_/new;a_A1/x;R_A1/x;R_A1/x;R1-19;R_A1/x;R19-39;R_A1/x;R_A1/x;C_A1/x;');
        Observer.Expect('3First', 'true,A1/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;A1/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_39_MidS()
    // CLAIM: page TRC, 39 row(s) in the view; OpenEdit, then header filter 1, action AMidS, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AMidS.Invoke();
        Observer.Observe('2AMidS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-20;R1;R20-39;R1;R1;C1;C_;');
        Observer.Expect('2AMidS', '//0:R_;A_;a_K023A/x;R24;R_K023A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;K023A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure a_TRC_39_MidU()
    // CLAIM: page TRC, 39 row(s) in the view; OpenEdit, then header filter 1, action AMidU, First.
    var
        P: TestPage "NLA R TRC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AMidU.Invoke();
        Observer.Observe('2AMidU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-20;R1;R20-39;R1;R1;C1;C_;');
        Observer.Expect('2AMidU', 'K024//0:R_;A_;a_K023A/x;R24;R24-39;R24-4;R24;R4-1;R24;R24;C24;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40;K023A/0/x/0');
        Observer.Verify();
    end;
}
