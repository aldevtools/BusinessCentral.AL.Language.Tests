namespace ALLanguage.IsolationProbe;

// RC22: insert; SetFilter and FindFirst, no row matches, after; B inserts a row, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, SetFilter and FindFirst, no row matches, after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79432 "LT RC RC22"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "LT RC Help";
        Help2: Codeunit "LT RC Help2";
        Log: Codeunit "LT RC Log";
        IsInitialized: Boolean;
        Token: Text;

    [Test]
    procedure A_SequenceAndTable()
    begin
        Initialize();
        NumberSequence.Insert(Name(), 1, 1);
        Help2.FindNoMatch('RC22');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC22', 'B');
        Error('RC22 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC22') <> 1 then
            Error('RC22: Initialize ran %1 times', Log.InitCount('RC22'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC22');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC22', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC22: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC22', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC22');
        Token := Help.NewToken();
        Help.DeleteRows('RC22');
        Help.WriteRow('RC22', 'INIT');
        Commit();
    end;
}
