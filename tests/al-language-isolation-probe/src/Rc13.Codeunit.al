namespace ALLanguage.IsolationProbe;

// RC13: insert; Record insert after; B inserts a row, then an asserterror, and passes. Fixtures: RcFixture.al.
// A: Insert of the sequence, write after (pre: none); passes, no Commit(). B: write, assert. C: reads.
codeunit 79490 "LT RC RC13"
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
        Help.WriteRow('RC13', 'A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC13', 'B');
        asserterror Error('RC13 B asserterror');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        // Control: Initialize ran once for A, B and C, so the token C reads is the one A used.
        if Log.InitCount('RC13') <> 1 then
            Error('RC13: Initialize ran %1 times', Log.InitCount('RC13'));
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC13');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC13', Name());
        if Actual <> 'state=cur=1 | rows=A,INIT | next=1 | after=cur=1' then
            Error('RC13: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC13', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Log.CountInit('RC13');
        Token := Help.NewToken();
        Help.DeleteRows('RC13');
        Help.WriteRow('RC13', 'INIT');
        Commit();
    end;
}
