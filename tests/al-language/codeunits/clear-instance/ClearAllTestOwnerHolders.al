// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Line", "CTO Fmt", "CTO Leaf", "CTO Same Temp Store" and
//   "CTO TN Store" (ClearAllTempStoreObjects.al and ClearAllTempStoreTableNoStore.al); the "CTW ..." objects of these files
// Facts: see ClearAllTestOwnerStores.al. Stores with a second holder, the setup storage, the all-kinds store and the
//   non-test owners.

codeunit 62626 "CTW KA Store" implements "CTW IState"
{
    var
        TempEntry: Record "CTO Entry" temporary;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']');
    end;

    procedure Share(var T: Record "CTO Entry" temporary)
    begin
        T.Copy(TempEntry, true);
    end;
}

codeunit 62627 "CTW KC Store" implements "CTW IState"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        LblC: Label 'cmt', Comment = 'a comment';
        LblL: Label 'lck', Locked = true;
        LblM: Label 'max', MaxLength = 10;
        LblCL: Label 'cl', Comment = 'c', Locked = true;
        LblP: Label 'plain';

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' lbl=' + LblC + ',' + LblL + ',' + LblM + ',' + LblCL + ',' + LblP);
    end;

    procedure Share(var T: Record "CTO Entry" temporary)
    begin
        T.Copy(TempEntry, true);
    end;
}

codeunit 62628 "CTW Holder"
{
    var
        A: Codeunit "CTW KA Store";
        K: Codeunit "CTW KC Store";

    procedure SetA(var S: Codeunit "CTW KA Store")
    begin
        A := S;
    end;

    procedure SetC(var S: Codeunit "CTW KC Store")
    begin
        K := S;
    end;

    procedure StateA(): Text
    begin
        exit(A.State());
    end;

    procedure StateC(): Text
    begin
        exit(K.State());
    end;
}

