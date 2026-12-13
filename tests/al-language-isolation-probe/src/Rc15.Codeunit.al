namespace ALLanguage.IsolationProbe;

// RC15: insert; no table after; B reads a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: read, fail. C: reads.
codeunit 79492 "LT RC RC15"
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
    procedure B_Second()
    begin
        Initialize();
        Help.ReadRows('RC15');
        Error('RC15 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC15') <> 1 then
            Error('RC15: Initialize ran %1 times', Log.InitCount('RC15'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC15');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC15', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC15: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC15', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC15');
        Token := Help.NewToken();
        Help.DeleteRows('RC15');
        Help.WriteRow('RC15', 'INIT');
        Commit();
    end;
}
