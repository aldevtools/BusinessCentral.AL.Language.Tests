namespace ALLanguage.IsolationProbe;

// RC17: Delete of a committed sequence; no table after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Delete of the sequence, none after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79494 "LT RC RC17"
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
        NumberSequence.Delete(Name());
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC17', 'B');
        Error('RC17 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC17') <> 1 then
            Error('RC17: Initialize ran %1 times', Log.InitCount('RC17'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC17');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC17', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC17: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC17', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row, makes the sequence and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC17');
        Token := Help.NewToken();
        Help.DeleteRows('RC17');
        Help.WriteRow('RC17', 'INIT');
        NumberSequence.Insert(Name(), 1, 1);
        Commit();
    end;
}
