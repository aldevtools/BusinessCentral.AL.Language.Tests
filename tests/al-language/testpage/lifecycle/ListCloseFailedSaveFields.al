// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects (see the local object lines): tables, list and card pages, the log codeunit 65106 and the codeunits
//   that the OnModifyRecord of a page runs
// Probe: al-runner (the save of a modified row of a List page when TestPage.Close() runs, and the shapes of a real page and codeunit that the first cells
//   of the earlier probe left open). Each cell opens the page for edit, goes to a stored row, writes the field or fields, then closes the page, and
//   records: the error code of the Close, a marker for each step reached (open, goto, set, closed), the triggers that ran (table OnModify, page
//   OnModifyRecord, OnQueryClosePage, OnClosePage, the codeunit), the error code of a second Close, and the stored row afterwards.
// Facts (BC 29): a failed save at Close() raises TestWrapped for a write to a Text, Date, Decimal, Integer, Boolean, Enum or Code field, at any position,
//   with one or several fields, and for a cleared field, when the table's OnModify raises. When the page's OnModifyRecord runs a codeunit with
//   Codeunit.Run (plain call) and the codeunit raises, Close raises TestWrapped with the codeunit's own error text, whatever the page returns; with
//   `if Codeunit.Run(...)` the error is swallowed and Close succeeds. A codeunit that modifies the stored row while the page returns true
//   makes Close raise TestWrapped with the "information on the page is not up-to-date" text. In the whole shape of a real page (AutoIncrement key,
//   codeunit run from OnModifyRecord, exit(false)), a date set to another value saves without error (the save goes through the codeunit), and a
//   cleared date raises TestWrapped with the codeunit's error text; OnQueryClosePage and OnClosePage then do not run. The same on a Card. After a
//   failed Close the page is still open: a second Close succeeds, then the page is closed.
// local object: the fixtures are tables, pages and codeunits whose own triggers and properties are what the cells vary.
// BC versions: 27, 28, 29 by CI

