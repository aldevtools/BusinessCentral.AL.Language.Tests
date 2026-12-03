// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56280 "PA Event Contrac System-fields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Start(var L: Codeunit "PA Ev Log")
    var
        R: Record "PA Ev Row";
    begin
        R.DeleteAll();
        L.Reset();
    end;

    [Test]
    procedure SystemId_BeforeOnInsert_AndPresetBuffer()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
        R2: Record "PA Ev Row";
        Preset: Guid;
    begin
        Start(L);
        L.Reset();
        R.Id := 1;
        R.Insert(true);
        O.Observe('log_insert_true_empty_buffer', L.Text());
        O.Observe('sysid_assigned_after', Format(not IsNullGuid(R.SystemId)));
        Preset := CreateGuid();
        R2.Id := 2;
        R2.SystemId := Preset;
        R2.Insert(false);
        O.Observe('preset_systemid_kept_without_flag', Format(R2.SystemId = Preset));
        R2.Get(2);
        O.Observe('preset_systemid_stored_without_flag', Format(R2.SystemId = Preset));
        Clear(R2);
        R2.Id := 3;
        R2.SystemId := Preset;
        R2.Insert(false, true);
        R2.Get(3);
        O.Observe('preset_systemid_stored_with_insert_false_true', Format(R2.SystemId = Preset));
        O.Expect('log_insert_true_empty_buffer', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=Yes sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; trigger OnInsert: sysid_null=No xrec_sysid_null=Yes ; extA OnInsert ; extB OnInsert ; sub AfterInsert runtrigger=Yes sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Expect('sysid_assigned_after', 'Yes');
        O.Expect('preset_systemid_kept_without_flag', 'No');
        O.Expect('preset_systemid_stored_without_flag', 'No');
        O.Expect('preset_systemid_stored_with_insert_false_true', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure SystemId_InsertWithSystemIdProperty()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
        Preset: Guid;
    begin
        Start(L);
        Preset := CreateGuid();
        R.Id := 1;
        R.SystemId := Preset;
        R.Insert(true, true);
        R.Get(1);
        O.Observe('insert_true_true_keeps_preset', Format(R.SystemId = Preset));
        Preset := CreateGuid();
        Clear(R);
        R.Id := 2;
        R.SystemId := Preset;
        R.Insert(true);
        R.Get(2);
        O.Observe('insert_true_ignores_preset', Format(R.SystemId = Preset));
        O.Expect('insert_true_true_keeps_preset', 'Yes');
        O.Expect('insert_true_ignores_preset', 'No');
        O.Verify();
    end;
}
