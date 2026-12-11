namespace ALLanguage.IsolationProbe;

// RC12: insert; Record insert after; B inserts a row and passes. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: write, pass. C: reads.
codeunit 79489 "LT RC RC12"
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
        Help.WriteRow('RC12', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC12', 'B');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC12') <> 1 then
            Error('RC12: Initialize ran %1 times', Log.InitCount('RC12'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC12');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC12', Name());
        if Actual <> 'state=cur=1 | rows=A,B,INIT | next=1 | after=cur=1' then
            Error('RC12: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC12', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC12');
        Token := Help.NewToken();
        Help.DeleteRows('RC12');
        Help.WriteRow('RC12', 'INIT');
        Commit();
    end;
}
