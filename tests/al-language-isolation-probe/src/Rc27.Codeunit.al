namespace ALLanguage.IsolationProbe;

// RC27: insert; no table after; B: FindFirst without a filter, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: FindFirst without a filter, fail. C: reads.
codeunit 79437 "LT RC RC27"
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
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help2.FindNoFilter();
        Error('RC27 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC27') <> 1 then
            Error('RC27: Initialize ran %1 times', Log.InitCount('RC27'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC27');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC27', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC27: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC27', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC27');
        Token := Help.NewToken();
        Help.DeleteRows('RC27');
        Help.WriteRow('RC27', 'INIT');
        Commit();
    end;
}