codeunit 65136 "LCF Close Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LCF Log";

    local procedure Initialize()
    var
        A: Record "LCF Row";
        B: Record "LCF Row Plain";
        W: Record "LCF Row Whole";
        I: Record "LCF Row Id";
        Pr: Record "LCF Row Props";
        P0: Record "LCF Row Start";
        P1: Record "LCF Row Amount";
        P2: Record "LCF Row Qty";
        P3: Record "LCF Row Flag";
        P4: Record "LCF Row Kind";
        P5: Record "LCF Row Ref";
    begin
        A.DeleteAll(false);
        B.DeleteAll(false);
        W.DeleteAll(false);
        I.DeleteAll(false);
        Pr.DeleteAll(false);
        P0.DeleteAll(false);
        P1.DeleteAll(false);
        P2.DeleteAll(false);
        P3.DeleteAll(false);
        P4.DeleteAll(false);
        P5.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ObserveError(Name: Text)
    begin
        Observer.Observe(Name + ' error', GetLastErrorCode() + ' own=' + Format(StrPos(GetLastErrorText(), 'LCF refused') > 0) + ' date=' + Format(StrPos(GetLastErrorText(), 'Enter the start date') > 0));

        ClearLastError();
    end;

    local procedure ObserveStored(RowVar: Variant; Name: Text)
    var
        Ref: RecordRef;
        Ref2: RecordRef;
        F: FieldRef;
        i: Integer;
        S: Text;
    begin
        Ref.GetTable(RowVar);
        Ref2.Open(Ref.Number);
        Ref2.SetPosition(Ref.GetPosition());
        if not Ref2.Find('=') then begin
            Observer.Observe(Name, 'no row');
            exit;
        end;
        for i := 1 to Ref2.FieldCount do begin
            F := Ref2.FieldIndex(i);
            if F.Class = FieldClass::Normal then
                if F.Name = 'Id' then
                    S += 'Id=set|'
                else
                    S += F.Name + '=' + Format(F.Value, 0, 9) + '|';
        end;
        Observer.Observe(Name, S);
    end;

    [Test]
    procedure A_Write_Name()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Note()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Note.SetValue('changed');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Start()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Amount()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Amount.SetValue(2.5);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Qty()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Qty.SetValue(4);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Flag()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Flag.SetValue(true);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Kind()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Kind.SetValue(Enum::"LCF Kind"::Two);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_Ref()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Ref.SetValue('REF2');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Baseline_WriteName_FirstOutsideKey()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Name()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Note()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Note.SetValue('');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Start()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(0D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Amount()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Amount.SetValue(0);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Qty()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Qty.SetValue(0);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Flag()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Flag.SetValue(false);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Kind()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Kind.SetValue(Enum::"LCF Kind"::One);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Clear_Ref()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Flag := true;
        Row.Kind := Row.Kind::Two;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Ref.SetValue('');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=true|Kind=1|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_NameAndStart()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_StartAndAmount()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            P.Amount.SetValue(2.5);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_AllFields()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            P.Note.SetValue('changed');
            P.Start.SetValue(20260101D);
            P.Amount.SetValue(2.5);
            P.Qty.SetValue(4);
            P.Flag.SetValue(true);
            P.Kind.SetValue(Enum::"LCF Kind"::Two);
            P.Ref.SetValue('REF2');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure A_Write_NoTableFailure_Control()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=first|Start=2026-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Start_FirstOutsideKey()
    var
        Row: Record "LCF Row Start";
        P: TestPage "LCF List Start";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Start=2025-01-01|Name=first|Note=first|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Amount_FirstOutsideKey()
    var
        Row: Record "LCF Row Amount";
        P: TestPage "LCF List Amount";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Amount.SetValue(2.5);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Amount=1.5|Name=first|Note=first|Start=2025-01-01|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Qty_FirstOutsideKey()
    var
        Row: Record "LCF Row Qty";
        P: TestPage "LCF List Qty";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Qty.SetValue(4);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Qty=3|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Flag_FirstOutsideKey()
    var
        Row: Record "LCF Row Flag";
        P: TestPage "LCF List Flag";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Flag.SetValue(true);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Flag=false|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Kind_FirstOutsideKey()
    var
        Row: Record "LCF Row Kind";
        P: TestPage "LCF List Kind";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Kind.SetValue(Enum::"LCF Kind"::Two);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Kind=0|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Pos_Ref_FirstOutsideKey()
    var
        Row: Record "LCF Row Ref";
        P: TestPage "LCF List Ref";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Ref.SetValue('REF2');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Ref=REF1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure F5_IntegerAutoIncrementKey_WriteName()
    var
        Row: Record "LCF Row Id";
        P: TestPage "LCF List Id";
    begin
        Initialize();
        Row.Name := 'first';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Name=first|Note=|Start=|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify;table modify;');
        Observer.Verify();
    end;

    [Test]
    procedure F9_InsertModifyDeleteAllowed_Permissions()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List Props";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure F10_AfterGetRecord_EditableExpression()
    var
        Row: Record "LCF Row";
        P: TestPage "LCF List Editable";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure F11_TableCaptionCustomizationsLookupPermissions()
    var
        Row: Record "LCF Row Props";
        P: TestPage "LCF List Props Table";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Note := 'first';
        Row.Start := 20250101D;
        Row.Amount := 1.5;
        Row.Qty := 3;
        Row.Ref := 'REF1';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            Log.SetFail(true);
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=first|Start=2025-01-01|Amount=1.5|Qty=3|Flag=false|Kind=0|Ref=REF1|');
        Observer.Expect('log', 'open;step open;step goto;step set;page modify R1;table modify R1;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitFalse_CuFails_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitFalse_CuFails_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, true, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitFalse_CuOk_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitFalse_CuOk_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, true, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitTrue_CuFails_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitTrue_CuFails_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, true, false, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitTrue_CuOk_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;modifyrecord exit Yes;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_Plain_ExitTrue_CuOk_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, true, false, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;modifyrecord exit Yes;queryclose OK;close;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitFalse_CuFails_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run result No;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitFalse_CuFails_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, true, false, false, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;run result No;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitFalse_CuOk_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run result Yes;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitFalse_CuOk_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, true, false, false, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;run result Yes;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitTrue_CuFails_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, true, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run result No;modifyrecord exit Yes;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitTrue_CuFails_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, true, false, true, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;run result No;modifyrecord exit Yes;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitTrue_CuOk_Leaves()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, true, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run result Yes;modifyrecord exit Yes;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F7_If_ExitTrue_CuOk_Modifies()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, true, false, true, 1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;run modified;run result Yes;modifyrecord exit Yes;queryclose OK;close;');
        Observer.Verify();
    end;

    [Test]
    procedure F8_NestedLabel_ExitFalse_CuFails()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, true, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;');
        Observer.Verify();
    end;

    [Test]
    procedure F8_NestedLabel_ExitFalse_CuOk()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, true, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=first|Note=|Start=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;modifyrecord exit No;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F8_NestedLabel_ExitTrue_CuFails()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, true, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;');
        Observer.Verify();
    end;

    [Test]
    procedure F8_NestedLabel_ExitTrue_CuOk()
    var
        Row: Record "LCF Row Plain";
        P: TestPage "LCF List Run";
    begin
        Initialize();
        Row."Code" := 'R1';
        Row.Name := 'first';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, true, true, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Code=R1|Name=changed|Note=|Start=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=first|Note=|Start=|');
        Observer.Expect('log', 'open;step open;step goto;step set;run changed;modifyrecord exit Yes;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F13_Whole_List_SetDate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Whole";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'open;step open;step goto;step set;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F13_Whole_List_ClearedDate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Whole";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(0D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=No date=Yes');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'open;step open;step goto;step set;');
        Observer.Verify();
    end;

    [Test]
    procedure F13_Whole_List_StartEmptyStored_SetDate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Whole";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=|Finish=|Extra=|');
        Observer.Expect('log', 'open;step open;step goto;step set;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F13_Whole_Card_SetDate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF Card Whole";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'open;step open;step goto;step set;queryclose OK;close;step closed;');
        Observer.Verify();
    end;

    [Test]
    procedure F13_Whole_Card_ClearedDate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF Card Whole";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            
            Log.Add('step goto');
            P.Start.SetValue(0D);
            Log.Add('step set');
            
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('close error', 'TestWrapped own=No date=Yes');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'open;step open;step goto;step set;');
        Observer.Verify();
    end;
}
// local object: the log and the switches that a test sets before the page closes
codeunit 65106 "LCF Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        FailTable: Boolean;
        CuFailV: Boolean;
        CuModifyV: Boolean;
        CuNestedV: Boolean;
        ExitV: Boolean;
        StyleV: Integer;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := Lines;
        Lines := '';
        exit(R);
    end;

    procedure Reset()
    begin
        Lines := '';
        FailTable := false;
        CuFailV := false;
        CuModifyV := false;
        CuNestedV := false;
        ExitV := true;
        StyleV := 0;
    end;

    procedure SetFail(Value: Boolean)
    begin
        FailTable := Value;
    end;

    procedure Fail(): Boolean
    begin
        exit(FailTable);
    end;

    procedure SetCu(Fails: Boolean; Modifies: Boolean; Nested: Boolean; ExitValue: Boolean; Style: Integer)
    begin
        CuFailV := Fails;
        CuModifyV := Modifies;
        CuNestedV := Nested;
        ExitV := ExitValue;
        StyleV := Style;
    end;

    procedure CuFails(): Boolean
    begin
        exit(CuFailV);
    end;

    procedure CuModifies(): Boolean
    begin
        exit(CuModifyV);
    end;

    procedure CuNested(): Boolean
    begin
        exit(CuNestedV);
    end;

    procedure ExitValue(): Boolean
    begin
        exit(ExitV);
    end;

    procedure Style(): Integer
    begin
        exit(StyleV);
    end;
}

