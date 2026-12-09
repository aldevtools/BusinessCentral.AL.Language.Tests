namespace ALLanguage.IsolationProbe;

// RC20: Restart of a committed sequence; no table after; a second passing test A2 inserts a row; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Restart of the sequence, none after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79497 "LT RC RC20"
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
    end;

    [Test]
    procedure A2_Second()
    begin
        Initialize();
        Help.WriteRow('RC20', 'A2');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC20', 'B');
        Error('RC20 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC20') <> 1 then
            Error('RC20: Initialize ran %1 times', Log.InitCount('RC20'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC20');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC20', Name());
        if Actual <> 'state=cur=500 | rows=A2,INIT | next=500 | after=cur=500' then
            Error('RC20: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC20', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row, makes the sequence and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC20');
        Token := Help.NewToken();
        Help.DeleteRows('RC20');
        Help.WriteRow('RC20', 'INIT');
        NumberSequence.Insert(Name(), 1, 1);
        Commit();
    end;
}
