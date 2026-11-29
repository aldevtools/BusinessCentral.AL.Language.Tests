// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73780, table extension 73780 and helper codeunit 73780 ("LT BIU Probe": Write, Own,
//   StoredTemp) of BlobInsertUnloaded.al; own test codeunit 73786
// Probe (follow-up of corpus pull request 1670, BlobInsertUnloadedTemp.al; the cells the review of AL Runner pull request 9301
//   left for later): a temporary row written with a stream and inserted, read by one of the reads below, then:
//   - the T1 form of BlobInsertUnloadedTemp.al (Rename('T2'), the new key T3, Insert; then the own Blobs, their Length and the
//     stored row T3), after Find('<'), Find('>'), Next() without FindSet (after Get('T0')), a RecordRef read of the temporary
//     record (RecordRef.GetTable(T), then FindFirst on a field filter or Get of the row's RecordId, then SetTable back);
//   - R1d of BlobInsertUnloadedTemp.al (Rename('T2'), then the renamed row read again with Get, StoredTemp of T2), after
//     FindFirst, FindSet then Next, FindLast and GetBySystemId (of a SystemId given with Insert(false, true));
//   - controls: the T1 form and R1d after Get, as in BlobInsertUnloadedTemp.al, so this file stands alone.
//   The temporary rows are T0 ('zero', 'zero-raw', 'zero-ext'), T1 ('mem', 'mem-raw', 'mem-ext') and T5 ('five', ...); every read
//   lands on T1, recorded as read.
//   Readings as in BlobInsertUnloaded.al: own = the record's own Blobs (HasValue and the text a stream reads), len their Length,
//   before and stored = the row read again with Get, HasValue before and the Blobs after CalcFields.
//   Review round 2 (the tests after Control_R1d_Get): every read in every observed form, as the runner marks a temporary row's
//   Blobs on any read. R1d after Find('-'), Find('+'), Find('='), Find('<'), Find('>'), Next without FindSet, the RecordRef
//   FindFirst and Get reads and GetBySystemId of the null Guid (which reads T0, the first row, as every row keeps a null SystemId);
//   R1 of BlobInsertUnloadedTemp.al (Rename('T2'), then the record's own Blobs, their Length, CalcFields and the same again) after
//   FindSet then Next, FindLast, Find('<'), Find('>'), Next without FindSet, GetBySystemId (of a given SystemId) and the two
//   RecordRef reads; and three more reads in the T1 form and in R1d: Find('=') with the key not set first (the rows inserted as
//   T0, T5, T1, so the record holds T1 from its Insert), FindSet without Next, and a RecordRef FindSet then SetTable.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first eleven tests hold on every version with no
//   version guard: CI on 27.5 gave the same readings. The review round 2 cells are asserted for BC 28 and later; on BC 27.5 they
//   are an observe round.
// BC versions: 27, 28, 29 by CI
codeunit 73786 "REC Blob Temp Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // T0, T1 and T5, inserted with Insert(), or with Insert(false, true) and the SystemIds ...C0, ...C1, ...C5.
    local procedure SeedTempRows(var T: Record "LT BIU Row" temporary; GivenIds: Boolean)
    begin
        T.Reset();
        T.DeleteAll();
        AddRow(T, 'T0', 'zero', '{00000000-0000-0000-0000-0000000000C0}', GivenIds);
        AddRow(T, 'T1', 'mem', '{00000000-0000-0000-0000-0000000000C1}', GivenIds);
        AddRow(T, 'T5', 'five', '{00000000-0000-0000-0000-0000000000C5}', GivenIds);
    end;

    local procedure AddRow(var T: Record "LT BIU Row" temporary; No: Code[20]; Txt: Text; SysId: Text; Given: Boolean)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        T.Init();
        T."No." := No;
        Probe.Write(T, Txt, Txt + '-raw', Txt + '-ext');
        if Given then begin
            Evaluate(T.SystemId, SysId);
            T.Insert(false, true);
        end else
            T.Insert();
    end;

    // The T1 form after the read: Rename('T2'), the new key T3, Insert; then the own Blobs, their Length and the stored row T3.
    local procedure RenameInsert(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        Observer.Observe('read', T."No.");
        T.Rename('T2');
        T."No." := 'T3';
        T.Insert();
        Probe.Own(Observer, T);
        Observer.Observe('len', StrSubstNo('body=%1 raw=%2 ext=%3', T.Body.Length(), T.Raw.Length(), T.Ext.Length()));
        Probe.StoredTemp(Observer, T, 'T3');
    end;

    // R1d after the read: Rename('T2'), then the row T2 read again with Get (StoredTemp), before any Insert or Modify.
    local procedure RenameStored(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        Observer.Observe('read', T."No.");
        T.Rename('T2');
        Probe.StoredTemp(Observer, T, 'T2');
    end;

    [Test]
    procedure T1_FindLess()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        Clear(T);
        T."No." := 'T5';
        T.Find('<');
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T1_FindGreater()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        Clear(T);
        T."No." := 'T0';
        T.Find('>');
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T1_NextWithoutFindSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.Get('T0');
        T.Next();
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T1_RecordRefFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        RR: RecordRef;
    begin
        SeedTempRows(T, false);
        Clear(T);
        RR.GetTable(T);
        RR.Field(1).SetRange('T1');
        RR.FindFirst();
        RR.SetTable(T);
        T.Reset();
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure T1_RecordRefGet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        RR: RecordRef;
        Id: RecordId;
    begin
        SeedTempRows(T, false);
        T.Get('T1');
        Id := T.RecordId;
        Clear(T);
        RR.GetTable(T);
        RR.Get(Id);
        RR.SetTable(T);
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure R1d_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.SetRange("No.", 'T1');
        T.FindFirst();
        T.SetRange("No.");
        RenameStored(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure R1d_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.FindSet();
        T.Next();
        RenameStored(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure R1d_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.SetRange("No.", 'T1');
        T.FindLast();
        T.SetRange("No.");
        RenameStored(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure R1d_GetBySystemIdGiven()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, true);
        Clear(T);
        T.GetBySystemId('{00000000-0000-0000-0000-0000000000C1}');
        RenameStored(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // Controls: the T1 form and R1d after Get, as in BlobInsertUnloadedTemp.al.
    [Test]
    procedure Control_T1_Get()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.Get('T1');
        RenameInsert(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Control_R1d_Get()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.Get('T1');
        RenameStored(Observer, T);
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    // Review round 2 of corpus pull request 1676: every read in every observed form.
    // The read: lands on T1 (GetBySystemIdNull lands on T0, the first row, as all rows keep a null SystemId).
    local procedure ReadBy(var T: Record "LT BIU Row" temporary; How: Text)
    var
        RR: RecordRef;
        NullGuid: Guid;
        Id: RecordId;
    begin
        case How of
            'FindMinus':
                begin
                    T.SetRange("No.", 'T1');
                    T.Find('-');
                    T.SetRange("No.");
                end;
            'FindPlus':
                begin
                    T.SetRange("No.", 'T1');
                    T.Find('+');
                    T.SetRange("No.");
                end;
            'FindEquals':
                begin
                    Clear(T);
                    T."No." := 'T1';
                    T.Find('=');
                end;
            'FindLess':
                begin
                    Clear(T);
                    T."No." := 'T5';
                    T.Find('<');
                end;
            'FindGreater':
                begin
                    Clear(T);
                    T."No." := 'T0';
                    T.Find('>');
                end;
            'NextWithoutFindSet':
                begin
                    T.Get('T0');
                    T.Next();
                end;
            'FindSetNext':
                begin
                    T.FindSet();
                    T.Next();
                end;
            'FindLast':
                begin
                    T.SetRange("No.", 'T1');
                    T.FindLast();
                    T.SetRange("No.");
                end;
            'FindSetNoNext':
                begin
                    T.SetRange("No.", 'T1');
                    T.FindSet();
                    T.SetRange("No.");
                end;
            'GetBySystemIdNull':
                begin
                    Clear(T);
                    T.GetBySystemId(NullGuid);
                end;
            'GetBySystemIdGiven':
                begin
                    Clear(T);
                    T.GetBySystemId('{00000000-0000-0000-0000-0000000000C1}');
                end;
            'RecordRefFindFirst':
                begin
                    Clear(T);
                    RR.GetTable(T);
                    RR.Field(1).SetRange('T1');
                    RR.FindFirst();
                    RR.SetTable(T);
                    T.Reset();
                end;
            'RecordRefFindSet':
                begin
                    Clear(T);
                    RR.GetTable(T);
                    RR.Field(1).SetRange('T1');
                    RR.FindSet();
                    RR.SetTable(T);
                    T.Reset();
                end;
            'RecordRefGet':
                begin
                    T.Get('T1');
                    Id := T.RecordId;
                    Clear(T);
                    RR.GetTable(T);
                    RR.Get(Id);
                    RR.SetTable(T);
                end;
        end;
    end;

    // T0, T5 and T1, in this order, so the record holds T1 from its Insert: Find('=') with the key not set first.
    local procedure SeedTempRowsT1Last(var T: Record "LT BIU Row" temporary)
    begin
        T.Reset();
        T.DeleteAll();
        AddRow(T, 'T0', 'zero', '', false);
        AddRow(T, 'T5', 'five', '', false);
        AddRow(T, 'T1', 'mem', '', false);
    end;

    // R1 after the read: Rename('T2'), then the record's own Blobs (HasValue, text, Length), CalcFields, and the same again.
    local procedure RenameReads(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        Probe: Codeunit "LT BIU Probe";
    begin
        Observer.Observe('read', T."No.");
        T.Rename('T2');
        Probe.Own(Observer, T);
        Observer.Observe('len', StrSubstNo('body=%1 raw=%2 ext=%3', T.Body.Length(), T.Raw.Length(), T.Ext.Length()));
        T.CalcFields(Body, Raw, Ext);
        Observer.Observe('calc_body', Probe.ShowBody(T));
        Observer.Observe('calc_raw', Probe.ShowRaw(T));
        Observer.Observe('calc_ext', Probe.ShowExt(T));
        Observer.Observe('calc_len', StrSubstNo('body=%1 raw=%2 ext=%3', T.Body.Length(), T.Raw.Length(), T.Ext.Length()));
    end;

    local procedure R1dCell(var Observer: Codeunit "Probe Observer"; How: Text)
    var
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        ReadBy(T, How);
        RenameStored(Observer, T);
    end;

    local procedure R1Cell(var Observer: Codeunit "Probe Observer"; How: Text; GivenIds: Boolean)
    var
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, GivenIds);
        ReadBy(T, How);
        RenameReads(Observer, T);
    end;

    [Test]
    procedure R1d_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindMinus');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindPlus');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindEquals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindEquals');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindLess()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindLess');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindGreater()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindGreater');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_NextWithoutFindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'NextWithoutFindSet');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_RecordRefFindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'RecordRefFindFirst');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_RecordRefGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'RecordRefGet');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_GetBySystemIdNull()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'GetBySystemIdNull');
#if BC28PLUS
        Observer.Expect('read', 'T0');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'FindSetNext', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_FindLast()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'FindLast', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_FindLess()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'FindLess', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_FindGreater()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'FindGreater', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_NextWithoutFindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'NextWithoutFindSet', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_GetBySystemIdGiven()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'GetBySystemIdGiven', true);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_RecordRefFindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'RecordRefFindFirst', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1_RecordRefGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1Cell(Observer, 'RecordRefGet', false);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('calc_body', 'hasValue=No text=[]');
        Observer.Expect('calc_raw', 'hasValue=No text=[]');
        Observer.Expect('calc_ext', 'hasValue=No text=[]');
        Observer.Expect('calc_len', 'body=0 raw=0 ext=0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    // The three more reads, in the T1 form and in R1d.
    [Test]
    procedure T1_FindEqualsKeyNotSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRowsT1Last(T);
        T.Find('=');
        RenameInsert(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure T1_FindSetNoNext()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        ReadBy(T, 'FindSetNoNext');
        RenameInsert(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure T1_RecordRefFindSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        ReadBy(T, 'RecordRefFindSet');
        RenameInsert(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('own_body', 'hasValue=Yes text=[]');
        Observer.Expect('own_raw', 'hasValue=Yes text=[]');
        Observer.Expect('own_ext', 'hasValue=Yes text=[]');
        Observer.Expect('len', 'body=3 raw=7 ext=7');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindEqualsKeyNotSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRowsT1Last(T);
        T.Find('=');
        RenameStored(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_FindSetNoNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'FindSetNoNext');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure R1d_RecordRefFindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        R1dCell(Observer, 'RecordRefFindSet');
#if BC28PLUS
        Observer.Expect('read', 'T1');
        Observer.Expect('before', 'body=Yes raw=Yes ext=Yes');
        Observer.Expect('stored_body', 'hasValue=No text=[]');
        Observer.Expect('stored_raw', 'hasValue=No text=[]');
        Observer.Expect('stored_ext', 'hasValue=No text=[]');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
