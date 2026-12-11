namespace ALLanguage.IsolationProbe;

// RC24: insert; SetFilter and two FindFirst after; B inserts a row, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, SetFilter and two FindFirst after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79434 "LT RC RC24"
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
        Help2.FindTwice('RC24');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC24', 'B');
        Error('RC24 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC24') <> 1 then
            Error('RC24: Initialize ran %1 times', Log.InitCount('RC24'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC24');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC24', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC24: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC24', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC24');
        Token := Help.NewToken();
        Help.DeleteRows('RC24');
        Help.WriteRow('RC24', 'INIT');
        Commit();
    end;
}
