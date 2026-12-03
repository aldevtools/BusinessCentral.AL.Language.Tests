// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56275 "PA Event Contracts Modify"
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
    procedure Modify_Events_TriggerFalseAndTrue()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(1, 'a');
        R.Get(1);
        L.Reset();
        R.Name := 'b';
        R.Modify(false);
        O.Observe('modify_false', L.Text());
        L.Reset();
        R.Name := 'c';
        R.Modify(true);
        O.Observe('modify_true', L.Text());
        L.Reset();
        R.Name := 'd';
        R.Modify();
        O.Observe('modify_default', L.Text());
        O.Expect('modify_false', 'sub BeforeModify runtrigger=No xrec.Name=b ; sub AfterModify runtrigger=No xrec.Name=b ; ');
        O.Expect('modify_true', 'sub BeforeModify runtrigger=Yes xrec.Name=c ; trigger OnModify: xrec.Name=c ; extA OnModify: xrec.Name=c ; sub AfterModify runtrigger=Yes xrec.Name=c ; ');
        O.Expect('modify_default', 'sub BeforeModify runtrigger=No xrec.Name=d ; sub AfterModify runtrigger=No xrec.Name=d ; ');
        O.Verify();
    end;

    [Test]
    procedure ModifyMissing_BeforeEventFires()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        L.Reset();
        R.Id := 99;
        asserterror R.Modify(true);
        O.ObserveError('modify_missing');
        O.Observe('events', L.Text());
        O.Expect('modify_missing|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''99''');
        O.Expect('modify_missing|code', 'DB:RecordNotFound');
        O.Expect('events', 'sub BeforeModify runtrigger=Yes xrec.Name= ; trigger OnModify: xrec.Name= ; extA OnModify: xrec.Name= ; ');
        O.Verify();
    end;

    [Test]
    procedure RecordErrors_GetMissing_TestField_Modify()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        asserterror R.Get(77);
        O.ObserveError('get_missing');
        R.Id := 5;
        R.Name := 'x';
        asserterror R.Modify();
        O.ObserveError('modify_missing_no_trigger_arg');
        asserterror R.Delete();
        O.ObserveError('delete_missing');
        Seed(5, 'x');
        R.Id := 5;
        R.Reset();
        R.SetRange(Id, 1000);
        asserterror R.FindFirst();
        O.ObserveError('findfirst_empty');
        asserterror R.FindLast();
        O.ObserveError('findlast_empty');
        asserterror R.FindSet();
        O.ObserveError('findset_empty');
        R.Reset();
        R.DeleteAll();
        Seed(5, 'x');
        R.Get(5);
        asserterror R.TestField(Name, 'other');
        O.ObserveError('testfield_value');
        asserterror R.TestField(Val);
        O.ObserveError('testfield_zero');
        O.Expect('get_missing|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''77''');
        O.Expect('get_missing|code', 'DB:RecordNotFound');
        O.Expect('modify_missing_no_trigger_arg|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''5''');
        O.Expect('modify_missing_no_trigger_arg|code', 'DB:RecordNotFound');
        O.Expect('delete_missing|text', 'The PA Ev Row does not exist. Identification fields and values: Id=''5''');
        O.Expect('delete_missing|code', 'DB:RecordNotFound');
        O.Expect('findfirst_empty|text', 'There is no PA Ev Row within the filter.\\Filters: Id: 1000');
        O.Expect('findfirst_empty|code', 'DB:NothingInsideFilter');
        O.Expect('findlast_empty|text', 'There is no PA Ev Row within the filter.\\Filters: Id: 1000');
        O.Expect('findlast_empty|code', 'DB:NothingInsideFilter');
        O.Expect('findset_empty|text', 'There is no PA Ev Row within the filter.\\Filters: Id: 1000');
        O.Expect('findset_empty|code', 'DB:NothingInsideFilter');
        O.Expect('testfield_value|text', 'Name must be equal to ''other''  in PA Ev Row: Id=5. Current value is ''x''.');
        O.Expect('testfield_value|code', 'TestField');
        O.Expect('testfield_zero|text', 'Val must have a value in PA Ev Row: Id=5. It cannot be zero or empty.');
        O.Expect('testfield_zero|code', 'TestField');
        O.Verify();
    end;
}
