// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56274 "PA Event Contracts Delete"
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

    local procedure Seed(Id: Integer; Name: Text[30])
    var
        R: Record "PA Ev Row";
    begin
        R.Id := Id;
        R.Name := Name;
        R.Insert(false);
    end;

    [Test]
    procedure Delete_True_AndFalse_Events()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        Seed(2, 'b');
        L.Reset();
        R.Get(1);
        R.Delete(true);
        O.Observe('delete_true', L.Text());
        L.Reset();
        R.Get(2);
        R.Delete(false);
        O.Observe('delete_false', L.Text());
        O.Expect('delete_true', 'sub BeforeDelete runtrigger=Yes id=1 ; trigger OnDelete id=1 ; extA OnDelete ; sub AfterDelete runtrigger=Yes id=1 ; ');
        O.Expect('delete_false', 'sub BeforeDelete runtrigger=No id=2 ; sub AfterDelete runtrigger=No id=2 ; ');
        O.Verify();
    end;

    [Test]
    procedure Delete_Events_TriggerFalse_ExtensionTriggers()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        R.Get(1);
        L.Reset();
        R.Delete(false);
        O.Observe('delete_false_with_extension', L.Text());
        O.Expect('delete_false_with_extension', 'sub BeforeDelete runtrigger=No id=1 ; sub AfterDelete runtrigger=No id=1 ; ');
        O.Verify();
    end;

    [Test]
    procedure DeleteMissing_BeforeEventFires()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        L.Reset();
        R.Id := 99;
        asserterror R.Delete(true);
        O.ObserveError('delete_missing');
        O.Observe('events', L.Text());
        O.Expect('delete_missing|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''99''');
        O.Expect('delete_missing|code', 'DB:RecordNotFound');
        O.Expect('events', 'sub BeforeDelete runtrigger=Yes id=99 ; trigger OnDelete id=99 ; extA OnDelete ; ');
        O.Verify();
    end;
}
