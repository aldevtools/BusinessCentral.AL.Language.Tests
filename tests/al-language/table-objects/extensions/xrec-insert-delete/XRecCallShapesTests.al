// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecCallShapesObjects.al (96927-96930)
// Probe (al-runner issue 6924, review of runner PR 10280): three shapes next to the xRec insert/delete cells of this folder.
//   Sid_*: Rec.Modify() and Rec.Modify(true) inside an insert trigger (the extension's OnBeforeInsert, the table's OnInsert, an
//     OnBeforeInsertEvent subscriber) of Insert(true) of NEW, by the source of the variable's buffer before Init: a fresh variable,
//     its own Insert, Get of a row another variable inserted in the same test, Get of a committed row, Get and its own Modify, Get
//     and its own Rename, Get without Init, FindFirst, a Get that finds nothing, := and Copy of another variable, TransferFields,
//     Get then Clear, Init and assigns only, Get then Reset. Every trigger and subscriber logs how Rec.SystemId and xRec.SystemId
//     relate to the ids of the test (null; src = the row the buffer came from; oth = the row another variable inserted; new = an
//     id that is none of these; x=r: xRec's id equals Rec's). Also Modify(true), Delete(true) and Rename after Get only, after Get
//     and the variable's own Modify, and after the variable's own Insert.
//   Flt_*: inside OnModify (also OnInsert, OnDelete, OnRename and the extension's OnBeforeModify), Rec.SetRange(V, 'a'), a read of
//     xRec's filters (F1), an act on Rec, Rec.SetRange(V, 'b') and a second read (F2); with _ReadAfterAct also a read right after
//     the act (Fa); with _NoFirstRead without F1. Readers: xRec.GetFilters, another record's CopyFilters(xRec), a by-value
//     parameter, Copy(xRec), RecordRef.GetTable(xRec), := xRec; controls on Rec: a by-value parameter, := Rec, Rec.GetFilters.
//     Acts: none, SetCurrentKey, Reset, FilterGroup(2) + SetRange + FilterGroup(0), SetFilter, CopyFilters from another record.
//     In OnInsert, OnDelete and the extension's OnBeforeInsert and OnBeforeDelete also the acts LockTable (then Rec.GetFilters as a
//     control) and FilterGroup(2) without switching back: reads of xRec's and Rec's filters and FilterGroup() in group 2, then again
//     after Rec.FilterGroup(0).
//   Flt_{TabM,ExtBM,ExtAM,SubBM,SubAM}_*FilterGroup*: Modify(true), reads in the table's OnModify, the extension's OnBeforeModify
//     and OnAfterModify, and the xRec parameter of the OnBeforeModifyEvent and OnAfterModifyEvent subscribers: xRec's and Rec's
//     GetFilters, FilterGroup() and GetFilter(V). Filters set in the trigger (SetRange 'a', FilterGroup(2), SetRange 'b'; read in
//     group 2, then after FilterGroup(0)), or set on the variable before Modify(true) (the same, or left with FilterGroup(0)
//     before Modify); controls with SetRange in group 0 only.
//   Chain_*: a trigger (the table's OnInsert, OnModify, OnDelete, OnRename, the extension's OnBefore triggers) calls ProcA on Rec,
//     ProcA reads xRec and calls ProcB on Rec, ProcB returns xRec; each call qualified (Rec.ProcA()) or not (ProcA()).
// Facts:
//   - SystemId in the triggers: on Insert(true) Rec has a new id in every insert trigger and subscriber; xRec.SystemId is null
//     after Init, and the buffer's old id (src) without Init. On Modify(true), Delete(true) and Rename, Rec.SystemId and
//     xRec.SystemId (the trigger's xRec, the event's xRec parameter and a table procedure called on Rec from a subscriber) are
//     the stored row's id, after Get only, after Get and the variable's own Modify and after the variable's own Insert.
//   - Rec.Modify() or Rec.Modify(true) in the extension's OnBeforeInsert, the table's OnInsert or an OnBeforeInsertEvent
//     subscriber raises "You cannot change the value of the SystemId field." (code 19@1438) when the variable held a non-null
//     SystemId before Init: its own Insert, Get (also of a committed row, also without Init), Get and its own Modify, Get and its
//     own Rename, FindFirst, := or Copy of another variable, Get then Reset. It raises "The XCS Row does not exist." (code
//     DB:RecordNotFound) when the variable's SystemId was null before Init: a fresh variable, a Get that finds nothing, Get then
//     Clear, Init and assigns only, and TransferFields from another variable on BC 28 and 29. TransferFields on BC 27 leaves the
//     id null too, but raises the SystemId error. The same in all three positions. Modify(true) first runs the OnBeforeModifyEvent
//     subscriber, the extension's OnBeforeModify and the table's OnModify, with xRec.SystemId = Rec.SystemId = the new id.
//   - xRec's filters are Rec's filters at the moment of the read, for every reader that copies filters: xRec.GetFilters,
//     CopyFilters(xRec) into another record, Copy(xRec) and RecordRef.GetTable(xRec). After SetCurrentKey or a SetRange in
//     filter group 2 they still show 'V: a'; after Reset ''; after SetFilter 'V: s*'; after CopyFilters from another record
//     'K: K1'; after the second SetRange 'V: b' ('K: K1, V: b' after CopyFilters). A first read changes nothing. A by-value
//     parameter and := carry no filters, for xRec and for Rec alike. The same in OnInsert, OnDelete, OnRename and the
//     extension's OnBeforeModify.
//   - In OnInsert, OnDelete and the extension's OnBeforeInsert and OnBeforeDelete: after Rec.LockTable and SetRange 'b', xRec's
//     and Rec's filters are 'V: b'. After Rec.FilterGroup(2) and SetRange 'b', xRec.FilterGroup() is 2 like Rec's and both read
//     'V: b' (the filters of group 2); after Rec.FilterGroup(0) both read 'V: a' and xRec.FilterGroup() is 0.
//   - In OnModify, the extension's OnBeforeModify and OnAfterModify and the OnBeforeModifyEvent and OnAfterModifyEvent subscribers'
//     xRec parameter: xRec's filters and filter group are Rec's at the read, also when the variable's filters were set before
//     Modify(true). In group 2 both read 'V: b', FilterGroup() 2, GetFilter(V) 'b'; after Rec.FilterGroup(0) (in the trigger or
//     before Modify) both read 'V: a', 0, 'a'; the group-0 controls read 'V: b', 0, 'b'. A FilterGroup(0) in the trigger leaves
//     the variable in group 0 after Modify.
//   - In every trigger, ProcA called on Rec and ProcB called on Rec from ProcA see the trigger's xRec (the record at the call:
//     'NEW/buf' on Insert, 'OLD/buf' on Modify, Delete and Rename), qualified or not.
// BC versions: 27, 28, 29 (measured on local BC 27.5, 28.5 and 29.0: the same values, except the TransferFields cell, guarded by BC28PLUS)

