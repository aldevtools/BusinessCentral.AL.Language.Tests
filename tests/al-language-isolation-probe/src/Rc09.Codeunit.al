namespace ALLanguage.IsolationProbe;

// RC9: insert and Next; Record insert after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert + Next of the sequence, write after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79486 "LT RC RC9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Log: Codeunit "LT RC Log";
        IsInitialized: Boolean;
        Token: Text;
        Dummy: BigInteger;

    [Test]
    procedure A_SequenceAndTable()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        Dummy := NumberSequence.Next(Name());
        Help.WriteRow('RC9', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC9', 'B');
        Error('RC9 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC9') <> 1 then
            Error('RC9: Initialize ran %1 times', Log.InitCount('RC9'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC9');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC9', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=2 | after=cur=2' then
            Error('RC9: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC9', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC9');
        Token := Help.NewToken();
        Help.DeleteRows('RC9');
        Help.WriteRow('RC9', 'INIT');
        Commit();
    end;
}
