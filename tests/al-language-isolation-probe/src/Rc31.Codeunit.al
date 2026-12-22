namespace ALLanguage.IsolationProbe;

// RC31: insert; no table after; B: RecordRef Open and Close only, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: RecordRef Open and Close only, fail. C: reads.
codeunit 79441 "LT RC RC31"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Help2: Codeunit "LT RC Help2";
        Log: Codeunit "LT RC Log";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure A_SequenceAndTable()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help2.RefOpenClose();
        Error('RC31 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC31') <> 1 then
            Error('RC31: Initialize ran %1 times', Log.InitCount('RC31'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC31');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC31', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC31: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC31', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC31');
        Token := Help.NewToken();
        Help.DeleteRows('RC31');
        Help.WriteRow('RC31', 'INIT');
        Commit();
    end;
}
