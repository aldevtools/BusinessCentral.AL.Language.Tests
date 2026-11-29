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
//   BC 28 and later: the readings of a local BC 29.0.54011.57673 (Linux, W1, en-US session). BC 27.5: an observe round, not measured
//   yet.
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
    procedure T1_NextWithoutFindSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.Get('T0');
        T.Next();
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
    procedure R1d_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.FindSet();
        T.Next();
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
    procedure R1d_GetBySystemIdGiven()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, true);
        Clear(T);
        T.GetBySystemId('{00000000-0000-0000-0000-0000000000C1}');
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
    procedure Control_R1d_Get()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
    begin
        SeedTempRows(T, false);
        T.Get('T1');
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
}
