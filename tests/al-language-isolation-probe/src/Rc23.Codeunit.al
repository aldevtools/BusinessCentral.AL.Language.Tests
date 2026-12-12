namespace ALLanguage.IsolationProbe;

// RC23: insert; FindFirst without a filter after; B inserts a row, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, FindFirst without a filter after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79433 "LT RC RC23"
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
        Help2.FindNoFilter();
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC23', 'B');
        Error('RC23 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC23') <> 1 then
            Error('RC23: Initialize ran %1 times', Log.InitCount('RC23'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC23');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC23', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC23: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC23', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC23');
        Token := Help.NewToken();
        Help.DeleteRows('RC23');
        Help.WriteRow('RC23', 'INIT');
        Commit();
    end;
}
