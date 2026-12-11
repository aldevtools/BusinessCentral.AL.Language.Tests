namespace ALLanguage.IsolationProbe;

// RC4: insert; Record read after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, read after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79481 "LT RC RC4"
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
        Help.ReadRows('RC4');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC4', 'B');
        Error('RC4 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC4') <> 1 then
            Error('RC4: Initialize ran %1 times', Log.InitCount('RC4'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC4');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC4', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC4: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC4', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC4');
        Token := Help.NewToken();
        Help.DeleteRows('RC4');
        Help.WriteRow('RC4', 'INIT');
        Commit();
    end;
}
