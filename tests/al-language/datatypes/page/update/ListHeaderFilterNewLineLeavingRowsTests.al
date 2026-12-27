// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Rows leave the header-filtered view after an action stored the new line (key Z9), then First, Next, Next, Previous.
//   v_[N]<cause>_<rows>_<left rows><store>: N = OnNewRecord sets Batch; TM / TD = the test moves (ModifyAll) or deletes rows;
//   SM / SD = OnInsert of the stored row does it; store S = SaveRecord, U = Update(true); Prev = Previous, Previous, First;
//   TMown / TDown = the stored row itself leaves. In 85 cells BC 28.5 shows other values than 27.5 and 29.0 (version guard).
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C =
//   OnAfterGetRecord/CurrRecord, W = OnNewRecord, A/a = start/end of the action, Q = OnQueryClosePage, X = OnClosePage,
//   R1-3 = rows 1 to 3 in turn); db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineMatrixObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 92302 "NLA Leaving Rows Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowRow: Record "NLA Row";
        RowLeave: Record "NLA Leave";
        WriteLog: Record "NLA Write";
    begin
        RowRow.DeleteAll();
        RowLeave.DeleteAll();
        WriteLog.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    local procedure SeedNLALeave(Batch: Integer; Start: Integer; Count: Integer)
    var
        Row: Record "NLA Leave";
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

    local procedure StoredNLALeave() Result: Text
    var
        Row: Record "NLA Leave";
    begin
        Result := Format(Row.Count());
        if Row.FindSet() then
            repeat
                if (CopyStr(Row."No.", 1, 1) <> 'K') or (StrLen(Row."No.") <> 4) or (Row.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', Row."No.", Row.Batch, Row.Note, Row.Kind);
            until Row.Next() = 0;
    end;

    local procedure LeaveM(FromNo: Code[20]; ToNo: Code[20])
    var
        Row: Record "NLA Row";
    begin
        Row.SetRange("No.", FromNo, ToNo);
        Row.ModifyAll(Batch, 9);
    end;

    local procedure LeaveD(FromNo: Code[20]; ToNo: Code[20])
    var
        Row: Record "NLA Row";
    begin
        Row.SetRange("No.", FromNo, ToNo);
        Row.DeleteAll();
    end;

    local procedure SetCfg(What: Text[10]; ToNo: Code[20])
    var
        Cfg: Record "NLA Write";
    begin
        Cfg."Entry No." := -1;
        Cfg.What := What;
        Cfg."No." := ToNo;
        Cfg.Insert();
    end;

    [Test]
    procedure v_TM_3_1S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-3;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_1SPrev()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R1-3;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_1U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K002//0:R1-3;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_2S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1;R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_2SPrev()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R2-1;R3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R2-3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_2U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K003//0:R1;R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_3S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K003 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'false,//0:R1-3;C_;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'false,//0:R1;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_3_3U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K003 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'false,//0:R1-3;C_;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'false,//0:R1;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_1S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K002//0:R45;R5-2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_1SPrev()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K044//0:R44;R44;C44;');
        Observer.Expect('6Previous', 'true,K043//0:R43;R43;C43;');
        Observer.Expect('7First', 'true,K002//0:R5-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_1U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K002//0:R1-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_2S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K003//0:R45;R5-3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_2SPrev()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K044//0:R44;R44;C44;');
        Observer.Expect('6Previous', 'true,K043//0:R43;R43;C43;');
        Observer.Expect('7First', 'true,K003//0:R5-3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_2U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K003//0:R1;R3-22;R3;R22-42;R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_10S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K010 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R45;R5;R5-11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R45;R5;R5;R11-30;R11;R30-45;R11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_10U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K010 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K011//0:R1-11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K011//0:R1;R11-30;R11;R30-45;R11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_45S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K045 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'false,//0:R45;R5;R5-45;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'false,//0:R45;R5;R5;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TM_45_45U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K045 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'false,//0:R1-45;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'false,//0:R1;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_1S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R3-2;R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_1SPrev()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R2;C2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R2;C2;R2-3;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_1U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K002//0:R3;C3;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K003//0:R3;C3;R3-2;R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_2S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_2SPrev()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R3;C3;R3;C3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R3;C3;R3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_2U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K003//0:R3;C3;R3;C3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'true,K003//0:R3;C3;R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_3S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K003 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'false,//0:C_;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'false,//0:C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_3_3U()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K003 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'false,//0:C_;C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('4First', 'false,//0:C_;C_;C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_1S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K002//0:R45;R5-2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_1SPrev()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K044//0:R44;R44;C44;');
        Observer.Expect('6Previous', 'true,K043//0:R43;R43;C43;');
        Observer.Expect('7First', 'true,K002//0:R5-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_1U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K002//0:R45;C45;R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K045//0:R45;C45;R45-25;R45;R25-5;R45;R5-2;R45;R45;C45;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_2S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K003//0:R45;R5-3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_2SPrev()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K044//0:R44;R44;C44;');
        Observer.Expect('6Previous', 'true,K043//0:R43;R43;C43;');
        Observer.Expect('7First', 'true,K003//0:R5-3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_2U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K003//0:R45;C45;R45;C45;R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K045//0:R45;C45;R45-25;R45;R25-5;R45;R5-3;R45;R45;C45;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_10S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K010 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R45-11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_10U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K010 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K011//0:R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R45;C45;R11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'true,K045//0:R45;C45;R45-25;R45;R25-11;R45;R45;C45;');
        Observer.Expect('6Next', 'true,//0:C_;');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_45S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K045 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'false,//0:C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'false,//0:C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TD_45_45U()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K045 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'false,//0:C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('5First', 'false,//0:C_;C_;C_;');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Next', 'false,//0:');
        Observer.Expect('8Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_1S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K002//0:R1-3;R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_1U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-2;R3;R3;C3;');
        Observer.Expect('3First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_2S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K003//0:R1;R3;R3;C3;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_2U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3;R3;C3;');
        Observer.Expect('3First', 'true,K003//0:');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_3S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K003 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3-1;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_3_3U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert moves rows K001..K003 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', '//0:R_;A_;a_Z9/x;R3-1;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', '//0:R_;A_;a_Z9/x;R3;C_;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_1S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;');
        Observer.Expect('4First', 'true,K002//0:R5-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_1U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-2;R45;R45;C45;');
        Observer.Expect('4First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_2S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;');
        Observer.Expect('4First', 'true,K003//0:R5-3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_2U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-3;R45;R45;C45;');
        Observer.Expect('4First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_10S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K010 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-11;R45;R45;C45;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_10U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K010 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-11;R45;R45;C45;R45-25;R45;R25-11;R45;R45;C45;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_45S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K045 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', '//0:R_;A_;a_Z9/x;R1-16;R16;R40;R17-40;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', '//0:R_;A_;a_Z9/x;R1;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SM_45_45U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert moves rows K001..K045 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', '//0:R_;A_;a_Z9/x;R1-16;R16;R40;R17-40;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', '//0:R_;A_;a_Z9/x;R1;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_1S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K002//0:R3;C3;R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K003//0:R3;C3;R3-2;R3;R3;C3;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_1U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3-2;R3;R3;C3;');
        Observer.Expect('3First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,//0:C_;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_2S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K003//0:R3;C3;R3;C3;R3;C3;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;');
        Observer.Expect('3First', 'true,K003//0:R3;C3;R3;R3;C3;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_2U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', 'K003//0:R_;A_;a_Z9/x;R3;R3;R3;C3;');
        Observer.Expect('3First', 'true,K003//0:');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_3S()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K003; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_3_3U()
    // CLAIM: page v_S, 3 row(s) in the view, OnInsert deletes rows K001..K003; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AUpdZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;C_;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_1S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;');
        Observer.Expect('4First', 'true,K002//0:R5-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_1U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-2;R45;R45;C45;');
        Observer.Expect('4First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_2S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;');
        Observer.Expect('4First', 'true,K003//0:R5-3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_2U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-3;R45;R45;C45;');
        Observer.Expect('4First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_10S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K010; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-11;R45;R45;C45;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_10U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K010; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-11;R45;R45;C45;R45-25;R45;R25-11;R45;R45;C45;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_45S()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K045; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_SD_45_45U()
    // CLAIM: page v_S, 45 row(s) in the view, OnInsert deletes rows K001..K045; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_S";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3AUpdZ', '//0:R_;A_;a_Z9/x;C_;C_;C_;C_;C_;');
        Observer.Expect('4First', 'false,//0:');
        Observer.Expect('5Next', 'false,//0:');
        Observer.Expect('6Next', 'false,//0:');
        Observer.Expect('7Previous', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_TMown_3_S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows Z9..Z9 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/9/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TMown_45_S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows Z9..Z9 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R45;R5-1;R1;C1;');
        Observer.Expect('6Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/9/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure v_TDown_3_S()
    // CLAIM: page v_T, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows Z9..Z9 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2ASaveZ', '//0:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('4First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure v_TDown_45_S()
    // CLAIM: page v_T, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows Z9..Z9 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_T";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '//0:C_;');
        Observer.Expect('3ASaveZ', 'K045//0:R_;A_;a_Z9/x;R45;R45-5;R45;R45;C45;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R45;R5-1;R1;C1;');
        Observer.Expect('6Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_1S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-3;R_Z9/x;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_1SPrev()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R1-3;R_Z9/x;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_1U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-3;R_Z9/x;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_2S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1;R3;R_Z9/x;R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_2SPrev()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R2-1;R3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R2-3;R_Z9/x;R3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_2U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1;R3;R_Z9/x;R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_3S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K003 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_3_3U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K003 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_1S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K002//0:R1-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_1SPrev()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'false,Z9/x/4:');
        Observer.Expect('7First', 'true,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K002//0:R1-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('6Previous', 'false,K002//0:');
        Observer.Expect('7First', 'true,K002//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_1U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K001 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K002//0:R6-2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_2S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K003//0:R1;R3-22;R3;R22-42;R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_2SPrev()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 leave the filter by ModifyAll in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'false,Z9/x/4:');
        Observer.Expect('7First', 'true,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,K003//0:R1;R3-22;R3;R22-42;R3;R3;C3;');
        Observer.Expect('6Previous', 'false,K003//0:');
        Observer.Expect('7First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_2U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K002 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K003//0:R6-3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_10S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K010 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,Z9/x/4:R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('8Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R1;R11-30;R11;R30-45;R_Z9/x;R11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_10U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K010 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R6;R6-11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R6;R6;R11-30;R11;R30-45;R_Z9/x;R11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_45S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K045 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,Z9/x/4:R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('8Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTM_45_45U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K045 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R6;R6-45;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R6;R6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_1S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R_Z9/x;C_Z9/x;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_1SPrev()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K001 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R2;C2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6First', 'true,K002//0:R2;C2;R2-3;R_Z9/x;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_1U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R_Z9/x;C_Z9/x;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_2S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_2SPrev()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K002 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('4Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('6First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R3;C3;R3;C3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Previous', 'true,K003//0:R3;C3;R3;R_Z9/x;R3;R3;C3;');
        Observer.Expect('6First', 'true,K003//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_2U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_3S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows K001..K003 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_3_3U()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action AUpdZ, rows K001..K003 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K003');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_1S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_1SPrev()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K001 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'false,Z9/x/4:');
        Observer.Expect('7First', 'true,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('7First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_1U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K001 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K001');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K002//0:R6-2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('8Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_2S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_2SPrev()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K002 are deleted in the test, Previous, Previous, First.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.Previous();
        Observer.Observe('5Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('7First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'false,Z9/x/4:');
        Observer.Expect('7First', 'true,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5Previous', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('7First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_2U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K002 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K002');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K003//0:R6-3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('8Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_10S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K010 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('8Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-11;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_10U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K010 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K010');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,K011//0:R45-11;R11;C11;');
        Observer.Expect('6Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('7Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('8Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_45S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows K001..K045 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('8Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTD_45_45U()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action AUpdZ, rows K001..K045 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('K001', 'K045');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('7Next', 'false,/new/4:');
        Observer.Expect('8Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_1S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K002//0:R1-3;R_Z9/x;R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_1U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_2S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K003//0:R1-3;R3;C3;');
        Observer.Expect('4Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K003//0:R1;R3;R_Z9/x;R3;R3;C3;');
        Observer.Expect('4Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_2U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('4Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_3S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K003 out of the filter; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R1-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_3_3U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert moves rows K001..K003 out of the filter; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('M', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_1S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R1-21;R2;R21-41;R2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_1U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K001 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R6-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_2S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R1;R3-22;R3;R22-42;R3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_2U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K002 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R6-3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_10S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K010 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K011//0:R1;R11-30;R11;R30-45;R_Z9/x;R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_10U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K010 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-11;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_45S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K045 out of the filter; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R1;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSM_45_45U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert moves rows K001..K045 out of the filter; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('M', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_1S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K002//0:R_Z9/x;C_Z9/x;R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_1U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('4Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_2S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,K003//0:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R3;R3;C3;');
        Observer.Expect('4Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_2U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('4Next', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_3S()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K003; OpenEdit, then header filter 1, action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_3_3U()
    // CLAIM: page v_NS, 3 row(s) in the view, OnInsert deletes rows K001..K003; OpenEdit, then header filter 1, action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 3);
        SetCfg('D', 'K003');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('2AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('6Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('3First', 'true,Z9/x/4:');
        Observer.Expect('4Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('5Next', 'false,/new/4:');
        Observer.Expect('6Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_1S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-2;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_1U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K001; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K001');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K002//0:R6-2;R2;C2;');
        Observer.Expect('5Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('6Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('7Previous', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_2S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R6-3;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_2U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K002; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K002');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-6;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K003//0:R6-3;R3;C3;');
        Observer.Expect('5Next', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('6Next', 'true,K005//0:R5;R5;C5;');
        Observer.Expect('7Previous', 'true,K004//0:R4;R4;C4;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_10S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K010; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-11;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_10U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K010; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K010');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R45-26;R_Z9/x;R26-11;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,K011//0:R11;R11;C11;');
        Observer.Expect('5Next', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('6Next', 'true,K013//0:R13;R13;C13;');
        Observer.Expect('7Previous', 'true,K012//0:R12;R12;C12;');
        Observer.Expect('end', '');
        Observer.Expect('db', '36;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_45S()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K045; OpenEdit, then header filter 1, New(), action ASaveZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('6Next', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('7Previous', 'false,Z9/x/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:R_Z9/x;C_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NSD_45_45U()
    // CLAIM: page v_NS, 45 row(s) in the view, OnInsert deletes rows K001..K045; OpenEdit, then header filter 1, New(), action AUpdZ, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NS";
        Moved: Boolean;
    begin
        Initialize();
        SeedNLALeave(1, 0, 45);
        SetCfg('D', 'K045');
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AUpdZ.Invoke();
        Observer.Observe('3AUpdZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', StoredNLALeave());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3AUpdZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('4First', 'true,Z9/x/4:');
        Observer.Expect('5Next', 'true,/new/4:W1_Z9;C_/new;');
        Observer.Expect('6Next', 'false,/new/4:');
        Observer.Expect('7Previous', 'true,Z9/x/4:R_Z9/x;R_Z9/x;C_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;Z9/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTMown_3_S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows Z9..Z9 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/9/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTMown_45_S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows Z9..Z9 leave the filter by ModifyAll in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveM('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('6Next', 'true,K001//0:R_Z9/x;R1;R1;C1;');
        Observer.Expect('7Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('8Previous', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/9/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('6Next', 'true,K045//0:R_Z9/x;R45-25;R45;R25-5;R45;R45;C45;');
        Observer.Expect('7Next', 'true,/new/4:W1_K045;C_/new;');
        Observer.Expect('8Previous', 'true,K045//0:R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '46;Z9/9/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure v_NTDown_3_S()
    // CLAIM: page v_NT, 3 row(s) in the view; OpenEdit, then header filter 1, action ASaveZ, rows Z9..Z9 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('2ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('5Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('7Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('4First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('5Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('6Next', 'true,K003//0:R3;R3;C3;');
        Observer.Expect('7Previous', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure v_NTDown_45_S()
    // CLAIM: page v_NT, 45 row(s) in the view; OpenEdit, then header filter 1, New(), action ASaveZ, rows Z9..Z9 are deleted in the test, First, Next, Next, Previous.
    var
        P: TestPage "NLA M v_NT";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASaveZ.Invoke();
        Observer.Observe('3ASaveZ', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        LeaveD('Z9', 'Z9');
        Moved := P.First();
        Observer.Observe('5First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('6Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('7Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('8Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('6Next', 'true,K001//0:R1;C1;R1;C1;');
        Observer.Expect('7Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('8Previous', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001//0:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2New', '/new/4:W1_K045;C_/new;');
        Observer.Expect('3ASaveZ', 'Z9/x/4:R_/new;A_/new;a_Z9/x;R_Z9/x;');
        Observer.Expect('5First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('6Next', 'true,K001//0:R1;C1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('7Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('8Previous', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
#endif
        Observer.Verify();
    end;
}
