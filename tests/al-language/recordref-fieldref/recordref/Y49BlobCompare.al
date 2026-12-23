// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Probe: comparing two FieldRef values of a Blob field (and of Media / MediaSet fields) with <>, = and <.
// Shapes: a record copied into a variable and compared field by field through RecordRef.FieldIndex(..).Value (a "has the record changed"
// loop), a temporary copy compared with the stored row, rows with the same, other and no content, with and without CalcFields.
// Gap cycle 5, spec G5-07 (writer Y49). Object ids: table 92940, codeunit 92940.
// Fixtures used: Probe Observer (codeunit 69160).
// Does not compile (so not run here): two Variants compared (tests/must-not-compile/cases/0502-variant-comparison-operators.al), '<' and '>'
// between two FieldRef values (case 2556), Blob fields of two Record variables compared directly (case 2555).

table 92940 "LT Y49 Blob Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Bin; Blob) { }
        field(3; Txt; Text[20]) { }
        field(4; Pic; Media) { }
        field(5; Pics; MediaSet) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 92940 "LT Y49 Blob Compare"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT Y49 Blob Row";
    begin
        Row.DeleteAll();
        AddRow(1, 'abc');
        AddRow(2, 'abc');
        AddRow(3, 'xyz');
        AddRow(4, '');
    end;

    local procedure AddRow(Id: Integer; Content: Text)
    var
        Row: Record "LT Y49 Blob Row";
        OutS: OutStream;
    begin
        Row.Init();
        Row.Id := Id;
        Row.Txt := 'T' + Format(Id);
        if Content <> '' then begin
            Row.Bin.CreateOutStream(OutS);
            OutS.WriteText(Content);
        end;
        Row.Insert();
    end;

    local procedure WriteBin(var Row: Record "LT Y49 Blob Row"; Content: Text)
    var
        OutS: OutStream;
    begin
        Row.Bin.CreateOutStream(OutS);
        OutS.WriteText(Content);
    end;

    // Observes '<>|=' of the two FieldRef values, or the error when the comparison raises.
    local procedure ObsCmp(Name: Text; var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row"; FieldNo: Integer)
    var
        Res: Text;
    begin
        ClearLastError();
        if TryCmp(A, B, FieldNo, Res) then
            Observer.Observe(Name, Res)
        else begin
            Observer.Observe(Name, 'raised');
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryCmp(var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row"; FieldNo: Integer; var Res: Text)
    var
        RA: RecordRef;
        RB: RecordRef;
    begin
        RA.GetTable(A);
        RB.GetTable(B);
        Res := Format(RA.Field(FieldNo).Value <> RB.Field(FieldNo).Value) + '|' + Format(RA.Field(FieldNo).Value = RB.Field(FieldNo).Value);
    end;

    // The loop over every field by index, as a "has the record changed" check does.
    local procedure ObsHasDiff(Name: Text; var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row")
    var
        Res: Text;
    begin
        ClearLastError();
        if TryHasDiff(A, B, Res) then
            Observer.Observe(Name, Res)
        else begin
            Observer.Observe(Name, 'raised');
            Observer.ObserveError(Name);
        end;
    end;

    [TryFunction]
    local procedure TryHasDiff(var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row"; var Res: Text)
    var
        RA: RecordRef;
        RB: RecordRef;
        Index: Integer;
    begin
        RA.GetTable(A);
        RB.GetTable(B);
        Res := '';
        for Index := 1 to RA.FieldCount do
            if RA.FieldIndex(Index).Value <> RB.FieldIndex(Index).Value then
                Res += Format(RA.FieldIndex(Index).Number) + ';';
    end;

    [Test]
    procedure BlobCmp_FieldRef_CopyInVariable()
    var
        Rec: Record "LT Y49 Blob Row";
        X: Record "LT Y49 Blob Row";
    begin
        Seed();
        Rec.Get(1);
        X := Rec;
        ObsCmp('copy', Rec, X, 2);
        ObsHasDiff('copy loop', Rec, X);
        Rec.CalcFields(Bin);
        ObsCmp('copy calc rec only', Rec, X, 2);
        X.CalcFields(Bin);
        ObsCmp('copy calc both', Rec, X, 2);
        WriteBin(Rec, 'new');
        ObsCmp('copy rec written', Rec, X, 2);
        ObsHasDiff('copy rec written loop', Rec, X);
        Rec.Get(1);
        X := Rec;
        WriteBin(Rec, 'abc');
        ObsCmp('copy rec written same text', Rec, X, 2);
        Observer.Expect('copy', 'No|Yes');
        Observer.Expect('copy loop', '');
        Observer.Expect('copy calc rec only', 'Yes|No');
        Observer.Expect('copy calc both', 'No|Yes');
        Observer.Expect('copy rec written', 'Yes|No');
        Observer.Expect('copy rec written loop', '2;');
        Observer.Expect('copy rec written same text', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TempAgainstStored()
    var
        Stored: Record "LT Y49 Blob Row";
        Temp: Record "LT Y49 Blob Row" temporary;
    begin
        Seed();
        Stored.Get(1);
        Stored.CalcFields(Bin);
        Temp := Stored;
        Temp.Insert();
        Clear(Stored);
        Stored.Get(1);
        ObsCmp('temp vs stored', Temp, Stored, 2);
        ObsHasDiff('temp vs stored loop', Temp, Stored);
        Temp.Get(1);
        ObsCmp('temp got vs stored', Temp, Stored, 2);
        Temp.CalcFields(Bin);
        ObsCmp('temp calc only', Temp, Stored, 2);
        Stored.CalcFields(Bin);
        ObsCmp('both calc', Temp, Stored, 2);
        Clear(Temp);
        Temp.Reset();
        Temp.DeleteAll();
        Stored.Get(1);
        Temp.TransferFields(Stored);
        Temp.Insert();
        ObsCmp('transfer vs stored', Temp, Stored, 2);
        Observer.Expect('temp vs stored', 'No|Yes');
        Observer.Expect('temp vs stored loop', '');
        Observer.Expect('temp got vs stored', 'No|Yes');
        Observer.Expect('temp calc only', 'Yes|No');
        Observer.Expect('both calc', 'No|Yes');
        Observer.Expect('transfer vs stored', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_DifferentRows()
    var
        A: Record "LT Y49 Blob Row";
        B: Record "LT Y49 Blob Row";
    begin
        Seed();
        A.Get(1);
        B.Get(3);
        ObsCmp('1-3', A, B, 2);
        B.Get(2);
        ObsCmp('1-2', A, B, 2);
        B.Get(4);
        ObsCmp('1-4', A, B, 2);
        A.Get(4);
        ObsCmp('4-4', A, B, 2);
        A.Get(1);
        A.CalcFields(Bin);
        B.Get(3);
        B.CalcFields(Bin);
        ObsCmp('1-3 calc', A, B, 2);
        B.Get(2);
        B.CalcFields(Bin);
        ObsCmp('1-2 calc', A, B, 2);
        B.Get(4);
        B.CalcFields(Bin);
        ObsCmp('1-4 calc', A, B, 2);
        A.Get(4);
        A.CalcFields(Bin);
        ObsCmp('4-4 calc', A, B, 2);
        A.Get(1);
        A.CalcFields(Bin);
        B.Get(3);
        ObsCmp('1 calc-3', A, B, 2);
        Observer.Expect('1-3', 'No|Yes');
        Observer.Expect('1-2', 'No|Yes');
        Observer.Expect('1-4', 'Yes|No');
        Observer.Expect('4-4', 'No|Yes');
        Observer.Expect('1-3 calc', 'Yes|No');
        Observer.Expect('1-2 calc', 'No|Yes');
        Observer.Expect('1-4 calc', 'Yes|No');
        Observer.Expect('4-4 calc', 'No|Yes');
        Observer.Expect('1 calc-3', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_BothEmpty()
    var
        A: Record "LT Y49 Blob Row";
        B: Record "LT Y49 Blob Row";
    begin
        A.Init();
        B.Init();
        ObsCmp('init', A, B, 2);
        WriteBin(A, 'abc');
        ObsCmp('init a written', A, B, 2);
        WriteBin(B, 'abc');
        ObsCmp('init both written same', A, B, 2);
        WriteBin(B, 'xyz');
        ObsCmp('init both written other', A, B, 2);
        Observer.Expect('init', 'No|Yes');
        Observer.Expect('init a written', 'Yes|No');
        Observer.Expect('init both written same', 'No|Yes');
        Observer.Expect('init both written other', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure MediaCmp_FieldRef()
    var
        A: Record "LT Y49 Blob Row";
        B: Record "LT Y49 Blob Row";
    begin
        A.Init();
        B.Init();
        ObsCmp('media init', A, B, 4);
        ObsCmp('mediaset init', A, B, 5);
        ObsCmp('text init', A, B, 3);
        Seed();
        A.Get(1);
        B.Get(3);
        ObsCmp('media 1-3', A, B, 4);
        ObsCmp('mediaset 1-3', A, B, 5);
        ObsCmp('text 1-3', A, B, 3);
        ObsHasDiff('loop 1-3', A, B);
        B.Get(1);
        ObsHasDiff('loop 1-1', A, B);
        Observer.Expect('media init', 'No|Yes');
        Observer.Expect('mediaset init', 'No|Yes');
        Observer.Expect('text init', 'No|Yes');
        Observer.Expect('media 1-3', 'No|Yes');
        Observer.Expect('mediaset 1-3', 'No|Yes');
        Observer.Expect('text 1-3', 'Yes|No');
        Observer.Expect('loop 1-3', '1;3;');
        Observer.Expect('loop 1-1', '');
        Observer.Verify();
    end;

    // ---- An empty Blob that is loaded against one that was never loaded, and the states around it (al-runner: FieldRef.Value of a Blob in "has the record changed" loops;
    // docs/probes-needed.md of aldevtools/BusinessCentral.AL.Runner asks for Init against a Get without CalcFields).
    // Not covered: Blob.Export (scope OnPrem, does not compile in this app), temporary against temporary records, Media and MediaSet with content.
    // Every state below is a record variable in a stated condition; Prepare builds it on a freshly seeded table (rows 1 to 4 of Seed, row 4 has no
    // content). A pair test compares the Blob (field 2) of two states through RecordRef.Field(2).Value with '<>' and '='; each value reads
    // 'A<>B|A=B' for A against B, then ' / ' and the same for B against A (true and false, Format 9, so the text does not depend on the language).
    // States: init (Init only), insert-empty / insert-text (Init, key, Insert, without and with a stream write), get-empty / get-text (Get of row 4 / 1,
    // no CalcFields), get-*-calc (the same with CalcFields), modify-empty (Get row 4, change Txt, Modify), modify-text (Init, key, Insert without a stream, Get, write a stream, Modify; a row of its own, so row 4 keeps no content for the other side), cleared (Get row 1, CalcFields, Clear of the field),
    // written-empty (Init, CreateOutStream, no write), copy-get-empty / copy-init (record assignment from a Get of row 4 / an Init record),
    // loadfields-bin / loadfields-txt (SetLoadFields with / without the Blob before Get of row 4), transfer-empty (TransferFields from a Get of row 4),
    // refget-empty (RecordRef.Get of row 4, SetTable into the variable). The t-* states are temporary records (see PrepareTemp).
    local procedure Prepare(State: Text; Slot: Integer; var Rec: Record "LT Y49 Blob Row")
    var
        Src: Record "LT Y49 Blob Row";
        Ref: RecordRef;
        OutS: OutStream;
    begin
        case State of
            'init':
                Rec.Init();
            'insert-empty':
                begin
                    Rec.Init();
                    Rec.Id := 20 + Slot;
                    Rec.Insert();
                end;
            'insert-text':
                begin
                    Rec.Init();
                    Rec.Id := 20 + Slot;
                    WriteBin(Rec, 'abc');
                    Rec.Insert();
                end;
            'get-empty':
                Rec.Get(4);
            'get-empty-calc':
                begin
                    Rec.Get(4);
                    Rec.CalcFields(Bin);
                end;
            'get-text':
                Rec.Get(1);
            'get-text-calc':
                begin
                    Rec.Get(1);
                    Rec.CalcFields(Bin);
                end;
            'modify-empty':
                begin
                    Rec.Get(4);
                    Rec.Txt := 'M';
                    Rec.Modify();
                end;
            'modify-text':
                begin
                    Rec.Init();
                    Rec.Id := 20 + Slot;
                    Rec.Insert();
                    Rec.Get(20 + Slot);
                    WriteBin(Rec, 'abc');
                    Rec.Modify();
                end;
            'cleared':
                begin
                    Rec.Get(1);
                    Rec.CalcFields(Bin);
                    Clear(Rec.Bin);
                end;
            'written-empty':
                begin
                    Rec.Init();
                    Rec.Bin.CreateOutStream(OutS);
                end;
            'copy-get-empty':
                begin
                    Src.Get(4);
                    Rec := Src;
                end;
            'copy-init':
                begin
                    Src.Init();
                    Rec := Src;
                end;
            'loadfields-bin':
                begin
                    Rec.SetLoadFields(Bin);
                    Rec.Get(4);
                end;
            'loadfields-txt':
                begin
                    Rec.SetLoadFields(Txt);
                    Rec.Get(4);
                end;
            'transfer-empty':
                begin
                    Src.Get(4);
                    Rec.Init();
                    Rec.TransferFields(Src);
                end;
            'refget-empty':
                begin
                    Src.Get(4);
                    Ref.Open(Database::"LT Y49 Blob Row");
                    Ref.Get(Src.RecordId());
                    Ref.SetTable(Rec);
                end;
            else
                Error('unknown: %1', State);
        end;
    end;

    local procedure PrepareTemp(State: Text; var Temp: Record "LT Y49 Blob Row" temporary)
    var
        Stored: Record "LT Y49 Blob Row";
    begin
        case State of
            't-init':
                Temp.Init();
            't-insert-empty':
                begin
                    Temp.Init();
                    Temp.Id := 31;
                    Temp.Insert();
                end;
            't-insert-text':
                begin
                    Temp.Init();
                    Temp.Id := 31;
                    WriteBin(Temp, 'abc');
                    Temp.Insert();
                end;
            't-get-empty':
                begin
                    Temp.Init();
                    Temp.Id := 31;
                    Temp.Insert();
                    Temp.Get(31);
                end;
            't-get-empty-calc':
                begin
                    Temp.Init();
                    Temp.Id := 31;
                    Temp.Insert();
                    Temp.Get(31);
                    Temp.CalcFields(Bin);
                end;
            't-copy-unloaded':
                begin
                    Stored.Get(4);
                    Temp := Stored;
                    Temp.Insert();
                end;
            't-copy-unloaded-get':
                begin
                    Stored.Get(4);
                    Temp := Stored;
                    Temp.Insert();
                    Temp.Get(4);
                end;
            't-copy-calc':
                begin
                    Stored.Get(4);
                    Stored.CalcFields(Bin);
                    Temp := Stored;
                    Temp.Insert();
                end;
            't-transfer-empty':
                begin
                    Stored.Get(4);
                    Temp.TransferFields(Stored);
                    Temp.Insert();
                end;
            else
                Error('unknown: %1', State);
        end;
    end;

    local procedure States(): List of [Text]
    var
        All: List of [Text];
    begin
        All.Add('init');
        All.Add('insert-empty');
        All.Add('insert-text');
        All.Add('get-empty');
        All.Add('get-empty-calc');
        All.Add('get-text');
        All.Add('get-text-calc');
        All.Add('modify-empty');
        All.Add('modify-text');
        All.Add('cleared');
        All.Add('written-empty');
        All.Add('copy-get-empty');
        All.Add('copy-init');
        All.Add('loadfields-bin');
        All.Add('loadfields-txt');
        All.Add('transfer-empty');
        All.Add('refget-empty');
        exit(All);
    end;

    local procedure CmpOf(var X: Record "LT Y49 Blob Row"; var Y: Record "LT Y49 Blob Row"; FieldNo: Integer; Name: Text): Text
    var
        Res: Text;
    begin
        ClearLastError();
        if TryCmpFormat9(X, Y, FieldNo, Res) then
            exit(Res);
        exit('raised ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryCmpFormat9(var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row"; FieldNo: Integer; var Res: Text)
    var
        RA: RecordRef;
        RB: RecordRef;
    begin
        RA.GetTable(A);
        RB.GetTable(B);
        Res := Format(RA.Field(FieldNo).Value <> RB.Field(FieldNo).Value, 0, 9) + '|' + Format(RA.Field(FieldNo).Value = RB.Field(FieldNo).Value, 0, 9);
    end;

    local procedure ObsPair(A: Text; B: Text; FieldNo: Integer)
    var
        RA: Record "LT Y49 Blob Row";
        RB: Record "LT Y49 Blob Row";
        Name: Text;
    begin
        Seed();
        Prepare(A, 1, RA);
        Prepare(B, 2, RB);
        Name := A + '|' + B;
        Observer.Observe(Name, CmpOf(RA, RB, FieldNo, Name + ' fwd') + ' / ' + CmpOf(RB, RA, FieldNo, Name + ' rev'));
    end;

    local procedure ObsRow(First: Text; FieldNo: Integer; Subset: List of [Text])
    var
        Other: Text;
        Started: Boolean;
    begin
        foreach Other in Subset do begin
            if Other = First then
                Started := true;
            if Started then
                ObsPair(First, Other, FieldNo);
        end;
    end;

    local procedure ObsTempPair(TempState: Text; DbState: Text)
    var
        T: Record "LT Y49 Blob Row" temporary;
        D: Record "LT Y49 Blob Row";
        Name: Text;
    begin
        Seed();
        PrepareTemp(TempState, T);
        Prepare(DbState, 2, D);
        Name := TempState + '|' + DbState;
        Observer.Observe(Name, CmpOf(T, D, 2, Name + ' fwd') + ' / ' + CmpOf(D, T, 2, Name + ' rev'));
    end;

    local procedure ObsReads(State: Text)
    var
        Rec: Record "LT Y49 Blob Row";
        Res: Text;
    begin
        Seed();
        Prepare(State, 1, Rec);
        ClearLastError();
        if TryReads(Rec, Res) then
            Observer.Observe(State, Res)
        else begin
            Observer.Observe(State, Res + ' raised ' + GetLastErrorCode());
        end;
    end;

    // HasValue, whether Length is above 0, then a stream on the field: EOS, the length of the text ReadText gives, then HasValue and Length again.
    [TryFunction]
    local procedure TryReads(var Rec: Record "LT Y49 Blob Row"; var Res: Text)
    var
        InS: InStream;
        Content: Text;
    begin
        Res := 'has=' + Format(Rec.Bin.HasValue(), 0, 9) + ' len>0=' + Format(Rec.Bin.Length > 0, 0, 9);
        Rec.Bin.CreateInStream(InS);
        Res += ' eos=' + Format(InS.EOS(), 0, 9);
        InS.ReadText(Content);
        Res += ' read=' + Format(StrLen(Content));
        Res += ' has2=' + Format(Rec.Bin.HasValue(), 0, 9) + ' len>0=' + Format(Rec.Bin.Length > 0, 0, 9);
    end;

    // The loop of a change log: every field of the record against the same row opened again by its RecordId (the second reference may calculate the Blob).
    local procedure ObsReopen(State: Text; Calc: Boolean)
    var
        Rec: Record "LT Y49 Blob Row";
        Res: Text;
    begin
        Seed();
        Prepare(State, 1, Rec);
        ClearLastError();
        if TryReopen(Rec, Calc, Res) then
            Observer.Observe(State, Res)
        else begin
            Observer.Observe(State, 'raised ' + GetLastErrorCode());
        end;
    end;

    [TryFunction]
    local procedure TryReopen(var Rec: Record "LT Y49 Blob Row"; Calc: Boolean; var Res: Text)
    var
        RecRef: RecordRef;
        OtherRef: RecordRef;
        Index: Integer;
    begin
        RecRef.GetTable(Rec);
        OtherRef.Open(Database::"LT Y49 Blob Row");
        OtherRef.Get(Rec.RecordId());
        if Calc then
            OtherRef.Field(2).CalcField();
        Res := 'ref<>other:';
        for Index := 1 to RecRef.FieldCount do
            if RecRef.FieldIndex(Index).Value <> OtherRef.FieldIndex(Index).Value then
                Res += ' ' + Format(RecRef.FieldIndex(Index).Number);
        Res += ' other<>ref:';
        for Index := 1 to RecRef.FieldCount do
            if OtherRef.FieldIndex(Index).Value <> RecRef.FieldIndex(Index).Value then
                Res += ' ' + Format(RecRef.FieldIndex(Index).Number);
    end;


    [Test]
    procedure BlobCmp_FieldRef_Init_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of an Init record compares equal (<> false, = true) to every state without content and different (<> true, = false) from insert-text, get-text, get-text-calc and modify-text, in both directions.
    begin
        ObsRow('init', 2, States());
        Observer.Expect('init|init', 'false|true / false|true');
        Observer.Expect('init|insert-empty', 'false|true / false|true');
        Observer.Expect('init|insert-text', 'true|false / true|false');
        Observer.Expect('init|get-empty', 'false|true / false|true');
        Observer.Expect('init|get-empty-calc', 'false|true / false|true');
        Observer.Expect('init|get-text', 'true|false / true|false');
        Observer.Expect('init|get-text-calc', 'true|false / true|false');
        Observer.Expect('init|modify-empty', 'false|true / false|true');
        Observer.Expect('init|modify-text', 'true|false / true|false');
        Observer.Expect('init|cleared', 'false|true / false|true');
        Observer.Expect('init|written-empty', 'false|true / false|true');
        Observer.Expect('init|copy-get-empty', 'false|true / false|true');
        Observer.Expect('init|copy-init', 'false|true / false|true');
        Observer.Expect('init|loadfields-bin', 'false|true / false|true');
        Observer.Expect('init|loadfields-txt', 'false|true / false|true');
        Observer.Expect('init|transfer-empty', 'false|true / false|true');
        Observer.Expect('init|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_InsertEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of an inserted record without a stream write compares equal to every state without content and different from insert-text, get-text, get-text-calc and modify-text, in both directions.
    begin
        ObsRow('insert-empty', 2, States());
        Observer.Expect('insert-empty|insert-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|insert-text', 'true|false / true|false');
        Observer.Expect('insert-empty|get-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|get-empty-calc', 'false|true / false|true');
        Observer.Expect('insert-empty|get-text', 'true|false / true|false');
        Observer.Expect('insert-empty|get-text-calc', 'true|false / true|false');
        Observer.Expect('insert-empty|modify-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|modify-text', 'true|false / true|false');
        Observer.Expect('insert-empty|cleared', 'false|true / false|true');
        Observer.Expect('insert-empty|written-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|copy-get-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|copy-init', 'false|true / false|true');
        Observer.Expect('insert-empty|loadfields-bin', 'false|true / false|true');
        Observer.Expect('insert-empty|loadfields-txt', 'false|true / false|true');
        Observer.Expect('insert-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('insert-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_InsertText_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of an inserted record with text compares equal to itself, get-text, get-text-calc and modify-text, and different from the other 11 later states, in both directions.
    begin
        ObsRow('insert-text', 2, States());
        Observer.Expect('insert-text|insert-text', 'false|true / false|true');
        Observer.Expect('insert-text|get-empty', 'true|false / true|false');
        Observer.Expect('insert-text|get-empty-calc', 'true|false / true|false');
        Observer.Expect('insert-text|get-text', 'false|true / false|true');
        Observer.Expect('insert-text|get-text-calc', 'false|true / false|true');
        Observer.Expect('insert-text|modify-empty', 'true|false / true|false');
        Observer.Expect('insert-text|modify-text', 'false|true / false|true');
        Observer.Expect('insert-text|cleared', 'true|false / true|false');
        Observer.Expect('insert-text|written-empty', 'true|false / true|false');
        Observer.Expect('insert-text|copy-get-empty', 'true|false / true|false');
        Observer.Expect('insert-text|copy-init', 'true|false / true|false');
        Observer.Expect('insert-text|loadfields-bin', 'true|false / true|false');
        Observer.Expect('insert-text|loadfields-txt', 'true|false / true|false');
        Observer.Expect('insert-text|transfer-empty', 'true|false / true|false');
        Observer.Expect('insert-text|refget-empty', 'true|false / true|false');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_GetEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 4 without CalcFields compares equal to the states without content and different from get-text, get-text-calc and modify-text, in both directions.
    begin
        ObsRow('get-empty', 2, States());
        Observer.Expect('get-empty|get-empty', 'false|true / false|true');
        Observer.Expect('get-empty|get-empty-calc', 'false|true / false|true');
        Observer.Expect('get-empty|get-text', 'true|false / true|false');
        Observer.Expect('get-empty|get-text-calc', 'true|false / true|false');
        Observer.Expect('get-empty|modify-empty', 'false|true / false|true');
        Observer.Expect('get-empty|modify-text', 'true|false / true|false');
        Observer.Expect('get-empty|cleared', 'false|true / false|true');
        Observer.Expect('get-empty|written-empty', 'false|true / false|true');
        Observer.Expect('get-empty|copy-get-empty', 'false|true / false|true');
        Observer.Expect('get-empty|copy-init', 'false|true / false|true');
        Observer.Expect('get-empty|loadfields-bin', 'false|true / false|true');
        Observer.Expect('get-empty|loadfields-txt', 'false|true / false|true');
        Observer.Expect('get-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('get-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_GetEmptyCalc_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 4 with CalcFields compares equal to the states without content and different from get-text, get-text-calc and modify-text, in both directions.
    begin
        ObsRow('get-empty-calc', 2, States());
        Observer.Expect('get-empty-calc|get-empty-calc', 'false|true / false|true');
        Observer.Expect('get-empty-calc|get-text', 'true|false / true|false');
        Observer.Expect('get-empty-calc|get-text-calc', 'true|false / true|false');
        Observer.Expect('get-empty-calc|modify-empty', 'false|true / false|true');
        Observer.Expect('get-empty-calc|modify-text', 'true|false / true|false');
        Observer.Expect('get-empty-calc|cleared', 'false|true / false|true');
        Observer.Expect('get-empty-calc|written-empty', 'false|true / false|true');
        Observer.Expect('get-empty-calc|copy-get-empty', 'false|true / false|true');
        Observer.Expect('get-empty-calc|copy-init', 'false|true / false|true');
        Observer.Expect('get-empty-calc|loadfields-bin', 'false|true / false|true');
        Observer.Expect('get-empty-calc|loadfields-txt', 'false|true / false|true');
        Observer.Expect('get-empty-calc|transfer-empty', 'false|true / false|true');
        Observer.Expect('get-empty-calc|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_GetText_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 1 without CalcFields compares equal only to itself and modify-text, and different from get-text-calc and from every later state without content, in both directions.
    begin
        ObsRow('get-text', 2, States());
        Observer.Expect('get-text|get-text', 'false|true / false|true');
        Observer.Expect('get-text|get-text-calc', 'true|false / true|false');
        Observer.Expect('get-text|modify-empty', 'true|false / true|false');
        Observer.Expect('get-text|modify-text', 'false|true / false|true');
        Observer.Expect('get-text|cleared', 'true|false / true|false');
        Observer.Expect('get-text|written-empty', 'true|false / true|false');
        Observer.Expect('get-text|copy-get-empty', 'true|false / true|false');
        Observer.Expect('get-text|copy-init', 'true|false / true|false');
        Observer.Expect('get-text|loadfields-bin', 'true|false / true|false');
        Observer.Expect('get-text|loadfields-txt', 'true|false / true|false');
        Observer.Expect('get-text|transfer-empty', 'true|false / true|false');
        Observer.Expect('get-text|refget-empty', 'true|false / true|false');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_GetTextCalc_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 1 with CalcFields compares equal only to itself and modify-text, and different from every later state without content, in both directions.
    begin
        ObsRow('get-text-calc', 2, States());
        Observer.Expect('get-text-calc|get-text-calc', 'false|true / false|true');
        Observer.Expect('get-text-calc|modify-empty', 'true|false / true|false');
        Observer.Expect('get-text-calc|modify-text', 'false|true / false|true');
        Observer.Expect('get-text-calc|cleared', 'true|false / true|false');
        Observer.Expect('get-text-calc|written-empty', 'true|false / true|false');
        Observer.Expect('get-text-calc|copy-get-empty', 'true|false / true|false');
        Observer.Expect('get-text-calc|copy-init', 'true|false / true|false');
        Observer.Expect('get-text-calc|loadfields-bin', 'true|false / true|false');
        Observer.Expect('get-text-calc|loadfields-txt', 'true|false / true|false');
        Observer.Expect('get-text-calc|transfer-empty', 'true|false / true|false');
        Observer.Expect('get-text-calc|refget-empty', 'true|false / true|false');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_ModifyEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a modified record without content compares equal to every later state except modify-text, from which it differs, in both directions.
    begin
        ObsRow('modify-empty', 2, States());
        Observer.Expect('modify-empty|modify-empty', 'false|true / false|true');
        Observer.Expect('modify-empty|modify-text', 'true|false / true|false');
        Observer.Expect('modify-empty|cleared', 'false|true / false|true');
        Observer.Expect('modify-empty|written-empty', 'false|true / false|true');
        Observer.Expect('modify-empty|copy-get-empty', 'false|true / false|true');
        Observer.Expect('modify-empty|copy-init', 'false|true / false|true');
        Observer.Expect('modify-empty|loadfields-bin', 'false|true / false|true');
        Observer.Expect('modify-empty|loadfields-txt', 'false|true / false|true');
        Observer.Expect('modify-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('modify-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_ModifyText_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record modified after a stream write compares equal to itself and different from each of the 8 later states without content, in both directions.
    begin
        ObsRow('modify-text', 2, States());
        Observer.Expect('modify-text|modify-text', 'false|true / false|true');
        Observer.Expect('modify-text|cleared', 'true|false / true|false');
        Observer.Expect('modify-text|written-empty', 'true|false / true|false');
        Observer.Expect('modify-text|copy-get-empty', 'true|false / true|false');
        Observer.Expect('modify-text|copy-init', 'true|false / true|false');
        Observer.Expect('modify-text|loadfields-bin', 'true|false / true|false');
        Observer.Expect('modify-text|loadfields-txt', 'true|false / true|false');
        Observer.Expect('modify-text|transfer-empty', 'true|false / true|false');
        Observer.Expect('modify-text|refget-empty', 'true|false / true|false');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_Cleared_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record on which Clear(Bin) was called after CalcFields compares equal to every later state, in both directions.
    begin
        ObsRow('cleared', 2, States());
        Observer.Expect('cleared|cleared', 'false|true / false|true');
        Observer.Expect('cleared|written-empty', 'false|true / false|true');
        Observer.Expect('cleared|copy-get-empty', 'false|true / false|true');
        Observer.Expect('cleared|copy-init', 'false|true / false|true');
        Observer.Expect('cleared|loadfields-bin', 'false|true / false|true');
        Observer.Expect('cleared|loadfields-txt', 'false|true / false|true');
        Observer.Expect('cleared|transfer-empty', 'false|true / false|true');
        Observer.Expect('cleared|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_WrittenEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record that only created an OutStream compares equal to every later state, in both directions.
    begin
        ObsRow('written-empty', 2, States());
        Observer.Expect('written-empty|written-empty', 'false|true / false|true');
        Observer.Expect('written-empty|copy-get-empty', 'false|true / false|true');
        Observer.Expect('written-empty|copy-init', 'false|true / false|true');
        Observer.Expect('written-empty|loadfields-bin', 'false|true / false|true');
        Observer.Expect('written-empty|loadfields-txt', 'false|true / false|true');
        Observer.Expect('written-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('written-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_CopyGetEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record assigned from a Get of row 4 compares equal to every later state, in both directions.
    begin
        ObsRow('copy-get-empty', 2, States());
        Observer.Expect('copy-get-empty|copy-get-empty', 'false|true / false|true');
        Observer.Expect('copy-get-empty|copy-init', 'false|true / false|true');
        Observer.Expect('copy-get-empty|loadfields-bin', 'false|true / false|true');
        Observer.Expect('copy-get-empty|loadfields-txt', 'false|true / false|true');
        Observer.Expect('copy-get-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('copy-get-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_CopyInit_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record assigned from an Init record compares equal to every later state, in both directions.
    begin
        ObsRow('copy-init', 2, States());
        Observer.Expect('copy-init|copy-init', 'false|true / false|true');
        Observer.Expect('copy-init|loadfields-bin', 'false|true / false|true');
        Observer.Expect('copy-init|loadfields-txt', 'false|true / false|true');
        Observer.Expect('copy-init|transfer-empty', 'false|true / false|true');
        Observer.Expect('copy-init|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_LoadfieldsBin_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 4 with SetLoadFields(Bin) compares equal to every later state, in both directions.
    begin
        ObsRow('loadfields-bin', 2, States());
        Observer.Expect('loadfields-bin|loadfields-bin', 'false|true / false|true');
        Observer.Expect('loadfields-bin|loadfields-txt', 'false|true / false|true');
        Observer.Expect('loadfields-bin|transfer-empty', 'false|true / false|true');
        Observer.Expect('loadfields-bin|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_LoadfieldsTxt_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a Get of row 4 with SetLoadFields(Txt) compares equal to every later state, in both directions.
    begin
        ObsRow('loadfields-txt', 2, States());
        Observer.Expect('loadfields-txt|loadfields-txt', 'false|true / false|true');
        Observer.Expect('loadfields-txt|transfer-empty', 'false|true / false|true');
        Observer.Expect('loadfields-txt|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TransferEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record filled by TransferFields from row 4 compares equal to every later state, in both directions.
    begin
        ObsRow('transfer-empty', 2, States());
        Observer.Expect('transfer-empty|transfer-empty', 'false|true / false|true');
        Observer.Expect('transfer-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_RefgetEmpty_AgainstItselfAndLaterStates_BothDirections()
    // CLAIM: the Blob of a record filled by RecordRef.Get of row 4 and SetTable compares equal to itself, in both directions.
    begin
        ObsRow('refget-empty', 2, States());
        Observer.Expect('refget-empty|refget-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TemporaryStates_AgainstInit_BothDirections()
    // CLAIM: the Blob of a temporary record compares equal to an Init record in each of the nine temporary states except t-insert-text, which differs, in both directions.
    begin
        ObsTempPair('t-init', 'init');
        ObsTempPair('t-insert-empty', 'init');
        ObsTempPair('t-insert-text', 'init');
        ObsTempPair('t-get-empty', 'init');
        ObsTempPair('t-get-empty-calc', 'init');
        ObsTempPair('t-copy-unloaded', 'init');
        ObsTempPair('t-copy-unloaded-get', 'init');
        ObsTempPair('t-copy-calc', 'init');
        ObsTempPair('t-transfer-empty', 'init');
        Observer.Expect('t-init|init', 'false|true / false|true');
        Observer.Expect('t-insert-empty|init', 'false|true / false|true');
        Observer.Expect('t-insert-text|init', 'true|false / true|false');
        Observer.Expect('t-get-empty|init', 'false|true / false|true');
        Observer.Expect('t-get-empty-calc|init', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded|init', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded-get|init', 'false|true / false|true');
        Observer.Expect('t-copy-calc|init', 'false|true / false|true');
        Observer.Expect('t-transfer-empty|init', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TemporaryStates_AgainstInsertEmpty_BothDirections()
    // CLAIM: the Blob of a temporary record compares equal to an inserted record without content in each of the nine temporary states except t-insert-text, which differs, in both directions.
    begin
        ObsTempPair('t-init', 'insert-empty');
        ObsTempPair('t-insert-empty', 'insert-empty');
        ObsTempPair('t-insert-text', 'insert-empty');
        ObsTempPair('t-get-empty', 'insert-empty');
        ObsTempPair('t-get-empty-calc', 'insert-empty');
        ObsTempPair('t-copy-unloaded', 'insert-empty');
        ObsTempPair('t-copy-unloaded-get', 'insert-empty');
        ObsTempPair('t-copy-calc', 'insert-empty');
        ObsTempPair('t-transfer-empty', 'insert-empty');
        Observer.Expect('t-init|insert-empty', 'false|true / false|true');
        Observer.Expect('t-insert-empty|insert-empty', 'false|true / false|true');
        Observer.Expect('t-insert-text|insert-empty', 'true|false / true|false');
        Observer.Expect('t-get-empty|insert-empty', 'false|true / false|true');
        Observer.Expect('t-get-empty-calc|insert-empty', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded|insert-empty', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded-get|insert-empty', 'false|true / false|true');
        Observer.Expect('t-copy-calc|insert-empty', 'false|true / false|true');
        Observer.Expect('t-transfer-empty|insert-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TemporaryStates_AgainstGetEmpty_BothDirections()
    // CLAIM: the Blob of a temporary record compares equal to a Get of row 4 without CalcFields in each of the nine temporary states except t-insert-text, which differs, in both directions.
    begin
        ObsTempPair('t-init', 'get-empty');
        ObsTempPair('t-insert-empty', 'get-empty');
        ObsTempPair('t-insert-text', 'get-empty');
        ObsTempPair('t-get-empty', 'get-empty');
        ObsTempPair('t-get-empty-calc', 'get-empty');
        ObsTempPair('t-copy-unloaded', 'get-empty');
        ObsTempPair('t-copy-unloaded-get', 'get-empty');
        ObsTempPair('t-copy-calc', 'get-empty');
        ObsTempPair('t-transfer-empty', 'get-empty');
        Observer.Expect('t-init|get-empty', 'false|true / false|true');
        Observer.Expect('t-insert-empty|get-empty', 'false|true / false|true');
        Observer.Expect('t-insert-text|get-empty', 'true|false / true|false');
        Observer.Expect('t-get-empty|get-empty', 'false|true / false|true');
        Observer.Expect('t-get-empty-calc|get-empty', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded|get-empty', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded-get|get-empty', 'false|true / false|true');
        Observer.Expect('t-copy-calc|get-empty', 'false|true / false|true');
        Observer.Expect('t-transfer-empty|get-empty', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TemporaryStates_AgainstGetEmptyCalc_BothDirections()
    // CLAIM: the Blob of a temporary record compares equal to a Get of row 4 with CalcFields in each of the nine temporary states except t-insert-text, which differs, in both directions.
    begin
        ObsTempPair('t-init', 'get-empty-calc');
        ObsTempPair('t-insert-empty', 'get-empty-calc');
        ObsTempPair('t-insert-text', 'get-empty-calc');
        ObsTempPair('t-get-empty', 'get-empty-calc');
        ObsTempPair('t-get-empty-calc', 'get-empty-calc');
        ObsTempPair('t-copy-unloaded', 'get-empty-calc');
        ObsTempPair('t-copy-unloaded-get', 'get-empty-calc');
        ObsTempPair('t-copy-calc', 'get-empty-calc');
        ObsTempPair('t-transfer-empty', 'get-empty-calc');
        Observer.Expect('t-init|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-insert-empty|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-insert-text|get-empty-calc', 'true|false / true|false');
        Observer.Expect('t-get-empty|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-get-empty-calc|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-copy-unloaded-get|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-copy-calc|get-empty-calc', 'false|true / false|true');
        Observer.Expect('t-transfer-empty|get-empty-calc', 'false|true / false|true');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_TemporaryStates_AgainstGetText_BothDirections()
    // CLAIM: the Blob of a temporary record differs from a Get of row 1 without CalcFields in each of the nine temporary states except t-insert-text, which compares equal, in both directions.
    begin
        ObsTempPair('t-init', 'get-text');
        ObsTempPair('t-insert-empty', 'get-text');
        ObsTempPair('t-insert-text', 'get-text');
        ObsTempPair('t-get-empty', 'get-text');
        ObsTempPair('t-get-empty-calc', 'get-text');
        ObsTempPair('t-copy-unloaded', 'get-text');
        ObsTempPair('t-copy-unloaded-get', 'get-text');
        ObsTempPair('t-copy-calc', 'get-text');
        ObsTempPair('t-transfer-empty', 'get-text');
        Observer.Expect('t-init|get-text', 'true|false / true|false');
        Observer.Expect('t-insert-empty|get-text', 'true|false / true|false');
        Observer.Expect('t-insert-text|get-text', 'false|true / false|true');
        Observer.Expect('t-get-empty|get-text', 'true|false / true|false');
        Observer.Expect('t-get-empty-calc|get-text', 'true|false / true|false');
        Observer.Expect('t-copy-unloaded|get-text', 'true|false / true|false');
        Observer.Expect('t-copy-unloaded-get|get-text', 'true|false / true|false');
        Observer.Expect('t-copy-calc|get-text', 'true|false / true|false');
        Observer.Expect('t-transfer-empty|get-text', 'true|false / true|false');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Reads_StatesA_HasValueLengthAndStream()
    // CLAIM: HasValue and Length > 0 are false for init, insert-empty, get-empty, get-empty-calc and modify-empty and true for insert-text, get-text, get-text-calc and modify-text; a stream reads 3 characters from insert-text, get-text-calc and modify-text, but from get-text (no CalcFields) it is at the end and reads 0.
    begin
        ObsReads('init');
        ObsReads('insert-empty');
        ObsReads('insert-text');
        ObsReads('get-empty');
        ObsReads('get-empty-calc');
        ObsReads('get-text');
        ObsReads('get-text-calc');
        ObsReads('modify-empty');
        ObsReads('modify-text');
        Observer.Expect('init', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('insert-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('insert-text', 'has=true len>0=true eos=false read=3 has2=true len>0=true');
        Observer.Expect('get-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('get-empty-calc', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('get-text', 'has=true len>0=true eos=true read=0 has2=true len>0=true');
        Observer.Expect('get-text-calc', 'has=true len>0=true eos=false read=3 has2=true len>0=true');
        Observer.Expect('modify-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('modify-text', 'has=true len>0=true eos=false read=3 has2=true len>0=true');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Reads_StatesB_HasValueLengthAndStream()
    // CLAIM: HasValue and Length > 0 are false, a new stream is at the end and reads 0 characters, before and after, for cleared, written-empty, copy-get-empty, copy-init, loadfields-bin, loadfields-txt, transfer-empty and refget-empty.
    begin
        ObsReads('cleared');
        ObsReads('written-empty');
        ObsReads('copy-get-empty');
        ObsReads('copy-init');
        ObsReads('loadfields-bin');
        ObsReads('loadfields-txt');
        ObsReads('transfer-empty');
        ObsReads('refget-empty');
        Observer.Expect('cleared', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('written-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('copy-get-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('copy-init', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('loadfields-bin', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('loadfields-txt', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('transfer-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Expect('refget-empty', 'has=false len>0=false eos=true read=0 has2=false len>0=false');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_ReopenedByRecordId_LoopOfEveryField()
    // CLAIM: comparing every field of a record with the same row opened again by its RecordId (no CalcField) differs on field 2 (the Blob) only for get-text-calc and cleared, in both directions, and on no field for the other 12 states.
    begin
        ObsReopen('insert-empty', false);
        ObsReopen('insert-text', false);
        ObsReopen('get-empty', false);
        ObsReopen('get-empty-calc', false);
        ObsReopen('get-text', false);
        ObsReopen('get-text-calc', false);
        ObsReopen('modify-empty', false);
        ObsReopen('modify-text', false);
        ObsReopen('cleared', false);
        ObsReopen('copy-get-empty', false);
        ObsReopen('loadfields-bin', false);
        ObsReopen('loadfields-txt', false);
        ObsReopen('transfer-empty', false);
        ObsReopen('refget-empty', false);
        Observer.Expect('insert-empty', 'ref<>other: other<>ref:');
        Observer.Expect('insert-text', 'ref<>other: other<>ref:');
        Observer.Expect('get-empty', 'ref<>other: other<>ref:');
        Observer.Expect('get-empty-calc', 'ref<>other: other<>ref:');
        Observer.Expect('get-text', 'ref<>other: other<>ref:');
        Observer.Expect('get-text-calc', 'ref<>other: 2 other<>ref: 2');
        Observer.Expect('modify-empty', 'ref<>other: other<>ref:');
        Observer.Expect('modify-text', 'ref<>other: other<>ref:');
        Observer.Expect('cleared', 'ref<>other: 2 other<>ref: 2');
        Observer.Expect('copy-get-empty', 'ref<>other: other<>ref:');
        Observer.Expect('loadfields-bin', 'ref<>other: other<>ref:');
        Observer.Expect('loadfields-txt', 'ref<>other: other<>ref:');
        Observer.Expect('transfer-empty', 'ref<>other: other<>ref:');
        Observer.Expect('refget-empty', 'ref<>other: other<>ref:');
        Observer.Verify();
    end;

    [Test]
    procedure BlobCmp_FieldRef_ReopenedByRecordIdWithCalcField_LoopOfEveryField()
    // CLAIM: the same loop with CalcField on the second reference differs on field 2 (the Blob) only for get-text and cleared, in both directions, and on no field for the other 12 states.
    begin
        ObsReopen('insert-empty', true);
        ObsReopen('insert-text', true);
        ObsReopen('get-empty', true);
        ObsReopen('get-empty-calc', true);
        ObsReopen('get-text', true);
        ObsReopen('get-text-calc', true);
        ObsReopen('modify-empty', true);
        ObsReopen('modify-text', true);
        ObsReopen('cleared', true);
        ObsReopen('copy-get-empty', true);
        ObsReopen('loadfields-bin', true);
        ObsReopen('loadfields-txt', true);
        ObsReopen('transfer-empty', true);
        ObsReopen('refget-empty', true);
        Observer.Expect('insert-empty', 'ref<>other: other<>ref:');
        Observer.Expect('insert-text', 'ref<>other: other<>ref:');
        Observer.Expect('get-empty', 'ref<>other: other<>ref:');
        Observer.Expect('get-empty-calc', 'ref<>other: other<>ref:');
        Observer.Expect('get-text', 'ref<>other: 2 other<>ref: 2');
        Observer.Expect('get-text-calc', 'ref<>other: other<>ref:');
        Observer.Expect('modify-empty', 'ref<>other: other<>ref:');
        Observer.Expect('modify-text', 'ref<>other: other<>ref:');
        Observer.Expect('cleared', 'ref<>other: 2 other<>ref: 2');
        Observer.Expect('copy-get-empty', 'ref<>other: other<>ref:');
        Observer.Expect('loadfields-bin', 'ref<>other: other<>ref:');
        Observer.Expect('loadfields-txt', 'ref<>other: other<>ref:');
        Observer.Expect('transfer-empty', 'ref<>other: other<>ref:');
        Observer.Expect('refget-empty', 'ref<>other: other<>ref:');
        Observer.Verify();
    end;
}
