// Probe (observe only): Codeunit "Global Triggers" mask bits, setup events that write the table they are asked about, DeleteAll(false) and Truncate with OnDatabaseDelete enabled.
// Settles docs/probes-needed.md rows 66, 67, 73 (batch 4).
// Object ids 68028 - 68039. The subscribers are StaticAutomatic but react to W4 tables only.

table 68028 "W4 GT Mask0"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 68029 "W4 GT Mask1"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 68030 "W4 GT Mask2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 68031 "W4 GT Mask4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 68032 "W4 GT Mask8"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 68033 "W4 GT Mask16"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// The mask subscriber of this table writes a row of the table while it is asked.
table 68034 "W4 GT Writer Mask"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// The setup subscriber (GetDatabaseTableTriggerSetup) of this table writes a row of the table while it is asked.
table 68035 "W4 GT Writer Setup"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// Mask 15 and OnDatabaseDelete enabled.
table 68036 "W4 GT Del"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Info; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 68037 "W4 GT Log"
{
    SingleInstance = true;

    var
        Text: Text;
        Busy: Boolean;

    procedure Add(Line: Text)
    begin
        Text += Line + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;

    procedure IsBusy(): Boolean
    begin
        exit(Busy);
    end;

    procedure SetBusy(NewBusy: Boolean)
    begin
        Busy := NewBusy;
    end;
}

