namespace ALLanguage.IsolationProbe;

// RC21: insert; SetFilter only after; B inserts a row, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, SetFilter only after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79431 "LT RC RC21"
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
        Help2.SetFilterOnly('RC21');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC21', 'B');
        Error('RC21 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC21') <> 1 then
            Error('RC21: Initialize ran %1 times', Log.InitCount('RC21'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC21');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC21', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC21: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC21', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC21');
        Token := Help.NewToken();
        Help.DeleteRows('RC21');
        Help.WriteRow('RC21', 'INIT');
        Commit();
    end;
}
