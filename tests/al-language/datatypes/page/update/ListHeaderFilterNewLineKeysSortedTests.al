// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineKeysObjects.al
// What is pinned: Lists whose OnNewRecord fills the primary key, with a secondary-key SourceTableView, or both: the header filter (Pick) leaves the cursor on the blank new line; then
//   TestPage moves, field writes, New, actions, filters and another header filter.
// Every test starts with OpenEdit and Pick = B. The test name is Page_Rows_Cell; the claim line gives the steps.
// Log: N; = OnNewRecord, G<no>; = OnAfterGetRecord of that row. A "shown" value ends with " at " and the No., the Set and
//   the page variable of the row the page stands on. "stored" lists No./Set/Note of the table at the end.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80155 "HFS Sorted"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "HFS Log";

    local procedure Row(N: Code[20]; S: Code[10]; K: Integer)
    var
        R: Record "HFS Row";
    begin
        R."No." := N;
        R."Set" := S;
        R.Rank := K;
        R.Insert();
    end;

    local procedure Setup(Rows: Integer)
    var
        R: Record "HFS Row";
    begin
        R.DeleteAll();
        Row('A1', 'A', 10);
        Row('C1', 'C', 10);
        Row('C2', 'C', 20);
        if Rows >= 1 then
            Row('B1', 'B', 30);
        if Rows >= 2 then
            Row('B2', 'B', 20);
        if Rows >= 3 then
            Row('B3', 'B', 10);
        Trace.Take();
    end;

    local procedure Stored() Result: Text
    var
        R: Record "HFS Row";
    begin
        if R.FindSet() then
            repeat
                Result += R."No." + '/' + R."Set" + '/' + R.Note + ',';
            until R.Next() = 0;
    end;

    [Test]
    procedure NewKey_3_Read()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_First()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 shown', ' at B1/B/SB1');
        Observer.Expect('Close', 'GB1;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_FirstNext()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_Next()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_TypeNo()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_Add()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', 'GB15;GB2;GB2;GB3;GZ1;GZ2;GB2;GB1;N; at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_Nothing()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', 'GB15;GB2;GB2;GB3;GB2;GB1;N; at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_PickX()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', 'N;N; at B15/X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_3_PickC()
    // CLAIM: page NewKey, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB2;GB3;GB2;GB1;N;');
        Observer.Expect('2 shown', 'GC1;GC2;GC1;N; at B15/C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_Read()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_First()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_FirstNext()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 Next', ' Next=No');
        Observer.Expect('4 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_Next()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS NewKey";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_TypeNo()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_Add()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GZ1;GZ2;GZ1;N; at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_Nothing()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at B15/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_PickX()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at B15/X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewKey_0_PickC()
    // CLAIM: page NewKey, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS NewKey";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GC1;GC2;GC1;N; at B15/C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_Read()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_First()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 shown', ' at B3/B/SB3');
        Observer.Expect('Close', 'GB3;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_FirstNext()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_Next()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_TypeNo()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_Add()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'G;GB3;GB3;GB2;GB1;GB3;GZ2;GZ1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_Nothing()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'G;GB3;GB3;GB2;GB1;GB3;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_PickX()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'GB3;N;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_3_PickC()
    // CLAIM: page ByRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'GB3;GC1;GC2;GC1;N; at /C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_Read()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_First()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_FirstNext()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 Next', ' Next=No');
        Observer.Expect('4 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_Next()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS ByRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_TypeNo()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_Add()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GZ1;GZ2;GZ1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_Nothing()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_PickX()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure ByRank_0_PickC()
    // CLAIM: page ByRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS ByRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GC1;GC2;GC1;N; at /C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_Read()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_First()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 shown', ' at B3/B/SB3');
        Observer.Expect('Close', 'GB3;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_FirstNext()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_Next()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_TypeNo()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_Add()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'G;GB3;GB3;GB2;GB1;GB3;GZ2;GZ1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_Nothing()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'G;GB3;GB3;GB2;GB1;GB3;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_PickX()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'GB3;N;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_3_PickC()
    // CLAIM: page NewRank, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB3;GB2;GB1;GB3;N;');
        Observer.Expect('2 shown', 'GB3;GC1;GC2;GC1;N; at /C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_Read()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_First()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_FirstNext()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 Next', ' Next=No');
        Observer.Expect('4 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_Next()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS NewRank";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_TypeNo()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_Add()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GZ2;GZ1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_Nothing()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_PickX()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewRank_0_PickC()
    // CLAIM: page NewRank, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS NewRank";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GC1;GC2;GC1;N; at /C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;
}
