namespace ALLanguage.IsolationProbe;

// RC11: Delete of a committed sequence; Record insert after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Delete of the sequence, write after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79488 "LT RC RC11"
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
        NumberSequence.Delete(Name());
        Help.WriteRow('RC11', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC11', 'B');
        Error('RC11 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC11') <> 1 then
            Error('RC11: Initialize ran %1 times', Log.InitCount('RC11'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC11');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC11', Name());
        if Actual <> 'state=missing | rows=A,INIT | next=missing | after=missing' then
            Error('RC11: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC11', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row, makes the sequence and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC11');
        Token := Help.NewToken();
        Help.DeleteRows('RC11');
        Help.WriteRow('RC11', 'INIT');
        NumberSequence.Insert(Name(), 1, 1);
        Commit();
    end;
}