codeunit 96931 "XCS Call Shapes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XCS Log";

    // A clean table with the row OLD (V 'sto') inserted by another variable; the log is off.
    local procedure Start(var Other: Record "XCS Row")
    begin
        Log.Reset('', '', 0);
        Other.DeleteAll(false);
        Other.Init();
        Other.K := 'OLD';
        Other.V := 'sto';
        Other.Insert(false);
    end;

    // Insert(true) of NEW (V 'buf') from a variable whose buffer came from source Src; the act Act runs at position Pos.
    // Src: 1 a fresh variable, 2 the variable's own Insert of OLD2, 3 Get of OLD (inserted by another variable in this test),
    //   4 Get of OLD after Commit, 5 Get of OLD and the variable's own Modify, 6 Get of OLD and the variable's own Rename to OLDR,
    //   7 Get of OLD without Init, 8 FindFirst (finds OLD), 9 a Get that finds nothing, 10 := of the other variable, 11 Copy of the
    //   other variable, 12 TransferFields from the other variable, 13 Get of OLD then Clear, 14 Init and assigns only (no database
    //   call), 15 Get of OLD then Reset. Every source but 7 calls Init before the key is set.
    local procedure RunIns(Src: Integer; Pos: Text; Act: Integer; var Observer: Codeunit "Probe Observer")
    var
        Other: Record "XCS Row";
        Row: Record "XCS Row";
    begin
        Start(Other);
        case Src of
            2:
                begin
                    Row.Init();
                    Row.K := 'OLD2';
                    Row.V := 'own';
                    Row.Insert(false);
                end;
            3, 7:
                Row.Get('OLD');
            4:
                begin
                    Commit();
                    Row.Get('OLD');
                end;
            5:
                begin
                    Row.Get('OLD');
                    Row.V := 'm';
                    Row.Modify(false);
                end;
            6:
                begin
                    Row.Get('OLD');
                    Row.Rename('OLDR');
                end;
            8:
                Row.FindFirst();
            9:
                if Row.Get('NONE') then;
            10:
                Row := Other;
            11:
                Row.Copy(Other);
            12:
                Row.TransferFields(Other);
            13:
                begin
                    Row.Get('OLD');
                    Clear(Row);
                end;
            14:
                begin
                    Row.Init();
                    Row.K := 'X';
                    Row.V := 'x';
                end;
            15:
                begin
                    Row.Get('OLD');
                    Row.Reset();
                end;
        end;
        if Src in [1, 9, 14] then
            Log.SetIds(Other.SystemId, Other.SystemId)
        else
            Log.SetIds(Row.SystemId, Other.SystemId);
        Observer.Observe('buffer id after source', Log.Rel(Row.SystemId));
        if Src <> 7 then
            Row.Init();
        Row.K := 'NEW';
        Row.V := 'buf';
        Observer.Observe('buffer id before insert', Log.Rel(Row.SystemId));
        Log.Reset('sid', Pos, Act);
        asserterror InsertThenStop(Row);
        Observer.ObserveError('insert');
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    local procedure InsertThenStop(var Row: Record "XCS Row")
    var
        Stored: Record "XCS Row";
    begin
        Row.Insert(true);
        Stored.Get('NEW');
        Log.Add('stored=' + Log.Rel(Stored.SystemId) + ' var=' + Log.Rel(Row.SystemId));
        Error('no error');
    end;

    // Modify(true) (Op 1), Delete(true) (Op 2) or Rename('REN') (Op 3) with V 'buf' in the buffer, on a variable whose buffer came
    // from Src: 1 Get of OLD, 2 Get of OLD and the variable's own Modify, 3 the variable's own Insert of OWN.
    local procedure RunOp(Op: Integer; Src: Integer; var Observer: Codeunit "Probe Observer")
    var
        Other: Record "XCS Row";
        Row: Record "XCS Row";
    begin
        Start(Other);
        case Src of
            1:
                Row.Get('OLD');
            2:
                begin
                    Row.Get('OLD');
                    Row.V := 'm';
                    Row.Modify(false);
                end;
            3:
                begin
                    Row.Init();
                    Row.K := 'OWN';
                    Row.V := 'sto';
                    Row.Insert(false);
                end;
        end;
        Log.SetIds(Row.SystemId, Other.SystemId);
        Row.V := 'buf';
        Log.Reset('sid', '', 0);
        asserterror OpThenStop(Row, Op);
        Observer.ObserveError('op');
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    local procedure OpThenStop(var Row: Record "XCS Row"; Op: Integer)
    begin
        case Op of
            1:
                Row.Modify(true);
            2:
                Row.Delete(true);
            3:
                Row.Rename('REN');
        end;
        Log.Add('after=' + Log.Rel(Row.SystemId));
        Error('no error');
    end;

    // The operation whose trigger holds position Pos, on OLD (V 'sto' stored, 'buf' in the buffer); for an insert position NEW
    // (V 'buf') from an Init'ed variable.
    local procedure RunPosOp(Pos: Text)
    var
        Row: Record "XCS Row";
    begin
        case Pos of
            'T.I', 'E.BI':
                begin
                    Row.Init();
                    Row.K := 'NEW';
                    Row.V := 'buf';
                    Row.Insert(true);
                end;
            'T.M', 'E.BM':
                begin
                    Row.Get('OLD');
                    Row.V := 'buf';
                    Row.Modify(true);
                end;
            'T.D', 'E.BD':
                begin
                    Row.Get('OLD');
                    Row.V := 'buf';
                    Row.Delete(true);
                end;
            'T.R', 'E.BR':
                begin
                    Row.Get('OLD');
                    Row.V := 'buf';
                    Row.Rename('REN');
                end;
        end;
    end;

    local procedure RunFlt(Pos: Text; Reader: Integer; Act: Integer; Read1: Boolean; ReadAfterAct: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Other: Record "XCS Row";
    begin
        Start(Other);
        Log.Reset('flt', Pos, Act);
        Log.SetFilterReads(Reader, Read1, ReadAfterAct);
        RunPosOp(Pos);
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    local procedure RunChain(Pos: Text; QualA: Boolean; QualB: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Other: Record "XCS Row";
    begin
        Start(Other);
        Log.Reset('chain', Pos, 0);
        Log.SetChain(QualA, QualB);
        RunPosOp(Pos);
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    // Modify(true) of OLD (V 'buf' in the buffer) in mode 'fg' with shape Shape at position Pos. Shapes 1-3 set Rec's filters in the
    // trigger: 1 SetRange 'a', FilterGroup(2), SetRange 'b', read in group 2, then FilterGroup(0) and read again; 2 the same but
    // FilterGroup(0) before the only read; 3 SetRange 'a', SetRange 'b' in group 0 (control). Shapes 4-6 set the filters on the
    // variable before Modify(true): 4 SetRange 'a', FilterGroup(2), SetRange 'b' (read in group 2, then FilterGroup(0) in the
    // trigger and read again); 5 the same, then FilterGroup(0) before Modify; 6 SetRange 'b' in group 0 (control). After Modify
    // the log gets the variable's filters and filter group (C=).
    local procedure RunFg(Pos: Text; Shape: Integer; var Observer: Codeunit "Probe Observer")
    var
        Other: Record "XCS Row";
        Row: Record "XCS Row";
    begin
        Start(Other);
        Row.Get('OLD');
        Row.V := 'buf';
        if Shape in [4, 5] then begin
            Row.SetRange(V, 'a');
            Row.FilterGroup(2);
            Row.SetRange(V, 'b');
            if Shape = 5 then
                Row.FilterGroup(0);
        end;
        if Shape = 6 then
            Row.SetRange(V, 'b');
        Log.Reset('fg', Pos, Shape);
        Row.Modify(true);
        Log.Add('C=' + Row.GetFilters() + ' CG=' + Format(Row.FilterGroup()));
        Observer.Observe('log', Log.Dump());
        Log.Reset('', '', 0);
    end;

    [Test]
    procedure Sid_Ins_Fresh_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, '', 0, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_Fresh_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(1, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnInsert_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(2, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetOther_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(3, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetCommitted_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(4, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetModify_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(5, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_OwnRename_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(6, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, '', 0, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'no error');
        Observer.Expect('insert|code', 'Dialog');
        Observer.Expect('log', 'S.BI r=new x=src ; E.BI r=new x=src ; T.I r=new x=src ; stored=new var=new');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_ExtBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'E.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; E.BI r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_ExtBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'E.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; E.BI r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; E.BI r=new x=src ; T.I r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_TabI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'T.I', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; E.BI r=new x=src ; T.I r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_SubBI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'S.BI', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNoInit_SubBI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(7, 'S.BI', 2, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'src');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=src ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r ; E.BM r=new x=new x=r ; T.M r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_FindFirst_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(8, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetNotFound_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(9, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_AssignOther_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(10, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_CopyOther_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(11, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_TransferFields_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(12, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
#if BC28PLUS
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
#else
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
#endif
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetClear_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(13, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_InitOnly_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(14, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'null');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'The XCS Row does not exist. Identification fields and values: K=''NEW''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ins_GetReset_TabI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunIns(15, 'T.I', 1, Observer);
        Observer.Expect('buffer id after source', 'src');
        Observer.Expect('buffer id before insert', 'null');
        Observer.Expect('insert|text', 'You cannot change the value of the SystemId field.\\Table: XCS Row\\Identification fields and values:\K=''NEW''');
        Observer.Expect('insert|code', '19@1438');
        Observer.Expect('log', 'S.BI r=new x=null ; E.BI r=new x=null ; T.I r=new x=null ; S.BM r=new x=new x=r ; S.BM.rp r=new x=new x=r');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Mod_GetOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(1, 1, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BM r=src x=src x=r ; S.BM.rp r=src x=src x=r ; E.BM r=src x=src x=r ; T.M r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Mod_GetModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(1, 2, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BM r=src x=src x=r ; S.BM.rp r=src x=src x=r ; E.BM r=src x=src x=r ; T.M r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Mod_OwnInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(1, 3, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BM r=src x=src x=r ; S.BM.rp r=src x=src x=r ; E.BM r=src x=src x=r ; T.M r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Del_GetOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(2, 1, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BD r=src x=src x=r ; E.BD r=src x=src x=r ; T.D r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Del_GetModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(2, 2, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BD r=src x=src x=r ; E.BD r=src x=src x=r ; T.D r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Del_OwnInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(2, 3, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BD r=src x=src x=r ; E.BD r=src x=src x=r ; T.D r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ren_GetOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(3, 1, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BR r=src x=src x=r ; S.BR.rp r=src x=src x=r ; E.BR r=src x=src x=r ; T.R r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ren_GetModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(3, 2, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BR r=src x=src x=r ; S.BR.rp r=src x=src x=r ; E.BR r=src x=src x=r ; T.R r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Sid_Ren_OwnInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOp(3, 3, Observer);
        Observer.Expect('op|text', 'no error');
        Observer.Expect('op|code', 'Dialog');
        Observer.Expect('log', 'S.BR r=src x=src x=r ; S.BR.rp r=src x=src x=r ; E.BR r=src x=src x=r ; T.R r=src x=src x=r ; after=src');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 0, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 2, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 3, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 4, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 5, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 0, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 1, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 1, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 2, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa= ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 3, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 4, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: s* ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_GetFilters_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 1, 5, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=K: K1 ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 0, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 2, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 3, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 4, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 5, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 0, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 1, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 1, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 2, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa= ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 3, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 4, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: s* ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CopyFiltersTo_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 2, 5, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=K: K1 ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 0, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 1, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 2, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 3, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 4, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 5, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 0, false, false, Observer);
        Observer.Expect('log', 'F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 1, false, false, Observer);
        Observer.Expect('log', 'F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 1, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 2, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 3, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 4, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_ByValue_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 3, 5, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 0, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 2, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 3, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 4, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 5, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 0, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 1, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 1, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 2, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa= ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 3, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 4, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: s* ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Copy_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 4, 5, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=K: K1 ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 0, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 2, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 3, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 4, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 5, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 0, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 1, false, false, Observer);
        Observer.Expect('log', 'F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 1, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 2, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa= ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 3, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 4, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: s* ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecRef_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 5, 5, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=K: K1 ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 0, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 1, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_Reset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 2, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 3, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 4, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 5, true, false, Observer);
        Observer.Expect('log', 'F1= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_None_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 0, false, false, Observer);
        Observer.Expect('log', 'F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_SetCurrentKey_NoFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 1, false, false, Observer);
        Observer.Expect('log', 'F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 1, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 2, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 3, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 4, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_Assign_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 6, 5, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_None_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 0, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 1, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 2, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 3, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 4, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecByValue_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 7, 5, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_None_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 0, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 1, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 2, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 3, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 4, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecAssign_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 8, 5, true, true, Observer);
        Observer.Expect('log', 'F1= ; Fa= ; F2=');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_None_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 0, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_SetCurrentKey_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 1, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_Reset_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 2, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa= ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_FilterGroup2_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 3, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_SetFilter_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 4, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=V: s* ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_RecGetFilters_CopyFilters_ReadAfterAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.M', 9, 5, true, true, Observer);
        Observer.Expect('log', 'F1=V: a ; Fa=K: K1 ; F2=K: K1, V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabI_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.I', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabD_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.D', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabR_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.R', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BM', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabI_GetFilters_LockTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.I', 1, 6, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabI_GetFilters_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.I', 1, 7, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabD_GetFilters_LockTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.D', 1, 6, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabD_GetFilters_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('T.D', 1, 7, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBI_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BI', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBI_GetFilters_LockTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BI', 1, 6, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBI_GetFilters_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BI', 1, 7, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBD_GetFilters_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BD', 1, 1, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBD_GetFilters_LockTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BD', 1, 6, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBD_GetFilters_FilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFlt('E.BD', 1, 7, true, false, Observer);
        Observer.Expect('log', 'F1=V: a ; F2=V: b ; R2=V: b ; G2 x=2 r=2 ; F0=V: a ; R0=V: a ; G0 x=0 r=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_FilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_FilterGroup2_LeftBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_FilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CallerFilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CallerFilterGroup2_LeftBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_TabM_CallerFilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('T.M', 6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_FilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_FilterGroup2_LeftBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_FilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_CallerFilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_CallerFilterGroup2_LeftBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtBM_CallerFilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.BM', 6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_FilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_FilterGroup2_LeftBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_FilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_CallerFilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_CallerFilterGroup2_LeftBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_ExtAM_CallerFilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('E.AM', 6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_FilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_FilterGroup2_LeftBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_FilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_CallerFilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_CallerFilterGroup2_LeftBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubBM_CallerFilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.BM', 6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_FilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 1, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_FilterGroup2_LeftBeforeRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 2, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_FilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 3, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_CallerFilterGroup2_ReadInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 4, Observer);
        Observer.Expect('log', 'X=V: b XG=2 XV=b R=V: b RG=2 RV=b ; X0=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_CallerFilterGroup2_LeftBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 5, Observer);
        Observer.Expect('log', 'X=V: a XG=0 XV=a R=V: a RG=0 RV=a ; C=V: a CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Flt_SubAM_CallerFilterGroup0_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFg('S.AM', 6, Observer);
        Observer.Expect('log', 'X=V: b XG=0 XV=b R=V: b RG=0 RV=b ; C=V: b CG=0');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabI_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.I', true, true, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabI_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.I', true, false, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabI_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.I', false, true, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabI_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.I', false, false, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabM_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.M', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabM_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.M', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabM_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.M', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabM_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.M', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabD_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.D', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabD_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.D', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabD_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.D', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabD_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.D', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabR_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.R', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabR_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.R', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabR_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.R', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_TabR_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('T.R', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBI_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BI', true, true, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBI_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BI', true, false, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBI_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BI', false, true, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBI_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BI', false, false, Observer);
        Observer.Expect('log', 'T x=NEW/buf ; A x=NEW/buf ; PA NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBM_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BM', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBM_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BM', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBM_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BM', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBM_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BM', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBD_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BD', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBD_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BD', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBD_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BD', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBD_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BD', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBR_RecA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BR', true, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBR_RecA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BR', true, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBR_PlainA_RecB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BR', false, true, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure Chain_ExtBR_PlainA_PlainB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChain('E.BR', false, false, Observer);
        Observer.Expect('log', 'T x=OLD/buf ; A x=OLD/buf ; PA OLD/buf');
        Observer.Verify();
    end;
}
