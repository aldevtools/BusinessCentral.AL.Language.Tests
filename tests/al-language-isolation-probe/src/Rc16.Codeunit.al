namespace ALLanguage.IsolationProbe;

// RC16: Restart of a committed sequence; no table after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Restart of the sequence, none after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79493 "LT RC RC16"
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
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC16', 'B');
        Error('RC16 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC16') <> 1 then
            Error('RC16: Initialize ran %1 times', Log.InitCount('RC16'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC16');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC16', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC16: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC16', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row, makes the sequence and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC16');
        Token := Help.NewToken();
        Help.DeleteRows('RC16');
        Help.WriteRow('RC16', 'INIT');
        NumberSequence.Insert(Name(), 1, 1);
        Commit();
    end;
}
