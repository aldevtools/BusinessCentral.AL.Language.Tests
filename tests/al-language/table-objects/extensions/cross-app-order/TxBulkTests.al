// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); cross-app fixtures tests/al-language-tx-* (T holds the tables, S1 and S2 extend them,
//   R, Q, V, W extend two of them, E extends the bulk tables, SUB subscribes to them, Z depends on S2 and extends nothing)
// Probe: measured on a local BC 27.5, 28.5 and 29.0 service tier (al-runner pull request 10793).
// Facts: what a table extension trigger and a subscriber of another app see when ModifyAll or DeleteAll runs over a table with the current key set to
//   a secondary key and a filter: the row key (CurrentKey of Rec and xRec) is the primary key, the filters stay, and the stored rows are the same
//   whether the extensions sit in the table's own app or in a second app and whether a subscriber app exists. This app depends on T only.
// BC versions: 27, 28, 29

codeunit 65107 "LT TX Bulk Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Bulk_B1_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B1_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B1";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_RunTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;5/;5/;5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_ModifyAll_NoTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;5/;5/;5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_RunTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B2_DeleteAll_NoTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B2";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/rk=No.|xk=No.;5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_RunTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes T.OM rk=No. xk=No. E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/rk=No.|xk=No.;5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_ModifyAll_NoTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;5/rk=No.|xk=No.;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_RunTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B3_DeleteAll_NoTrigger_Rows5()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B3";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'T.OM rk=No. xk=No. E.OM rk=No. xk=No.');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'T.OM rk=No. xk=No. E.OM rk=No. xk=No. T.OM rk=No. xk=No. E.OM rk=No. xk=No.');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', '');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', '');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'T.OD rf=No.: 1..100 E.OD rf=No.: 1..100');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'T.OD rf=No.: 1..100 E.OD rf=No.: 1..100 T.OD rf=No.: 1..100 E.OD rf=No.: 1..100');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', '');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B6_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B6";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', '');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B7_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B7";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_ModifyAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_ModifyAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=Yes E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes SUB.BM rk=No. xk=No. rt=Yes E.OM rk=No. xk=No. SUB.AM rk=No. xk=No. rt=Yes');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_ModifyAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_ModifyAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.ModifyAll(Qty, 5, false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Rows := '';
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Qty) + '/' + Row.Note + ';';
            until Row.Next() = 0;
        Observer.Observe('rows', Rows);
        Observer.Expect('log', 'SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No SUB.BM rk=No. xk=No. rt=No SUB.AM rk=No. xk=No. rt=No');
        Observer.Expect('rows', '5/;5/;');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_DeleteAll_RunTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_DeleteAll_RunTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=Yes E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes SUB.BD rf=No.: 1..100 rt=Yes E.OD rf=No.: 1..100 SUB.AD rf=No.: 1..100 rt=Yes');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_DeleteAll_NoTrigger_Rows1()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 1 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Bulk_B8_DeleteAll_NoTrigger_Rows2()
    var
        Log: Codeunit "LT TX Bulk Log";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TX B8";
        i: Integer;
        Rows: Text;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init(); Row."No." := i; Row.Name := 'n' + Format(i); Row.Insert(false);
        end;
        Row.Reset(); Row.SetCurrentKey(Name); Row.SetRange("No.", 1, 100);
        Log.Take();
        Row.DeleteAll(false);
        Observer.Observe('log', Log.Take());
        Row.Reset();
        Observer.Observe('left', Format(Row.Count()));
        Observer.Expect('log', 'SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No SUB.BD rf=No.: 1..100 rt=No SUB.AD rf=No.: 1..100 rt=No');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

}
