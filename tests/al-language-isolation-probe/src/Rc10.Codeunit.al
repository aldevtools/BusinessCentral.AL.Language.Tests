namespace ALLanguage.IsolationProbe;

// RC10: Restart of a committed sequence; Record insert after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Restart of the sequence, write after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79487 "LT RC RC10"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Log: Codeunit "LT RC Log";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure A_SequenceAndTable()
    begin
        Initialize();
        NumberSequence.Restart(Name(), 500);
        Help.WriteRow('RC10', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC10', 'B');
        Error('RC10 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC10') <> 1 then
            Error('RC10: Initialize ran %1 times', Log.InitCount('RC10'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC10');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC10', Name());
        if Actual <> 'state=cur=500 | rows=A,INIT | next=500 | after=cur=500' then
            Error('RC10: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC10', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row, makes the sequence and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC10');
        Token := Help.NewToken();
        Help.DeleteRows('RC10');
        Help.WriteRow('RC10', 'INIT');
        NumberSequence.Insert(Name(), 1, 1);
        Commit();
    end;
}
