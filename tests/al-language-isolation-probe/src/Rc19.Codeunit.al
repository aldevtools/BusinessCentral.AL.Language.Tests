namespace ALLanguage.IsolationProbe;

// RC19: insert; no table after; a second passing test A2 inserts a row; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79496 "LT RC RC19"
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
    end;

    [Test]
    procedure A2_Second()
    begin
        Initialize();
        Help.WriteRow('RC19', 'A2');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC19', 'B');
        Error('RC19 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC19') <> 1 then
            Error('RC19: Initialize ran %1 times', Log.InitCount('RC19'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC19');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC19', Name());
        if Actual <> 'state=cur=1 | rows=A2,INIT | next=1 | after=cur=1' then
            Error('RC19: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC19', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC19');
        Token := Help.NewToken();
        Help.DeleteRows('RC19');
        Help.WriteRow('RC19', 'INIT');
        Commit();
    end;
}
