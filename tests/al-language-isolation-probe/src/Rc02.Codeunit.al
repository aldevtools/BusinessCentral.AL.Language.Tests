namespace ALLanguage.IsolationProbe;

// RC2: insert; Record insert after; B reads a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: read, fail. C: reads.
codeunit 79479 "LT RC RC2"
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
        Help.WriteRow('RC2', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.ReadRows('RC2');
        Error('RC2 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC2') <> 1 then
            Error('RC2: Initialize ran %1 times', Log.InitCount('RC2'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC2');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC2', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC2: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC2', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC2');
        Token := Help.NewToken();
        Help.DeleteRows('RC2');
        Help.WriteRow('RC2', 'INIT');
        Commit();
    end;
}
