namespace ALLanguage.IsolationProbe;

// RC14: insert; no table after; B reaches no table, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: none, fail. C: reads.
codeunit 79491 "LT RC RC14"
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
        Error('RC14 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC14') <> 1 then
            Error('RC14: Initialize ran %1 times', Log.InitCount('RC14'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC14');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC14', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC14: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC14', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC14');
        Token := Help.NewToken();
        Help.DeleteRows('RC14');
        Help.WriteRow('RC14', 'INIT');
        Commit();
    end;
}
