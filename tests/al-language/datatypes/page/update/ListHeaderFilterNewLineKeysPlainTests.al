// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineKeysObjects.al
// What is pinned: a primary-key List whose OnNewRecord fills the filtered field: the header filter (Pick) leaves the cursor on the blank new line; then
//   TestPage moves, field writes, New, actions, filters and another header filter.
// Every test starts with OpenEdit and Pick = B. The test name is Page_Rows_Cell; the claim line gives the steps.
// Log: N; = OnNewRecord, G<no>; = OnAfterGetRecord of that row. A "shown" value ends with " at " and the No., the Set and
//   the page variable of the row the page stands on. "stored" lists No./Set/Note of the table at the end.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80154 "HFS Plain"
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
    procedure Plain_3_Read()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_First()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 shown', ' at B1/B/SB1');
        Observer.Expect('Close', 'GB1;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_FirstNext()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_Next()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Next', ' Next=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_Last()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Last(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Last();
        Observer.Observe('2 Last', Trace.Take() + ' Last=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Last', 'N;N; Last=Yes');
        Observer.Expect('3 shown', ' at B3/B/SB3');
        Observer.Expect('Close', 'GB3;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeNo()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeNote()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Note.SetValue('n'), "No.".SetValue('Y1'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Note.SetValue('n');
        P."No.".SetValue('Y1');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_NewType()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), New(), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.New();
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N; at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeNew()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), New(), "No.".SetValue('Y2'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.New();
        P."No.".SetValue('Y2');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N; at Y2/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,Y2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeNext()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Next', 'N; Next=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeAct()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'GY1;GY1;GY1;GB3;GB2;GB1; at Y1/B/SY1');
        Observer.Expect('Close', 'GY1;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_Add()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'G;GB1;GB1;GB2;GB3;GZ1;GZ2;GB1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_AddFirst()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), First(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', 'G;GB1;GB1;GB2;GB3;GZ1;GZ2;GB1;N; First=Yes');
        Observer.Expect('3 shown', ' at B1/B/SB1');
        Observer.Expect('Close', 'GB1;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_Nothing()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'G;GB1;GB1;GB2;GB3;GB1;N; at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_PickX()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_PickXType()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), "No.".SetValue('Y1'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        P."No.".SetValue('Y1');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N;N; at Y1/X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/X/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_PickXAdd()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Add.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N;N;GZ1;GZ2;GZ1;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Z1/X/,Z2/X/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_PickC()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS Plain";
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
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'GC1;GC2;GC1;N; at /C/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_GoKey()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), GoToKey('B2'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.GoToKey('B2');
        Observer.Observe('2 GoToKey', Trace.Take() + ' GoToKey=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 GoToKey', ' GoToKey=Yes');
        Observer.Expect('3 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_GoKeyC()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), GoToKey('C1'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.GoToKey('C1');
        Observer.Observe('2 GoToKey', Trace.Take() + ' GoToKey=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 GoToKey', 'N; GoToKey=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_GoRec()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), R.Get('B2'), GoToRecord(R), Close.
    var
        P: TestPage "HFS Plain";
        R: Record "HFS Row";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        R.Get('B2');
        Ok := P.GoToRecord(R);
        Observer.Observe('2 GoToRecord', Trace.Take() + ' GoToRecord=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 GoToRecord', ' GoToRecord=Yes');
        Observer.Expect('3 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_FindF()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), FindFirstField("No.", 'B2'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.FindFirstField("No.", 'B2');
        Observer.Observe('2 FindFirstField', Trace.Take() + ' FindFirstField=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 FindFirstField', ' FindFirstField=Yes');
        Observer.Expect('3 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_SetF()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Filter.SetFilter("No.", 'B2'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Filter.SetFilter("No.", 'B2');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'GB2; at B2/B/SB2');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_SetFX()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Filter.SetFilter("No.", 'Q'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Filter.SetFilter("No.", 'Q');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'N;N; at Q/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_Expand()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), IsExpanded(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.IsExpanded();
        Observer.Observe('2 Expanded', Trace.Take() + ' Expanded=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Expanded', ' Expanded=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_ReadEd()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".Editable(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P."No.".Editable();
        Observer.Observe('2 Editable', Trace.Take() + ' Editable=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Editable', ' Editable=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_PageEd()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), Editable(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Editable();
        Observer.Observe('2 PageEd', Trace.Take() + ' PageEd=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 PageEd', ' PageEd=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_NewTypeFirst()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), New(), "No.".SetValue('Y1'), First(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.New();
        P."No.".SetValue('Y1');
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', 'N; First=Yes');
        Observer.Expect('3 shown', ' at B1/B/SB1');
        Observer.Expect('Close', 'GB1;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeFirst()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeMidFirst()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('B15'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('B15');
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Ok := P.Next();
        Observer.Observe('3 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('4 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 Next', ' Next=Yes');
        Observer.Expect('4 shown', ' at B2/B/SB2');
        Observer.Expect('Close', 'GB2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B15/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypeMidNext()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('B15'), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('B15');
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 Next', 'N; Next=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B15/B/,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_TypePickC()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', 'GC2;GC1; at C2/C/SC2');
        Observer.Expect('Close', 'GC2;');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_FirstTypeNote()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        P.Note.SetValue('n');
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 First', ' First=Yes');
        Observer.Expect('3 shown', ' at B1/B/SB1');
        Observer.Expect('Close', 'GB1;');
        Observer.Expect('stored', 'A1/A/,B1/B/n,B2/B/,B3/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_3_OKType()
    // CLAIM: page Plain, 3 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Note.SetValue('m'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(3);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        P.Note.SetValue('m');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;GB1;GB2;GB3;GB1;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B1/B/,B2/B/,B3/B/,C1/C/,C2/C/,Y1/B/m,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_Read()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_First()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_FirstNext()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_Next()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Next(), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_Last()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Last(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Last();
        Observer.Observe('2 Last', Trace.Take() + ' Last=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Last', 'N;N; Last=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeNo()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_TypeNote()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Note.SetValue('n'), "No.".SetValue('Y1'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Note.SetValue('n');
        P."No.".SetValue('Y1');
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
    procedure Plain_0_NewType()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), New(), "No.".SetValue('Y1'), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.New();
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N; at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/n,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeNew()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), New(), "No.".SetValue('Y2'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.New();
        P."No.".SetValue('Y2');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N; at Y2/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,Y2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeNext()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Next', 'N; Next=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeAct()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Nothing.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GY1;GY1;GY1; at Y1/B/SY1');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_Add()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_AddFirst()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Add.Invoke(), First(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Add.Invoke();
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', 'GZ1;GZ2;GZ1;N; First=Yes');
        Observer.Expect('3 shown', ' at Z1/B/SZ1');
        Observer.Expect('Close', 'GZ1;');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Z1/B/,Z2/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_Nothing()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Nothing.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_PickX()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_PickXType()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), "No.".SetValue('Y1'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        P."No.".SetValue('Y1');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at Y1/X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/X/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_PickXAdd()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('X'), Add.Invoke(), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Pick.SetValue('X');
        P.Add.Invoke();
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N;GZ1;GZ2;GZ1;N; at /X/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Z1/X/,Z2/X/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_PickC()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS Plain";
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
    procedure Plain_0_GoKey()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), GoToKey('B2'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.GoToKey('B2');
        Observer.Observe('2 GoToKey', Trace.Take() + ' GoToKey=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 GoToKey', ' GoToKey=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_GoKeyC()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), GoToKey('C1'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.GoToKey('C1');
        Observer.Observe('2 GoToKey', Trace.Take() + ' GoToKey=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 GoToKey', ' GoToKey=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_FindF()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), FindFirstField("No.", 'B2'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.FindFirstField("No.", 'B2');
        Observer.Observe('2 FindFirstField', Trace.Take() + ' FindFirstField=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 FindFirstField', ' FindFirstField=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_SetF()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Filter.SetFilter("No.", 'B2'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Filter.SetFilter("No.", 'B2');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at B2/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_SetFX()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Filter.SetFilter("No.", 'Q'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.Filter.SetFilter("No.", 'Q');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'N;N; at Q/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_Expand()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), IsExpanded(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.IsExpanded();
        Observer.Observe('2 Expanded', Trace.Take() + ' Expanded=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Expanded', ' Expanded=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_ReadEd()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".Editable(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P."No.".Editable();
        Observer.Observe('2 Editable', Trace.Take() + ' Editable=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Editable', ' Editable=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_PageEd()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), Editable(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.Editable();
        Observer.Observe('2 PageEd', Trace.Take() + ' PageEd=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 PageEd', ' PageEd=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_NewTypeFirst()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), New(), "No.".SetValue('Y1'), First(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P.New();
        P."No.".SetValue('Y1');
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', 'N;N; First=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeFirst()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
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
        Observer.Expect('3 Next', 'N; Next=Yes');
        Observer.Expect('4 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeMidFirst()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('B15'), First(), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('B15');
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
        Observer.Expect('3 Next', 'N; Next=Yes');
        Observer.Expect('4 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B15/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypeMidNext()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('B15'), Next(), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('B15');
        Ok := P.Next();
        Observer.Observe('2 Next', Trace.Take() + ' Next=' + Format(Ok));
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 Next', 'N; Next=Yes');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,B15/B/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_TypePickC()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Pick.SetValue('C'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Pick.SetValue('C');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', 'GC2;GC1; at C2/C/SC2');
        Observer.Expect('Close', 'GC2;');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_FirstTypeNote()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), First(), Note.SetValue('n'), Close.
    var
        P: TestPage "HFS Plain";
        Ok: Boolean;
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        Ok := P.First();
        Observer.Observe('2 First', Trace.Take() + ' First=' + Format(Ok));
        P.Note.SetValue('n');
        Observer.Observe('3 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 First', ' First=No');
        Observer.Expect('3 shown', ' at /B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', '/B/n,A1/A/,C1/C/,C2/C/,');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_0_OKType()
    // CLAIM: page Plain, 0 rows in set B; OpenEdit, then Pick.SetValue('B'), "No.".SetValue('Y1'), Note.SetValue('n'), Note.SetValue('m'), Close.
    var
        P: TestPage "HFS Plain";
    begin
        Setup(0);
        P.OpenEdit();
        P.Pick.SetValue('B');
        Observer.Observe('1 before', Trace.Take());
        P."No.".SetValue('Y1');
        P.Note.SetValue('n');
        P.Note.SetValue('m');
        Observer.Observe('2 shown', Trace.Take() + ' at ' + P."No.".Value() + '/' + P."Set".Value() + '/' + P.Shown.Value());
        P.Close();
        Observer.Observe('Close', Trace.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('1 before', 'N;N;N;N;');
        Observer.Expect('2 shown', ' at Y1/B/');
        Observer.Expect('Close', '');
        Observer.Expect('stored', 'A1/A/,C1/C/,C2/C/,Y1/B/m,');
        Observer.Verify();
    end;
}
