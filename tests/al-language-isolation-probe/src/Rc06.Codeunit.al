namespace ALLanguage.IsolationProbe;

// RC6: insert; temporary Record insert after; B inserts a row, fails. Fixtures: RcFixture.al.
// A: Insert of the sequence, temp after (pre: none); passes, no Commit(). B: write, fail. C: reads.
codeunit 79376 "LT RC RC6"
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
        Help.TempWrite('A');
    end;

    [Test]
    procedure B_Second()
    begin
        Initialize();
        Help.WriteRow('RC6', 'B');
        Error('RC6 B fails on purpose');
    end;

    [Test]
    procedure C_ReadsAndAsserts()
    var
        Actual: Text;
    begin
        Initialize();
        Actual := 'state=' + Help.State(Name());
        Actual += ' | rows=' + Help.Rows('RC6');
        Actual += ' | next=' + Help.NextText(Name());
        Actual += ' | after=' + Help.State(Name());
        Log.Remember('RC6', Name());
        if Actual <> 'state=missing | rows=INIT | next=missing | after=missing' then
            Error('RC6: %1', Actual);
    end;

    local procedure Name(): Text
    begin
        exit(Help.SeqName('RC6', Token));
    end;

    // The first call deletes earlier rows, writes the INIT row and commits.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        IsInitialized := true;
        Token := Help.NewToken();
        Help.DeleteRows('RC6');
        Help.WriteRow('RC6', 'INIT');
        Commit();
    end;
}