codeunit 68038 "W4 GT Subs"
{
    var
        Log: Codeunit "W4 GT Log";

    local procedure Tag(TableId: Integer): Text
    begin
        case TableId of
            Database::"W4 GT Mask0":
                exit('m0');
            Database::"W4 GT Mask1":
                exit('m1');
            Database::"W4 GT Mask2":
                exit('m2');
            Database::"W4 GT Mask4":
                exit('m4');
            Database::"W4 GT Mask8":
                exit('m8');
            Database::"W4 GT Mask16":
                exit('m16');
            Database::"W4 GT Writer Mask":
                exit('wm');
            Database::"W4 GT Writer Setup":
                exit('ws');
            Database::"W4 GT Del":
                exit('del');
        end;
        exit('');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure OnGetMask(TableId: Integer; var TableTriggerMask: Integer)
    var
        Nested: Record "W4 GT Writer Mask";
    begin
        case TableId of
            Database::"W4 GT Mask0":
                TableTriggerMask := 0;
            Database::"W4 GT Mask1":
                TableTriggerMask := 1;
            Database::"W4 GT Mask2":
                TableTriggerMask := 2;
            Database::"W4 GT Mask4":
                TableTriggerMask := 4;
            Database::"W4 GT Mask8":
                TableTriggerMask := 8;
            Database::"W4 GT Mask16":
                TableTriggerMask := 16;
            Database::"W4 GT Writer Setup", Database::"W4 GT Del":
                TableTriggerMask := 15;
            Database::"W4 GT Writer Mask":
                begin
                    Log.Add('mask(wm)');
                    if not Log.IsBusy() then begin
                        Log.SetBusy(true);
                        Nested.Id := 99;
                        Nested.Info := 'nested';
                        Nested.Insert(true);
                        Log.SetBusy(false);
                    end;
                    TableTriggerMask := 15;
                    exit;
                end;
            else
                exit;
        end;
        Log.Add('mask(' + Tag(TableId) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnGetSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Nested: Record "W4 GT Writer Setup";
    begin
        case TableId of
            Database::"W4 GT Del":
                begin
                    OnDatabaseInsert := true;
                    OnDatabaseModify := true;
                    OnDatabaseDelete := true;
                    OnDatabaseRename := true;
                    Log.Add('setup(del)');
                end;
            Database::"W4 GT Writer Setup":
                begin
                    Log.Add('setup(ws)');
                    if not Log.IsBusy() then begin
                        Log.SetBusy(true);
                        Nested.Id := 99;
                        Nested.Info := 'nested';
                        Nested.Insert(true);
                        Log.SetBusy(false);
                    end;
                    OnDatabaseInsert := true;
                    OnDatabaseModify := true;
                    OnDatabaseDelete := true;
                    OnDatabaseRename := true;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalInsert', '', false, false)]
    local procedure OnGlobalInsert(RecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('gI(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalModify', '', false, false)]
    local procedure OnGlobalModify(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('gM(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalDelete', '', false, false)]
    local procedure OnGlobalDelete(RecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('gD(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalRename', '', false, false)]
    local procedure OnGlobalRename(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('gR(' + Tag(RecRef.Number()) + ' ' + Format(xRecRef.Field(1).Value()) + '>' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnDatabaseInsert(RecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('dI(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnDatabaseModify(RecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('dM(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('dD(' + Tag(RecRef.Number()) + ' ' + Format(RecRef.Field(1).Value()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnDatabaseRename(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if Tag(RecRef.Number()) <> '' then
            Log.Add('dR(' + Tag(RecRef.Number()) + ' ' + Format(xRecRef.Field(1).Value()) + '>' + Format(RecRef.Field(1).Value()) + ')');
    end;
}

// md:66 - which bit of the mask enables which OnGlobal event.
codeunit 68039 "W4 GT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "W4 GT Log";

    local procedure Exercise(TableNo: Integer): Text
    var
        RR: RecordRef;
    begin
        RR.Open(TableNo);
        RR.DeleteAll();
        RR.Init();
        RR.Field(1).Value := 1;
        RR.Field(2).Value := 'a';
        RR.Insert(true);
        RR.Field(2).Value := 'b';
        RR.Modify(true);
        RR.Rename(2);
        RR.Delete(true);
        exit(Log.Take());
    end;

    [Test]
    procedure SetupSubscriberWritesTheAskedTable()
    var
        R: Record "W4 GT Writer Setup";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll();
        Observer.Observe('log_after_first_deleteall', Log.Take());
        Observer.Observe('count_after_first_deleteall', Format(R.Count()));
        R.Id := 1;
        R.Info := 'a';
        R.Insert(true);
        Observer.Observe('log_after_insert', Log.Take());
        Observer.Observe('count_after_insert', Format(R.Count()));
        R.Info := 'b';
        R.Modify(true);
        Observer.Observe('log_after_modify', Log.Take());
        R.DeleteAll(true);
        Observer.Observe('log_after_second_deleteall', Log.Take());
        Observer.Observe('count_after_second_deleteall', Format(R.Count()));
        Observer.Expect('log_after_first_deleteall', 'mask(ws);setup(ws);dD(ws 99);');
        Observer.Expect('count_after_first_deleteall', '0');
        Observer.Expect('log_after_insert', 'dI(ws 1);');
        Observer.Expect('count_after_insert', '1');
        Observer.Expect('log_after_modify', 'dM(ws 1);');
        Observer.Expect('log_after_second_deleteall', 'dD(ws 1);');
        Observer.Expect('count_after_second_deleteall', '0');
        Observer.Verify();
    end;

    local procedure Seed(var R: Record "W4 GT Del")
    var
        i: Integer;
    begin
        R.Reset();
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Id := i;
            R.Info := 'row';
            R.Insert(true);
        end;
        Log.Take();
    end;

    [Test]
    procedure DeleteAllFalse_WithDatabaseDeleteEnabled()
    var
        R: Record "W4 GT Del";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(R);
        R.DeleteAll(false);
        Observer.Observe('log_deleteall_false', Log.Take());
        Observer.Observe('count_after', Format(R.Count()));
        Observer.Expect('log_deleteall_false', 'dD(del 1);dD(del 2);dD(del 3);');
        Observer.Expect('count_after', '0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllTrue_WithDatabaseDeleteEnabled()
    var
        R: Record "W4 GT Del";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(R);
        R.DeleteAll(true);
        Observer.Observe('log_deleteall_true', Log.Take());
        Observer.Observe('count_after', Format(R.Count()));
        Observer.Expect('log_deleteall_true', 'dD(del 1);dD(del 2);dD(del 3);');
        Observer.Expect('count_after', '0');
        Observer.Verify();
    end;

    // Truncate may raise on BC: no asserterror, the failure text is then the finding.
    [Test]
    procedure Truncate_WithDatabaseDeleteEnabled()
    var
        R: Record "W4 GT Del";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(R);
        R.Truncate();
        Observer.Observe('log_truncate', Log.Take());
        Observer.Observe('count_after', Format(R.Count()));
        Observer.Expect('log_truncate', '');
        Observer.Expect('count_after', '0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try(Step: Text; var Result: Text)
    var
        Rec: Record "LT UH Row";
        RR: RecordRef;
        RR2: RecordRef;
        Src: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        V: Variant;
        RecId: RecordId;
    begin
        Src.Open(66990);
        case Step of
            'u_copylinks':
                begin
                    RR.CopyLinks(Src); Result := 'done';
                end;
            'u_findset':
                begin
                    Result := Format(RR.FindSet());
                end;
            'u_readpermission':
                begin
                    Result := Format(RR.ReadPermission());
                end;
            'u_writepermission':
                begin
                    Result := Format(RR.WritePermission());
                end;
            'u_fieldcount':
                begin
                    Result := Format(RR.FieldCount());
                end;
            'u_findfirst':
                begin
                    Result := Format(RR.FindFirst());
                end;
            'u_findlast':
                begin
                    Result := Format(RR.FindLast());
                end;
            'u_find':
                begin
                    Result := Format(RR.Find());
                end;
            'u_setrecfilter':
                begin
                    RR.SetRecFilter(); Result := 'done';
                end;
            'u_getfilters':
                begin
                    Result := RR.GetFilters();
                end;
            'u_keyindex':
                begin
                    KR := RR.KeyIndex(1); Result := 'done';
                end;
            'u_setloadfields':
                begin
                    RR.SetLoadFields(1); Result := 'done';
                end;
            'u_name':
                begin
                    Result := RR.Name();
                end;
            'u_keycount':
                begin
                    Result := Format(RR.KeyCount());
                end;
            'u_isempty':
                begin
                    Result := Format(RR.IsEmpty());
                end;
            'u_count':
                begin
                    Result := Format(RR.Count());
                end;
            'u_istemporary':
                begin
                    Result := Format(RR.IsTemporary());
                end;
            'u_reset':
                begin
                    RR.Reset(); Result := 'done';
                end;
            'u_field':
                begin
                    FR := RR.Field(1); Result := 'done';
                end;
            'u_caption':
                begin
                    Result := RR.Caption();
                end;
            'u_init':
                begin
                    RR.Init(); Result := 'done';
                end;
            'u_number':
                begin
                    Result := Format(RR.Number());
                end;
            'u_close':
                begin
                    RR.Close(); Result := 'done';
                end;
            'u_insert':
                begin
                    Result := Format(RR.Insert());
                end;
            'u_modify':
                begin
                    Result := Format(RR.Modify());
                end;
            'u_delete':
                begin
                    Result := Format(RR.Delete());
                end;
            'u_get':
                begin
                    Result := Format(RR.Get(RecId));
                end;
            'u_next':
                begin
                    Result := Format(RR.Next());
                end;
            'u_recordid':
                begin
                    Result := Format(RR.RecordId());
                end;
            'u_currentkey':
                begin
                    Result := Format(RR.CurrentKeyIndex());
                end;
            'c_copylinks':
                begin
                    RR.Open(66990); RR.Close();
                    RR.CopyLinks(Src); Result := 'done';
                end;
            'c_findset':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FindSet());
                end;
            'c_readpermission':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.ReadPermission());
                end;
            'c_writepermission':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.WritePermission());
                end;
            'c_fieldcount':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FieldCount());
                end;
            'c_findfirst':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.FindFirst());
                end;
            'c_name':
                begin
                    RR.Open(66990); RR.Close();
                    Result := RR.Name();
                end;
            'c_number':
                begin
                    RR.Open(66990); RR.Close();
                    Result := Format(RR.Number());
                end;
            'c_close':
                begin
                    RR.Open(66990); RR.Close();
                    RR.Close(); Result := 'done';
                end;
            'u_copylinksrec':
                begin
                    RR.CopyLinks(Rec);
                    Result := 'done';
                end;
            'c_copylinksrec':
                begin
                    RR.Open(66990);
                    RR.Close();
                    RR.CopyLinks(Rec);
                    Result := 'done';
                end;
            'gt_empty':
                begin
                    V := '';
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_int':
                begin
                    V := 5;
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_unassigned':
                begin
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'gt_text':
                begin
                    V := 'abc';
                    RR.GetTable(V);
                    Result := 'done';
                end;
            'kr_fieldcount':
                Result := Format(KR.FieldCount());
            'kr_active':
                Result := Format(KR.Active());
            'kr_fieldindex':
                begin
                    FR := KR.FieldIndex(1);
                    Result := 'done';
                end;
            'kr_record':
                begin
                    RR2 := KR.Record();
                    Result := 'done';
                end;
        end;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Step: Text)
    var
        Result: Text;
    begin
        ClearLastError();
        if Try(Step, Result) then
            Observer.Observe('result', 'ok:' + Result)
        else
            Observer.Observe('result', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Untouched_CurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 'u_currentkey');
        Observer.Expect('result', 'error:The record is not open.|RecordNotOpened');
        Observer.Verify();
    end;
}
