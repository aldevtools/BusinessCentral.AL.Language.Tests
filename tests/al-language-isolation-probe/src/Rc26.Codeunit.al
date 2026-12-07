namespace ALLanguage.IsolationProbe;

// RC26: insert; no table after; B: SetFilter only, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: SetFilter only, fail. C: reads.
codeunit 79436 "LT RC RC26"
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
        Help2.SetFilterOnly('RC26');
        Error('RC26 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC26') <> 1 then
            Error('RC26: Initialize ran %1 times', Log.InitCount('RC26'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC26');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC26', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC26: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC26', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC26');
        Token := Help.NewToken();
        Help.DeleteRows('RC26');
        Help.WriteRow('RC26', 'INIT');
        Commit();
    end;
}
