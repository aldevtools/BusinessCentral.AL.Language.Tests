namespace ALLanguage.IsolationProbe;

// RC30: insert; no table after; B: RecordRef Open, FindFirst, Close, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: RecordRef Open, FindFirst, Close, fail. C: reads.
codeunit 79440 "LT RC RC30"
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
        Help.RefRead('RC30');
        Error('RC30 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC30') <> 1 then
            Error('RC30: Initialize ran %1 times', Log.InitCount('RC30'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC30');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC30', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC30: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC30', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC30');
        Token := Help.NewToken();
        Help.DeleteRows('RC30');
        Help.WriteRow('RC30', 'INIT');
        Commit();
    end;
}
