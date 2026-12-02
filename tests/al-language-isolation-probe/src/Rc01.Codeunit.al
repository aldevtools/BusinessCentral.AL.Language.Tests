namespace ALLanguage.IsolationProbe;

// RC1: insert; Record insert after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79478 "LT RC RC1"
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
        Help.WriteRow('RC1', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC1', 'B');
        Error('RC1 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC1') <> 1 then
            Error('RC1: Initialize ran %1 times', Log.InitCount('RC1'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC1');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC1', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC1: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC1', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC1');
        Token := Help.NewToken();
        Help.DeleteRows('RC1');
        Help.WriteRow('RC1', 'INIT');
        Commit();
    end;
}
