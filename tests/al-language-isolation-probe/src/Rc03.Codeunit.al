namespace ALLanguage.IsolationProbe;

// RC3: insert; Record insert after; B reaches no table, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: none, fail. C: reads.
codeunit 79480 "LT RC RC3"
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
        Help.WriteRow('RC3', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Error('RC3 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC3') <> 1 then
            Error('RC3: Initialize ran %1 times', Log.InitCount('RC3'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC3');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC3', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC3: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC3', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC3');
        Token := Help.NewToken();
        Help.DeleteRows('RC3');
        Help.WriteRow('RC3', 'INIT');
        Commit();
    end;
}