codeunit 62654 "CTW Setup Storage"
{
    var
        TempIntegerStoredTables: Record "Integer" temporary;
        Assert: Codeunit "CTW Assert";
        TableBackupErr: Label 'Table %1 already added to backup', Comment = '%1 = Table Caption';
        OnlyOneEntryAllowedErr: Label 'Setup table with only one entry is allowed';
        CompositePrimaryKeyErr: Label 'Composite primary key is not allowed';
        RecordRefStorage: array[100] of RecordRef;

    procedure Save(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        if TempIntegerStoredTables.Get(TableId) then
            Error(TableBackupErr, TableId);

        RecRef.Open(TableId);
        Assert.AreEqual(1, RecRef.Count, OnlyOneEntryAllowedErr);
        RecRef.Find();
        TempIntegerStoredTables.Number := TableId;
        TempIntegerStoredTables.Insert(true);
        RecordRefStorage[TempIntegerStoredTables.Count] := RecRef;
    end;

    procedure Restore()
    var
        Source: RecordRef;
        Destination: RecordRef;
        Index: Integer;
        I: Integer;
    begin
        Index := TempIntegerStoredTables.Count();
        while Index > 0 do begin
            Source := RecordRefStorage[Index];
            Destination.Open(Source.Number);
            for I := 1 to Source.FieldCount do
                if Source.FieldIndex(I).Class = FieldClass::Normal then
                    Destination.Field(Source.FieldIndex(I).Number).Value(Source.FieldIndex(I).Value);
            Destination.Modify();
            Destination.Close();
            Index -= 1;
        end;
    end;

    procedure State(): Text
    var
        T: Text;
        I: Integer;
    begin
        T := 'stored=' + Format(TempIntegerStoredTables.Count());
        for I := 1 to 2 do
            if RecordRefStorage[I].Number() = 0 then
                T += ' rr=closed'
            else
                T += ' rr=' + Format(RecordRefStorage[I].Number()) + ':' + Format(RecordRefStorage[I].Field(2).Value);
        exit(T);
    end;
}

codeunit 62629 "CTW M Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        LblC: Label 'cmt', Comment = 'a comment';
        LblL: Label 'lck', Locked = true;
        LblM: Label 'max', MaxLength = 10;
        LblCL: Label 'cl', Comment = 'c', Locked = true;
        LblP: Label 'plain';
        Sub: Codeunit "CTW Plain Sub";
        Num: Integer;
        LiC: List of [Code[20]];
        LiI: List of [Integer];
        LiD: List of [Decimal];
        DiT: Dictionary of [Text, Text];
        DiL: Dictionary of [Integer, List of [Text]];
        Dec: array[3] of Decimal;
        Cod: array[3] of Code[10];
        Bol: array[3] of Boolean;
        Txt: array[3] of Text[10];
        RecArr: array[2] of Record "CTO Line";
        TempArr: array[2] of Record "CTO Entry" temporary;
        I22: array[2, 2] of Integer;
        CuArr: array[2] of Codeunit "CTO Leaf";
        RR: array[3] of RecordRef;
        Dlg: Dialog;
        RId: RecordId;
        DF: DateFormula;
        EI: ErrorInfo;
        JT: JsonToken;
        Nt: Notification;
        V: Variant;
        OutS: OutStream;
        Blb: Record "CTW Blob" temporary;
        Pg: Page "CTW Page";
        Rp: Report "CTW Report";
        Qr: Query "CTW Query";
        RRS: RecordRef;
        TB: TextBuilder;
        Tn: Codeunit "CTW TN Sub";
        Deep: Codeunit "CTW D1";

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
        Inner: List of [Text];
        I: Integer;
        FR: FieldRef;
        Setup: Record "CTW Setup";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Sub.Fill();
        Num := 5;
        Clear(LiC);
        Clear(LiI);
        Clear(LiD);
        Clear(DiT);
        Clear(DiL);
        LiC.Add('A');
        LiI.Add(1);
        LiD.Add(1.5);
        DiT.Add('k', 'v');
        Inner.Add('x');
        DiL.Add(1, Inner);
        Dec[2] := 1.5;
        Cod[2] := 'ABC';
        Bol[2] := true;
        Txt[2] := 'txt';
        RecArr[2].SetRange(Qty, 5);
        RecArr[2]."Code" := 'LN';
        TempArr[2].Reset();
        TempArr[2].DeleteAll();
        if Rows then
            Fmt.FillEntry(TempArr[2], 2);
        Fmt.DirtyEntry(TempArr[2]);
        I22[2, 2] := 8;
        CuArr[2].SetN(6);
        Clear(RR);
        RR[1].Open(Database::"CTO Entry", true);
        for I := 1 to 2 do begin
            RR[1].Init();
            RR[1].Field(1).Value := I;
            RR[1].Insert();
        end;
        RR[2].Open(Database::"CTW Setup");
        FR := RR[2].Field(1);
        FR.SetRange('K');
        Setup.K := 'RID';
        RId := Setup.RecordId();
        Evaluate(DF, '<1D>');
        EI.Message('boom');
        JT.ReadFrom('{"a":1}');
        Nt.Message('note');
        V := 42;
        Blb.DeleteAll();
        Blb.Insert();
        Blb.Content.CreateOutStream(OutS);
        Qr.SetRange(K, 'K');
        Clear(RRS);
        RRS.Open(Database::"CTW Setup");
        TB.Clear();
        TB.Append('tb');
        Tn.Fill();
        Num := 5;
        Deep.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' lbl=' + LblC + ',' + LblL + ',' + LblM + ',' + LblCL + ',' + LblP +
            ' sub=' + Sub.State() + ' num=' + Format(Num) +
            ' li=' + Format(LiC.Count()) + ',' + Format(LiI.Count()) + ',' + Format(LiD.Count()) + ',' + Format(DiT.Count()) + ',' + Format(DiL.Count()) +
            ' dec=' + Format(Dec[2], 0, 9) + ' cod=' + Cod[2] + ' bol=' + Format(Bol[2]) + ' txt=' + Txt[2] + ' rec=' + RecArr[2].GetFilters() + '/' + RecArr[2]."Code" + ' tarr=[' + Fmt.EntryState(TempArr[2]) + '] i22=' + Format(I22[2, 2]) + ' cu=' + Format(CuArr[2].GetN()) +
            ' rr=' + Ref(RR[1]) + ';' + Ref(RR[2]) + ';' + Ref(RR[3]) +
            ' rid=' + Format(RId) + ' df=' + Format(DF) + ' ei=' + EI.Message() + ' jt=' + Json() + ' nt=' + Nt.Message() + ' v=' + Format(V) + ' out=' + Wr() + ' blob=' + Format(Blb.Count()) + ' qr=' + Qr.GetFilter(K) + ' rrs=' + Format(RRS.Number()) + ' tb=' + TB.ToText() +
            ' tn=' + Tn.State() +
            ' deep=' + Deep.State());
    end;

    local procedure Ref(var R: RecordRef): Text
    begin
        if R.Number() = 0 then
            exit('closed');
        exit(Format(R.Number()) + ':' + Format(R.Count()) + ':' + R.GetFilters());
    end;

    local procedure Json(): Text
    var
        T: Text;
    begin
        if not TryJson(T) then
            exit('err');
        exit(T);
    end;

    [TryFunction]
    local procedure TryJson(var T: Text)
    begin
        JT.WriteTo(T);
    end;

    local procedure Wr(): Text
    begin
        if TryWr() then
            exit('ok');
        exit('err');
    end;

    [TryFunction]
    local procedure TryWr()
    begin
        OutS.WriteText('w');
    end;
}

codeunit 62630 "CTW A Owner"
{
    var
        Store: Codeunit "CTW A Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62633 "CTW C Owner"
{
    var
        Store: Codeunit "CTW C Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62636 "CTW E Owner"
{
    var
        Store: Codeunit "CTW E1 Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62639 "CTW F Owner"
{
    var
        Store: Codeunit "CTW F Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62641 "CTW G Owner"
{
    var
        Store: Codeunit "CTW G Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62644 "CTW GR Owner"
{
    var
        Store: Codeunit "CTW GR Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62646 "CTW H Owner"
{
    var
        Store: Codeunit "CTW H Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62656 "CTW M Plain Owner"
{
    var
        Store: Codeunit "CTW M Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62659 "CTW M Normal Owner"
{
    Subtype = Normal;

    var
        Store: Codeunit "CTW M Store";
        Cnt: Integer;

    trigger OnRun()
    begin
    end;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62661 "CTW M TableNo Owner"
{
    TableNo = "CTO Entry";

    var
        Store: Codeunit "CTW M Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}

codeunit 62664 "CTW M SI Owner"
{
    SingleInstance = true;

    var
        Store: Codeunit "CTW M Store";
        Cnt: Integer;

    procedure Go(var Before: Text; var After: Text)
    begin
        Store.Prepare(true);
        Cnt := 7;
        Before := Store.State() + ' cnt=' + Format(Cnt);
        ClearAll();
        After := Store.State() + ' cnt=' + Format(Cnt);
    end;
}
