// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// A second store of the row an action stored from the new line (key K001A). s_[N]<table>_<calls>: D = the first store, then
//   S = SaveRecord, A = assign, U = Update(true). ModLog = OnModify logs, ModChg = OnModify changes Rec, ModSub = modify
//   subscriber, ModExt = table extension OnBeforeModify, PageMod / PageModPlain = page OnModifyRecord with / without a table
//   trigger. M_, MS, ME_ and MR_ log Rec and then xRec as No/Note/Kind.
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C =
//   OnAfterGetRecord/CurrRecord, W = OnNewRecord, A/a = start/end of the action, Q = OnQueryClosePage, X = OnClosePage,
//   R1-3 = rows 1 to 3 in turn); db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineMatrixObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 92303 "NLA Second Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowRow: Record "NLA Row";
        RowModLog: Record "NLA ModLog";
        RowModChg: Record "NLA ModChg";
        RowModSub: Record "NLA ModSub";
        RowModExt: Record "NLA ModExt";
        WriteLog: Record "NLA Write";
    begin
        RowRow.DeleteAll();
        RowModLog.DeleteAll();
        RowModChg.DeleteAll();
        RowModSub.DeleteAll();
        RowModExt.DeleteAll();
        WriteLog.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    local procedure SeedNLAModLog(Batch: Integer; Start: Integer; Count: Integer)
    var
        Row: Record "NLA ModLog";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(Start + I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := Batch;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredNLAModLog() Result: Text
    var
        Row: Record "NLA ModLog";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedNLAModChg(Batch: Integer; Start: Integer; Count: Integer)
    var
        Row: Record "NLA ModChg";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(Start + I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := Batch;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredNLAModChg() Result: Text
    var
        Row: Record "NLA ModChg";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedNLAModSub(Batch: Integer; Start: Integer; Count: Integer)
    var
        Row: Record "NLA ModSub";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(Start + I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := Batch;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredNLAModSub() Result: Text
    var
        Row: Record "NLA ModSub";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure SeedNLAModExt(Batch: Integer; Start: Integer; Count: Integer)
    var
        Row: Record "NLA ModExt";
        I: Integer;
    begin
        for I := 1 to Count do begin
            Row.Init();
            Row."No." := CopyStr('K' + Format(Start + I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            Row.Batch := Batch;
            Row.Rank := I;
            Row.Insert();
        end;
    end;

    local procedure StoredNLAModExt() Result: Text
    var
        Row: Record "NLA ModExt";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    [Test]
    procedure s_ModLog_SAS()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModLog_SS()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;M_K001A/x/0_x//0;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModLog_SAU()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModLog_UAS()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModLog_SA()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModLog_SASAS()
    // CLAIM: page s_ModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_ModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;M_K001A/y/0_x//0;M_K001A/z/0_x//0;a_K001A/z;R2;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_SAS()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y/4:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_SS()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x/4:R_/new;A_/new;M_K001A/x/4_x/new/4;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_SAU()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y/4:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_UAS()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y/4:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_SA()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModLog_SASAS()
    // CLAIM: page s_NModLog, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NModLog";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z/4:R_/new;A_/new;M_K001A/y/4_x/new/4;M_K001A/z/4_x/new/4;a_K001A/z;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_SAS()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y+m;R2;R_K001A/y+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_SS()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;M_K001A/x/0_x//0;a_K001A/x+m;R2;R_K001A/x+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_SAU()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y+m;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_UAS()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;M_K001A/y/0_x//0;a_K001A/y+m;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_SA()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModChg_SASAS()
    // CLAIM: page s_ModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_ModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;M_K001A/y/0_x//0;M_K001A/z/7_x//0;a_K001A/z+m;R2;R_K001A/z+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_SAS()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y+m/7:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y+m;R_K001A/y+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_SS()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x+m/7:R_/new;A_/new;M_K001A/x/4_x/new/4;a_K001A/x+m;R_K001A/x+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_SAU()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y+m/7:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y+m;R_K001A/y+m;R_K001A/y+m;R2-3;R_K001A/y+m;R1;R_K001A/y+m;R_K001A/y+m;C_K001A/y+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y+m/7:R_K001A/y+m;R_K001A/y+m;C_K001A/y+m;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_UAS()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y+m/7:R_/new;A_/new;M_K001A/y/4_x/new/4;a_K001A/y+m;R_K001A/y+m;R_K001A/y+m;R2-3;R_K001A/y+m;R1;R_K001A/y+m;R_K001A/y+m;C_K001A/y+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y+m/7:R_K001A/y+m;R_K001A/y+m;C_K001A/y+m;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_SA()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModChg_SASAS()
    // CLAIM: page s_NModChg, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NModChg";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModChg(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModChg());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z+m/7:R_/new;A_/new;M_K001A/y/4_x/new/4;M_K001A/z/7_x/new/4;a_K001A/z+m;R_K001A/z+m;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z+m/7');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_SAS()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;MStrue_K001A/y/0_x//0;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_SS()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;MStrue_K001A/x/0_x//0;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_SAU()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;MStrue_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_UAS()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;MStrue_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_SA()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModSub_SASAS()
    // CLAIM: page s_ModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_ModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;MStrue_K001A/y/0_x//0;MStrue_K001A/z/0_x//0;a_K001A/z;R2;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_SAS()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y/4:R_/new;A_/new;MStrue_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_SS()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x/4:R_/new;A_/new;MStrue_K001A/x/4_x/new/4;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_SAU()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y/4:R_/new;A_/new;MStrue_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_UAS()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y/4:R_/new;A_/new;MStrue_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_SA()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModSub_SASAS()
    // CLAIM: page s_NModSub, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NModSub";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModSub(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModSub());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z/4:R_/new;A_/new;MStrue_K001A/y/4_x/new/4;MStrue_K001A/z/4_x/new/4;a_K001A/z;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_SAS()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;ME_K001A/y/0_x//0;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_SS()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;ME_K001A/x/0_x//0;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_SAU()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;ME_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_UAS()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;ME_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_SA()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_ModExt_SASAS()
    // CLAIM: page s_ModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_ModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;ME_K001A/y/0_x//0;ME_K001A/z/8_x//0;a_K001A/z;R2;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_SAS()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y/8:R_/new;A_/new;ME_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_SS()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x/8:R_/new;A_/new;ME_K001A/x/4_x/new/4;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_SAU()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y/8:R_/new;A_/new;ME_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/8:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_UAS()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y/8:R_/new;A_/new;ME_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/8:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_SA()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NModExt_SASAS()
    // CLAIM: page s_NModExt, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NModExt";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModExt(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModExt());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z/8:R_/new;A_/new;ME_K001A/y/4_x/new/4;ME_K001A/z/8_x/new/4;a_K001A/z;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z/8');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_SAS()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;MR_K001A/y/0_x//0;M_K001A/y/0_x//0;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_SS()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;MR_K001A/x/0_x//0;M_K001A/x/0_x//0;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_SAU()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;MR_K001A/y/0_x//0;M_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_UAS()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;MR_K001A/y/0_x//0;M_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_SA()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageMod_SASAS()
    // CLAIM: page s_PageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_PageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;MR_K001A/y/0_x//0;M_K001A/y/0_x//0;MR_K001A/z/0_x//0;M_K001A/z/0_x//0;a_K001A/z;R2;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_SAS()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_SS()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x/4:R_/new;A_/new;MR_K001A/x/4_x/new/4;M_K001A/x/4_x/new/4;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_SAU()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_UAS()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;M_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_SA()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageMod_SASAS()
    // CLAIM: page s_NPageMod, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NPageMod";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLAModLog(1, 0, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLAModLog());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;M_K001A/y/4_x/new/4;MR_K001A/z/4_x/new/4;M_K001A/z/4_x/new/4;a_K001A/z;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_SAS()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAS', '//0:R_;A_;MR_K001A/y/0_x//0;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_SS()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSS', '//0:R_;A_;MR_K001A/x/0_x//0;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_SAU()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSAU', 'K002//0:R_;A_;MR_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_UAS()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADUAS', 'K002//0:R_;A_;MR_K001A/y/0_x//0;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_SA()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_PageModPlain_SASAS()
    // CLAIM: page s_PageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_PageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ADSASAS', '//0:R_;A_;MR_K001A/y/0_x//0;MR_K001A/z/0_x//0;a_K001A/z;R2;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/z/0');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_SAS()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAS, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAS.Invoke();
        Observer.Observe('2ADSAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAS', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_SS()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSS, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSS.Invoke();
        Observer.Observe('2ADSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSS', 'K001A/x/4:R_/new;A_/new;MR_K001A/x/4_x/new/4;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_SAU()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSAU, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSAU.Invoke();
        Observer.Observe('2ADSAU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSAU', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_UAS()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADUAS, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADUAS.Invoke();
        Observer.Observe('2ADUAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADUAS', 'K001A/y/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_SA()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSA, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSA.Invoke();
        Observer.Observe('2ADSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure s_NPageModPlain_SASAS()
    // CLAIM: page s_NPageModPlain, 3 row(s) in the view; OpenEdit, then header filter 1, action ADSASAS, First, Next.
    var
        P: TestPage "NLA M s_NPageModPlain";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ADSASAS.Invoke();
        Observer.Observe('2ADSASAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ADSASAS', 'K001A/z/4:R_/new;A_/new;MR_K001A/y/4_x/new/4;MR_K001A/z/4_x/new/4;a_K001A/z;R_K001A/z;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/z/4');
        Observer.Verify();
    end;
}
