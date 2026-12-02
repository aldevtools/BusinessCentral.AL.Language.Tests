// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56278 "PA Event Contracts Validate"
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
    procedure Validate_Events_RecXRecCurrFieldNo()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        R.Id := 1;
        R.Val := 3;
        R.Insert(false);
        L.Reset();
        R.Validate(Val, 7);
        O.Observe('validate_from_code', L.Text());
        L.Reset();
        R.Val := 9;
        O.Observe('plain_assign_no_events', L.Text() + '<end>');
        L.Reset();
        R.Validate(Val);
        O.Observe('validate_no_value', L.Text());
        L.Reset();
        R.Validate(Val, 7);
        O.Observe('validate_same_value', L.Text());
        L.Reset();
        R.Validate(Id, 1);
        O.Observe('validate_other_field_no_subscriber', L.Text() + '<end>');
        O.Expect('validate_from_code', 'sub BeforeValidate Val: rec=7 xrec=3 CurrFieldNo=0 ; trigger OnValidate Val: rec=7 xrec=3 CurrFieldNo=0 ; sub AfterValidate Val: rec=7 xrec=3 CurrFieldNo=0 ; ');
        O.Expect('plain_assign_no_events', '<end>');
        O.Expect('validate_no_value', 'sub BeforeValidate Val: rec=9 xrec=9 CurrFieldNo=0 ; trigger OnValidate Val: rec=9 xrec=9 CurrFieldNo=0 ; sub AfterValidate Val: rec=9 xrec=9 CurrFieldNo=0 ; ');
        O.Expect('validate_same_value', 'sub BeforeValidate Val: rec=7 xrec=9 CurrFieldNo=0 ; trigger OnValidate Val: rec=7 xrec=9 CurrFieldNo=0 ; sub AfterValidate Val: rec=7 xrec=9 CurrFieldNo=0 ; ');
        O.Expect('validate_other_field_no_subscriber', '<end>');
        O.Verify();
    end;

    [Test]
    procedure Validate_OnRecordWithXRecSetByCode()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
        X: Record "PA Ev Row";
    begin
        Start(L);
        R.Id := 1;
        R.Val := 3;
        R.Insert(false);
        R.Get(1);
        L.Reset();
        R.Val := 5;
        R.Modify(true);
        O.Observe('modify_after_field_assign', L.Text());
        O.Expect('modify_after_field_assign', 'sub BeforeModify runtrigger=Yes xrec.Name= ; trigger OnModify: xrec.Name= ; extA OnModify: xrec.Name= ; sub AfterModify runtrigger=Yes xrec.Name= ; ');
        O.Verify();
    end;
}
