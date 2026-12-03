namespace ALLanguage.IsolationProbe;

// RC5: insert; RecordRef read after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, ref after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79482 "LT RC RC5"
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
        Help.RefRead('RC5');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC5', 'B');
        Error('RC5 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC5') <> 1 then
            Error('RC5: Initialize ran %1 times', Log.InitCount('RC5'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC5');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC5', Name());
        if Actual <> 'state=cur=1 | rows=INIT | next=1 | after=cur=1' then
            Error('RC5: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC5', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC5');
        Token := Help.NewToken();
        Help.DeleteRows('RC5');
        Help.WriteRow('RC5', 'INIT');
        Commit();
    end;
}
