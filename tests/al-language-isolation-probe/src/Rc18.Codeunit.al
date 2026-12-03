namespace ALLanguage.IsolationProbe;

// RC18: insert; Record insert after; a second passing test A2 reaches no table; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79495 "LT RC RC18"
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
        NumberSequence.Insert(Name(), 1, 1);
        Help.WriteRow('RC18', 'A');
    end;

    [Test]
    procedure A2_Second()
    begin
        Initialize();
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC18', 'B');
        Error('RC18 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC18') <> 1 then
            Error('RC18: Initialize ran %1 times', Log.InitCount('RC18'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC18');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC18', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC18: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC18', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC18');
        Token := Help.NewToken();
        Help.DeleteRows('RC18');
        Help.WriteRow('RC18', 'INIT');
        Commit();
    end;
}
