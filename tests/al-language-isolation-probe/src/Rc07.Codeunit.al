namespace ALLanguage.IsolationProbe;

// RC7: insert; no table after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, none after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79484 "LT RC RC7"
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
        Help.WriteRow('RC7', 'B');
        Error('RC7 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC7') <> 1 then
            Error('RC7: Initialize ran %1 times', Log.InitCount('RC7'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC7');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC7', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC7: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC7', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC7');
        Token := Help.NewToken();
        Help.DeleteRows('RC7');
        Help.WriteRow('RC7', 'INIT');
        Commit();
    end;
}
