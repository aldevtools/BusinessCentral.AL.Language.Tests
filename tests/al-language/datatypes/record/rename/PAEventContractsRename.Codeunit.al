// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56277 "PA Event Contracts Rename"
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
    procedure Rename_Events_RunTriggerValue()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        R.Get(1);
        L.Reset();
        R.Rename(5);
        O.Observe('rename', L.Text());
        O.Expect('rename', 'sub BeforeRename runtrigger=Yes old=1 new=5 ; trigger OnRename: old=1 new=5 ; extA OnRename ; sub AfterRename runtrigger=Yes old=1 new=5 ; ');
        O.Verify();
    end;

    [Test]
    procedure RenameMissing_And_RenameToExisting()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        Seed(2, 'b');
        L.Reset();
        R.Id := 99;
        asserterror R.Rename(100);
        O.ObserveError('rename_missing');
        O.Observe('events_missing', L.Text());
        L.Reset();
        R.DeleteAll();
        Seed(1, 'a');
        Seed(2, 'b');
        L.Reset();
        R.Get(1);
        asserterror R.Rename(2);
        O.ObserveError('rename_to_existing');
        O.Observe('events_to_existing', L.Text());
        O.Expect('rename_missing|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''99''');
        O.Expect('rename_missing|code', 'DB:RecordNotFound');
        O.Expect('events_missing', 'sub BeforeRename runtrigger=Yes old=99 new=100 ; trigger OnRename: old=99 new=100 ; extA OnRename ; ');
        O.Expect('rename_to_existing|text', 'The record in table PA Ev Row already exists. Identification fields and values: Id=''2''');
        O.Expect('rename_to_existing|code', 'DB:RecordExists');
        O.Expect('events_to_existing', 'sub BeforeRename runtrigger=Yes old=1 new=2 ; trigger OnRename: old=1 new=2 ; extA OnRename ; ');
        O.Verify();
    end;
}
