namespace ALLanguage.IsolationProbe;

// RC25: insert; no table after; B: SetFilter and FindFirst, no row matches, fails. Fixtures: RcFixture.al, Rc21Fixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: SetFilter and FindFirst, no row matches, fail. C: reads.
codeunit 79435 "LT RC RC25"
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
        Help2.FindNoMatch('RC25');
        Error('RC25 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC25') <> 1 then
            Error('RC25: Initialize ran %1 times', Log.InitCount('RC25'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC25');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC25', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC25: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC25', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC25');
        Token := Help.NewToken();
        Help.DeleteRows('RC25');
        Help.WriteRow('RC25', 'INIT');
        Commit();
    end;
}
