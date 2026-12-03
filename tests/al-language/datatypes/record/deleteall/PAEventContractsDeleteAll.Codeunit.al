// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56273 "PA Event Contracts DeleteAll"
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
    procedure DeleteAll_True_RaisesEventsPerRow()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        Seed(2, 'b');
        Seed(3, 'c');
        L.Reset();
        R.DeleteAll(true);
        O.Observe('deleteall_true', L.Text());
        O.Expect('deleteall_true', 'sub BeforeDelete runtrigger=Yes id=1 ; trigger OnDelete id=1 ; extA OnDelete ; sub AfterDelete runtrigger=Yes id=1 ; sub BeforeDelete runtrigger=Yes id=2 ; trigger OnDelete id=2 ; extA OnDelete ; sub AfterDelete runtrigger=Yes id=2 ; sub BeforeDelete runtrigger=Yes id=3 ; trigger OnDelete id=3 ; extA OnDelete ; sub AfterDelete runtrigger=Yes id=3 ; ');
        O.Verify();
    end;

    [Test]
    procedure DeleteAll_False_RaisesEventsPerRow()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        Seed(2, 'b');
        L.Reset();
        R.DeleteAll(false);
        O.Observe('deleteall_false', L.Text());
        O.Expect('deleteall_false', 'sub BeforeDelete runtrigger=No id=1 ; sub AfterDelete runtrigger=No id=1 ; sub BeforeDelete runtrigger=No id=2 ; sub AfterDelete runtrigger=No id=2 ; ');
        O.Verify();
    end;

    [Test]
    procedure DeleteAll_Default_Arg()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        L.Reset();
        R.DeleteAll();
        O.Observe('deleteall_default', L.Text());
        O.Expect('deleteall_default', 'sub BeforeDelete runtrigger=No id=1 ; sub AfterDelete runtrigger=No id=1 ; ');
        O.Verify();
    end;
}
