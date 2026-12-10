namespace ALLanguage.IsolationProbe;

// RC29: insert; RecordRef Open and FindFirst, no Close, after; B inserts a row, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, RecordRef Open and FindFirst, no Close, after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79439 "LT RC RC29"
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
        Help2.RefFindNoClose();
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC29', 'B');
        Error('RC29 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC29') <> 1 then
            Error('RC29: Initialize ran %1 times', Log.InitCount('RC29'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC29');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC29', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC29: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC29', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC29');
        Token := Help.NewToken();
        Help.DeleteRows('RC29');
        Help.WriteRow('RC29', 'INIT');
        Commit();
    end;
}