enum 65107 "LCF Kind"
{
    Extensible = true;
    value(0; One) { }
    value(1; Two) { }
}

// local object: the table's own trigger, field order and properties are under test
table 65109 "LCF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
        field(4; Start; Date) { }
        field(5; Amount; Decimal) { }
        field(6; Qty; Integer) { }
        field(7; Flag; Boolean) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65110 "LCF List"
{
    PageType = List;
    SourceTable = "LCF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65111 "LCF Row Start"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Start; Date) { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Amount; Decimal) { }
        field(6; Qty; Integer) { }
        field(7; Flag; Boolean) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65112 "LCF List Start"
{
    PageType = List;
    SourceTable = "LCF Row Start";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65113 "LCF Row Amount"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Amount; Decimal) { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Start; Date) { }
        field(6; Qty; Integer) { }
        field(7; Flag; Boolean) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65114 "LCF List Amount"
{
    PageType = List;
    SourceTable = "LCF Row Amount";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65115 "LCF Row Qty"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Qty; Integer) { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Start; Date) { }
        field(6; Amount; Decimal) { }
        field(7; Flag; Boolean) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65116 "LCF List Qty"
{
    PageType = List;
    SourceTable = "LCF Row Qty";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65117 "LCF Row Flag"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Flag; Boolean) { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Start; Date) { }
        field(6; Amount; Decimal) { }
        field(7; Qty; Integer) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65118 "LCF List Flag"
{
    PageType = List;
    SourceTable = "LCF Row Flag";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65119 "LCF Row Kind"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Kind; Enum "LCF Kind") { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Start; Date) { }
        field(6; Amount; Decimal) { }
        field(7; Qty; Integer) { }
        field(8; Flag; Boolean) { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65120 "LCF List Kind"
{
    PageType = List;
    SourceTable = "LCF Row Kind";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65121 "LCF Row Ref"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Ref; Code[10]) { }
        field(3; Name; Text[30]) { }
        field(4; Note; Text[30]) { }
        field(5; Start; Date) { }
        field(6; Amount; Decimal) { }
        field(7; Qty; Integer) { }
        field(8; Flag; Boolean) { }
        field(9; Kind; Enum "LCF Kind") { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65122 "LCF List Ref"
{
    PageType = List;
    SourceTable = "LCF Row Ref";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65123 "LCF Row Id"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
        field(4; Start; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify');
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65124 "LCF List Id"
{
    PageType = List;
    SourceTable = "LCF Row Id";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the page's own triggers and properties are under test
page 65125 "LCF List Props"
{
    PageType = List;
    SourceTable = "LCF Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;
    Permissions = tabledata "LCF Row" = m;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the page's own triggers and properties are under test
page 65126 "LCF List Editable"
{
    PageType = List;
    SourceTable = "LCF Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; Editable = false; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; Editable = IsClosed; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        IsClosed := Rec.Start <> 0D;
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;

    var
        IsClosed: Boolean;
}

// local object: a list page that the table names as its lookup and drill-down page
page 65129 "LCF Lookup Page"
{
    PageType = List;
    SourceTable = "LCF Row Props";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

// local object: the table's own trigger, field order and properties are under test
table 65127 "LCF Row Props"
{
    DataClassification = SystemMetadata;
    Caption = 'Row with properties';
    AllowInCustomizations = AsReadOnly;
    LookupPageId = "LCF Lookup Page";
    DrillDownPageId = "LCF Lookup Page";
    Permissions = tabledata "LCF Row Props" = rimd;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
        field(4; Start; Date) { }
        field(5; Amount; Decimal) { }
        field(6; Qty; Integer) { }
        field(7; Flag; Boolean) { }
        field(8; Kind; Enum "LCF Kind") { }
        field(9; Ref; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('table modify ' + Format(Rec."Code"));
        if Log.Fail() then
            Error('LCF refused (table)');
    end;
}

// local object: the page's own triggers and properties are under test
page 65128 "LCF List Props Table"
{
    PageType = List;
    SourceTable = "LCF Row Props";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify ' + Format(Rec."Code"));
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table's own trigger, field order and properties are under test
table 65130 "LCF Row Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
        field(4; Start; Date) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: the codeunit that the page's OnModifyRecord runs; it raises or modifies the row as the switches say
codeunit 65108 "LCF Run"
{
    TableNo = "LCF Row Plain";

    var
        RefusedErr: Label 'LCF refused (codeunit) for %1.';

    trigger OnRun()
    var
        Log: Codeunit "LCF Log";
        Stored: Record "LCF Row Plain";
    begin
        Log.Add('run ' + Rec.Name);
        if Log.CuModifies() then begin
            Stored := Rec;
            Stored.Find();
            Stored.Name := Rec.Name;
            Stored.Modify();
            Log.Add('run modified');
        end;
        if Log.CuNested() then
            Check(Rec)
        else
            if Log.CuFails() then
                Error('LCF refused (codeunit)');
    end;

    local procedure Check(Entry: Record "LCF Row Plain")
    var
        Log: Codeunit "LCF Log";
    begin
        if Log.CuFails() then
            Throw(Entry);
    end;

    local procedure Throw(Entry: Record "LCF Row Plain")
    begin
        Error(RefusedErr, Entry."Code");
    end;
}

// local object: the page's own triggers and properties are under test
page 65131 "LCF List Run"
{
    PageType = List;
    SourceTable = "LCF Row Plain";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
        Ok: Boolean;
    begin
        if Log.Style() = 0 then
            Codeunit.Run(Codeunit::"LCF Run", Rec)
        else begin
            Ok := Codeunit.Run(Codeunit::"LCF Run", Rec);
            Log.Add('run result ' + Format(Ok));
        end;
        Log.Add('modifyrecord exit ' + Format(Log.ExitValue()));
        exit(Log.ExitValue());
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;
}

// local object: the table of the whole real shape: an AutoIncrement key, two dates, a high extension-like field number and a second key
table 65132 "LCF Row Whole"
{
    DataClassification = SystemMetadata;
    Caption = 'Row whole';

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
    }
}

// local object: the codeunit of the whole shape: re-reads the row with a lock, checks the date in nested procedures, modifies
codeunit 65133 "LCF Run Whole"
{
    TableNo = "LCF Row Whole";

    var
        EmptyErr: Label 'Enter the start date.';

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Whole")
    var
        Stored: Record "LCF Row Whole";
    begin
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        Check(Stored);
        Stored.Modify();
        Entry := Stored;
    end;

    local procedure Check(Entry: Record "LCF Row Whole")
    begin
        if Entry.Start = 0D then
            Error(EmptyErr);
    end;
}

// local object: the page's own triggers and properties are under test
page 65134 "LCF List Whole"
{
    PageType = List;
    SourceTable = "LCF Row Whole";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Owner; Rec.Owner) { ApplicationArea = All; Editable = false; }
                field(Label; Rec.Label) { ApplicationArea = All; Editable = false; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Finish; Rec.Finish) { ApplicationArea = All; Editable = IsClosed; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        IsClosed := Rec.Finish <> 0D;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Codeunit.Run(Codeunit::"LCF Run Whole", Rec);
        exit(false);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;

    var
        IsClosed: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65135 "LCF Card Whole"
{
    PageType = Card;
    SourceTable = "LCF Row Whole";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
                field(Owner; Rec.Owner) { ApplicationArea = All; Editable = false; }
                field(Label; Rec.Label) { ApplicationArea = All; Editable = false; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Finish; Rec.Finish) { ApplicationArea = All; Editable = IsClosed; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        IsClosed := Rec.Finish <> 0D;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Codeunit.Run(Codeunit::"LCF Run Whole", Rec);
        exit(false);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('close');
    end;

    var
        IsClosed: Boolean;
}
