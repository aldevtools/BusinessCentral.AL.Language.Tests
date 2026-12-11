namespace ALLanguage.IsolationProbe;

// RC8: Record insert before the insert, none after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, none after (pre: write); passes, no Commit(). B: write, fail. C: reads.
codeunit 79485 "LT RC RC8"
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
        Help.WriteRow('RC8', 'A');
        NumberSequence.Insert(Name(), 1, 1);
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC8', 'B');
        Error('RC8 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC8') <> 1 then
            Error('RC8: Initialize ran %1 times', Log.InitCount('RC8'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC8');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC8', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC8: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC8', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC8');
        Token := Help.NewToken();
        Help.DeleteRows('RC8');
        Help.WriteRow('RC8', 'INIT');
        Commit();
    end;
}
