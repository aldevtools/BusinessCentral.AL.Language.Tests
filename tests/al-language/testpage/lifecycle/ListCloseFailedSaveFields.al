// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects (see the local object lines): tables, list and card pages, the log codeunit 65290 and the codeunits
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
// Round 2 (whole shape of a real page, codeunit run from OnModifyRecord with exit(false), the cells T1 to T6; the codeunit raises with a switch, or the table's
//   OnModify raises when the codeunit modifies with triggers): (T2) the same result for a TableRelation on an unwritten field to a table of the test app, to
//   a base application table and a conditional one, with the field blank, valid or dangling, shown on the page or not; for a FlowField shown, a Blob, extra
//   keys and 15 fields; a TableRelation on the written field is checked when the value is set (TestValidation at SetValue when the value is absent in the
//   related table). (T1) Any error raised in the codeunit, whatever its kind (failing Evaluate, text overflow, Error(ErrorInfo), TestField, Get of a missing row,
//   Confirm or Message without handler), makes Close raise TestWrapped with that error's own text; Error('') makes Close return without error, the stored row
//   stays unchanged, OnQueryClosePage and OnClosePage do not run and a second Close raises TestPageNotOpened; with handlers for Confirm and Message the save succeeds. (T3) A control with Editable bound to a variable that is true, false or
//   not set accepts SetValue and saves; the codeunit decides. (T4) After the failed Close the page keeps the edited value for reading, SetValue then raises
//   TestValidation (the key fields are not valid), GoToRecord raises TestRowNotFound, OpenEdit raises TestPageAlreadyOpen, a second Close succeeds and
//   closes the page, and OpenEdit then works again. (T5) The same for Text, Decimal, Integer, Boolean, Enum, Code and two fields written. (T6) A codeunit that
//   modifies the stored row while the page returns true makes Close raise TestWrapped with the text of the not up-to-date message.
// A page that a failed save leaves pending can run its save again at a later client call of another test (seen after TestField and Error('')); the cells
//   therefore empty the log after the write, so that only the triggers of their own Close are observed.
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
        Rl: Record "LCF Rel";
        Rd: Record "LCF Rel Day";
        T65315: Record "LCF Row Tr Own";
        T65319: Record "LCF Row Tr Base";
        T65323: Record "LCF Row Tr Cond";
        T65327: Record "LCF Row Tr Wr";
        T65330: Record "LCF Row Tr Date";
        T65333: Record "LCF Row Ff";
        T65336: Record "LCF Row Bl";
        T65339: Record "LCF Row K2";
        T65342: Record "LCF Row F15";
        T65345: Record "LCF Row Typ";
        Cust: Record Customer;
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
        Rl.DeleteAll(false);
        Rd.DeleteAll(false);
        T65315.DeleteAll(false);
        T65319.DeleteAll(false);
        T65323.DeleteAll(false);
        T65327.DeleteAll(false);
        T65330.DeleteAll(false);
        T65333.DeleteAll(false);
        T65336.DeleteAll(false);
        T65339.DeleteAll(false);
        T65342.DeleteAll(false);
        T65345.DeleteAll(false);
        Cust.SetFilter("No.", 'LCFC*');
        Cust.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ObserveError(Name: Text)
    begin
        Observer.Observe(Name + ' error', GetLastErrorCode() + ' own=' + Format(StrPos(GetLastErrorText(), 'LCF refused') > 0) + ' date=' + Format(StrPos(GetLastErrorText(), 'Enter the start date') > 0));

        ClearLastError();
    end;

    local procedure ObserveErrorText(Name: Text)
    begin
        Observer.Observe(Name + ' error', GetLastErrorCode() + ' own=' + Format(StrPos(GetLastErrorText(), 'LCF refused') > 0) + ' date=' + Format(StrPos(GetLastErrorText(), 'Enter the start date') > 0));
        Observer.Observe(Name + ' text', MaskId(GetLastErrorText()));
        ClearLastError();
    end;

    local procedure MaskId(Value: Text): Text
    var
        P: Integer;
        Q: Integer;
    begin
        P := StrPos(Value, 'Id=');
        if P = 0 then
            exit(Value);
        Q := P + 3;
        while (Q <= StrLen(Value)) and (Value[Q] in ['0' .. '9']) do
            Q += 1;
        exit(CopyStr(Value, 1, P + 2) + '#' + CopyStr(Value, Q));
    end;

    [ConfirmHandler]
    procedure ConfirmHandlerTrue(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm handler');
        Reply := true;
    end;

    [MessageHandler]
    procedure MessageHandlerLog(Message: Text[1024])
    begin
        Log.Add('message handler');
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
            if (F.Class = FieldClass::Normal) and (F.Type <> FieldType::Blob) then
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

    [Test]
    procedure T2_Own_Blank_Shown_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Blank_Shown_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Blank_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Blank_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Blank_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Blank_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Shown_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Shown_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Valid_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Shown_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Shown_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Own_Dangling_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Own";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Own Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelOwn := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelOwn=C9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Shown_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Shown_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Blank_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Shown_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Shown_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Valid_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Shown_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Shown_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Base_Dangling_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Base";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Base Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelBase := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|RelBase=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Shown_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Shown_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_Blank_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Shown_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Shown_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidCust_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Cust."No." := 'LCFC1';
        Cust.Insert(false);
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Cust.Delete(false);
        Commit();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Shown_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Shown_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingCust_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.RelCond := 'LCFC9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=false|RelCond=LCFC9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Shown_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Shown_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_ValidOwn_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C1';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C1|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Shown_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Shown_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Shown_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Shw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Hidden_Ok()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Hidden_Cu()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Cond_DanglingOwn_Hidden_Tbl()
    var
        Row: Record "LCF Row Tr Cond";
        Cust: Record Customer;
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Tr Cond Hid";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Flag := true;
        Row.RelCond := 'C9';
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Flag=true|RelCond=C9|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Own_Present_Ok()
    var
        Row: Record "LCF Row Tr Wr";
        Rd: Record "LCF Rel Day";
        P: TestPage "LCF List Tr Wr";
    begin
        Initialize();
        Rd."Day" := 20260101D;
        Rd.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Own_Present_Cu()
    var
        Row: Record "LCF Row Tr Wr";
        Rd: Record "LCF Rel Day";
        P: TestPage "LCF List Tr Wr";
    begin
        Initialize();
        Rd."Day" := 20260101D;
        Rd.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Own_Present_Tbl()
    var
        Row: Record "LCF Row Tr Wr";
        Rd: Record "LCF Rel Day";
        P: TestPage "LCF List Tr Wr";
    begin
        Initialize();
        Rd."Day" := 20260101D;
        Rd.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Own_Absent_Ok()
    var
        Row: Record "LCF Row Tr Wr";
        Rd: Record "LCF Rel Day";
        P: TestPage "LCF List Tr Wr";
    begin
        Initialize();
        Rd."Day" := 20240101D;
        Rd.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestValidation own=No date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step goto;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Own_Absent_Cu()
    var
        Row: Record "LCF Row Tr Wr";
        Rd: Record "LCF Rel Day";
        P: TestPage "LCF List Tr Wr";
    begin
        Initialize();
        Rd."Day" := 20240101D;
        Rd.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestValidation own=No date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step goto;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Date_Ok()
    var
        Row: Record "LCF Row Tr Date";
        P: TestPage "LCF List Tr Date";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Date_Cu()
    var
        Row: Record "LCF Row Tr Date";
        P: TestPage "LCF List Tr Date";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_WrittenRelation_Date_Tbl()
    var
        Row: Record "LCF Row Tr Date";
        P: TestPage "LCF List Tr Date";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_FlowFieldShown_Ok()
    var
        Row: Record "LCF Row Ff";
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Ff";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_FlowFieldShown_Cu()
    var
        Row: Record "LCF Row Ff";
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Ff";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_FlowFieldShown_Tbl()
    var
        Row: Record "LCF Row Ff";
        Rl: Record "LCF Rel";
        P: TestPage "LCF List Ff";
    begin
        Initialize();
        Rl."Code" := 'C1';
        Rl.Insert();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Blob_Ok()
    var
        Row: Record "LCF Row Bl";
        Os: OutStream;
        P: TestPage "LCF List Bl";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Pic.CreateOutStream(Os);
        Os.WriteText('LCF blob');
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Row.Find();
        Row.CalcFields(Pic);
        Observer.Observe('blob after', Format(Row.Pic.HasValue()));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('blob after', 'Yes');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Blob_Cu()
    var
        Row: Record "LCF Row Bl";
        Os: OutStream;
        P: TestPage "LCF List Bl";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Pic.CreateOutStream(Os);
        Os.WriteText('LCF blob');
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Row.Find();
        Row.CalcFields(Pic);
        Observer.Observe('blob after', Format(Row.Pic.HasValue()));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('blob after', 'Yes');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Blob_Tbl()
    var
        Row: Record "LCF Row Bl";
        Os: OutStream;
        P: TestPage "LCF List Bl";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Pic.CreateOutStream(Os);
        Os.WriteText('LCF blob');
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Row.Find();
        Row.CalcFields(Pic);
        Observer.Observe('blob after', Format(Row.Pic.HasValue()));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('blob after', 'Yes');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_SecondKeys_Ok()
    var
        Row: Record "LCF Row K2";
        P: TestPage "LCF List K2";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_SecondKeys_Cu()
    var
        Row: Record "LCF Row K2";
        P: TestPage "LCF List K2";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_SecondKeys_Tbl()
    var
        Row: Record "LCF Row K2";
        P: TestPage "LCF List K2";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Fifteen_Fields_Ok()
    var
        Row: Record "LCF Row F15";
        P: TestPage "LCF List F15";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|N1=|N2=|N3=|D1=0|D2=0|I1=0|I2=0|B1=false|E1=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|N1=|N2=|N3=|D1=0|D2=0|I1=0|I2=0|B1=false|E1=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Fifteen_Fields_Cu()
    var
        Row: Record "LCF Row F15";
        P: TestPage "LCF List F15";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|N1=|N2=|N3=|D1=0|D2=0|I1=0|I2=0|B1=false|E1=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Fifteen_Fields_Tbl()
    var
        Row: Record "LCF Row F15";
        P: TestPage "LCF List F15";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(true);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|N1=|N2=|N3=|D1=0|D2=0|I1=0|I2=0|B1=false|E1=0|');
        Observer.Expect('log', 'step set;page modify;run;table modify;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Text_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Label.SetValue('changed');
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=changed|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Text_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Label.SetValue('changed');
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Decimal_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Amount.SetValue(2.5);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=2.5|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Decimal_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Amount.SetValue(2.5);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Integer_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Qty.SetValue(4);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=4|Flag=false|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Integer_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Qty.SetValue(4);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Boolean_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Flag.SetValue(true);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=true|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Boolean_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Flag.SetValue(true);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Enum_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Kind.SetValue(Enum::"LCF Kind"::Two);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=1|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Enum_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Kind.SetValue(Enum::"LCF Kind"::Two);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Code_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Extra.SetValue('NEW');
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=NEW|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_Code_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Extra.SetValue('NEW');
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_TwoFields_Ok()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Label.SetValue('changed');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=changed|Start=2026-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Type_TwoFields_Cu()
    var
        Row: Record "LCF Row Typ";
        P: TestPage "LCF List Typ";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Label.SetValue('changed');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|Amount=0|Qty=0|Flag=false|Kind=0|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_None_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('close text', 'LCF done');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_Evaluate()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(1);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'The format of the Date ''LCF not a date'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_TextOverflow()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(2);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'The length of the string is 30, but it must be less than or equal to 20 characters. Value: 123456789012345678901234567890');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_ErrorInfo()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(3);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('close text', 'LCF refused (errorinfo)');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_TestField()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(4);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'Label must be equal to ''LCF expected''  in Row whole: Id=#. Current value is ''first''.');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;page modify;run;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_GetMissing()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(5);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'The Row whole does not exist. Identification fields and values: Id=#''2147000000''');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_ConfirmNoHandler()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(6);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'Unhandled UI: Confirm LCF confirm?');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_MessageNoHandler()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(7);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'Unhandled UI: Message LCF message');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmHandlerTrue')]
    procedure T1_Kind_ConfirmHandled()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(6);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('close text', 'LCF done');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;confirm handler;confirmed;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MessageHandlerLog')]
    procedure T1_Kind_MessageHandled()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(7);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('close text', 'LCF done');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;message handler;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableSetInGetRecord_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Rec";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableSetInGetRecord_Cu()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Rec";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableSetInOpenPage_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Open";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableSetInOpenPage_Cu()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Open";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableFalse_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit False";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableFalse_Cu()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit False";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableLiteralFalse_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Lit";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_FinishEditableVariableFalse_Ok()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Finish.SetValue(20260201D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_EditableLiteralFalse_Cu()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Edit Lit";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T3_FinishEditableVariableFalse_Cu()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Finish.SetValue(20260201D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveError('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_ReadControlsAfterFailedClose()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            Observer.Observe('start value', Format(P.Start.AsDate(), 0, 9));
            Observer.Observe('label value', Format(P.Label.Value()));
            Observer.Observe('finish value', Format(P.Finish.AsDate(), 0, 9));
            Error('LCF done');
        end;
        ObserveErrorText('read');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('start value', '2026-01-01');
        Observer.Expect('label value', 'first');
        Observer.Expect('finish value', '');
        Observer.Expect('read error', 'Dialog own=No date=No');
        Observer.Expect('read text', 'LCF done');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_ReadEditableAfterFailedClose()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            Observer.Observe('start editable', Format(P.Start.Editable()));
            Observer.Observe('finish editable', Format(P.Finish.Editable()));
            Observer.Observe('owner editable', Format(P.Owner.Editable()));
            Error('LCF done');
        end;
        ObserveErrorText('editable');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('start editable', 'Yes');
        Observer.Expect('finish editable', 'No');
        Observer.Expect('owner editable', 'No');
        Observer.Expect('editable error', 'Dialog own=No date=No');
        Observer.Expect('editable text', 'LCF done');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_ReadVisibleEnabledAfterFailedClose()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            Observer.Observe('start visible', Format(P.Start.Visible()));
            Observer.Observe('start enabled', Format(P.Start.Enabled()));
            Error('LCF done');
        end;
        ObserveErrorText('visible');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('start visible', 'Yes');
        Observer.Expect('start enabled', 'Yes');
        Observer.Expect('visible error', 'Dialog own=No date=No');
        Observer.Expect('visible text', 'LCF done');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_SetValidValue_SwitchOff_Close()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        Log.SetCu(false, false, false, false, 0);
        asserterror begin
            P.Start.SetValue(20270101D);
            Log.Add('step set again');
            Error('LCF done');
        end;
        ObserveErrorText('set');
        asserterror begin
            P.Close();
            Log.Add('step closed again');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close again');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('set error', 'TestValidation own=No date=No');
        Observer.Expect('set text', 'Validation error for Field: Start,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('close again error', 'Dialog own=No date=No');
        Observer.Expect('close again text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step closed again;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_SetValidValue_SwitchOn_Close()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.Start.SetValue(20270101D);
            Log.Add('step set again');
            Error('LCF done');
        end;
        ObserveErrorText('set');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('set error', 'TestValidation own=No date=No');
        Observer.Expect('set text', 'Validation error for Field: Start,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_SetOtherFailingValue_Close()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.Start.SetValue(20280101D);
            Log.Add('step set again');
            Error('LCF done');
        end;
        ObserveErrorText('set');
        asserterror begin
            P.Close();
            Log.Add('step closed again');
            Error('LCF done');
        end;
        ObserveErrorText('close again');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('set error', 'TestValidation own=No date=No');
        Observer.Expect('set text', 'Validation error for Field: Start,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('close again error', 'Dialog own=No date=No');
        Observer.Expect('close again text', 'LCF done');
        Observer.Expect('final close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('final close text', 'The TestPage is not open.');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step closed again;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_SetValueSameAsFailed_Close()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.Start.SetValue(20260101D);
            Log.Add('step set again');
            Error('LCF done');
        end;
        ObserveErrorText('set');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('set error', 'TestValidation own=No date=No');
        Observer.Expect('set text', 'Validation error for Field: Start,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_OpenEditAgain()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.OpenEdit();
            Log.Add('step open again');
            Error('LCF done');
        end;
        ObserveErrorText('open again');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('open again error', 'TestPageAlreadyOpen own=No date=No');
        Observer.Expect('open again text', 'The TestPage is already open.');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_OpenEditAgain_ThenClose_SwitchOff()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        Log.SetCu(false, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open again');
            Error('LCF done');
        end;
        ObserveErrorText('open again');
        asserterror begin
            Observer.Observe('start value', Format(P.Start.AsDate(), 0, 9));
            Error('LCF done');
        end;
        ObserveErrorText('read after open');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('open again error', 'TestPageAlreadyOpen own=No date=No');
        Observer.Expect('open again text', 'The TestPage is already open.');
        Observer.Expect('start value', '2026-01-01');
        Observer.Expect('read after open error', 'Dialog own=No date=No');
        Observer.Expect('read after open text', 'LCF done');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_GoToOtherRow()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.GoToRecord(Row2);
            Log.Add('step goto row 2');
            Error('LCF done');
        end;
        ObserveErrorText('goto');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('goto error', 'TestRowNotFound own=No date=No');
        Observer.Expect('goto text', 'The row does not exist on the TestPage.');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_GoToOtherRow_ReadValue()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.GoToRecord(Row2);
            Log.Add('step goto row 2');
            Error('LCF done');
        end;
        ObserveErrorText('goto');
        asserterror begin
            Observer.Observe('start value', Format(P.Start.AsDate(), 0, 9));
            Observer.Observe('owner value', Format(P.Owner.Value()));
            Error('LCF done');
        end;
        ObserveErrorText('read');
        Log.Add('step final close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('final close');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('goto error', 'TestRowNotFound own=No date=No');
        Observer.Expect('goto text', 'The row does not exist on the TestPage.');
        Observer.Expect('start value', '2026-01-01');
        Observer.Expect('owner value', 'O1');
        Observer.Expect('read error', 'Dialog own=No date=No');
        Observer.Expect('read text', 'LCF done');
        Observer.Expect('final close error', 'Dialog own=No date=No');
        Observer.Expect('final close text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step final close;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_GoToOtherRow_SetValid_SwitchOff_Close()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        Log.SetCu(false, false, false, false, 0);
        asserterror begin
            P.GoToRecord(Row2);
            Log.Add('step goto row 2');
            Error('LCF done');
        end;
        ObserveErrorText('goto');
        asserterror begin
            P.Start.SetValue(20270101D);
            Log.Add('step set row 2');
            Error('LCF done');
        end;
        ObserveErrorText('set row 2');
        asserterror begin
            P.Close();
            Log.Add('step closed again');
            ObserveStored(Row, 'stored row 1 in block');
            ObserveStored(Row2, 'stored row 2 in block');
            Error('LCF done');
        end;
        ObserveErrorText('close again');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('goto error', 'TestRowNotFound own=No date=No');
        Observer.Expect('goto text', 'The row does not exist on the TestPage.');
        Observer.Expect('set row 2 error', 'TestValidation own=No date=No');
        Observer.Expect('set row 2 text', 'Validation error for Field: Start,  Message = ''This field cannot be validated since the key fields are not valid.''');
        Observer.Expect('stored row 1 in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2 in block', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('close again error', 'Dialog own=No date=No');
        Observer.Expect('close again text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step closed again;');
        Observer.Verify();
    end;

    [Test]
    procedure T4_SecondClose_ThenOpenEdit_SwitchOff()
    var
        Row: Record "LCF Row Whole";
        Row2: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Row2.Owner := 'O2';
        Row2.Label := 'second';
        Row2.Start := 20250601D;
        Row2.Insert();
        Commit();
        Log.SetCu(true, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            Error('LCF done');
        end;
        ObserveErrorText('first close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveErrorText('second close');
        Log.SetCu(false, false, false, false, 0);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open again');
            P.GoToRecord(Row);
            Log.Add('step goto again');
            Observer.Observe('start value', Format(P.Start.AsDate(), 0, 9));
            Error('LCF done');
        end;
        ObserveErrorText('open again');
        ObserveStored(Row, 'stored row 1');
        ObserveStored(Row2, 'stored row 2');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('first close error', 'TestWrapped own=Yes date=No');
        Observer.Expect('first close text', 'LCF refused (codeunit)');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('second close text', 'LCF done');
        Observer.Expect('start value', '2025-01-01');
        Observer.Expect('open again error', 'Dialog own=No date=No');
        Observer.Expect('open again text', 'LCF done');
        Observer.Expect('stored row 1', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('stored row 2', 'Id=set|Owner=O2|Label=second|Start=2025-06-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;open;step open again;step goto again;');
        Observer.Verify();
    end;

    [Test]
    procedure T6_Conflict_Plain_Text()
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
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Name.SetValue('changed');
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('close error', 'TestWrapped own=No date=No');
        Observer.Expect('close text', 'The changes to the LCF Row Plain record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Code=''R1''');
        Observer.Expect('second close error', 'Dialog own=No date=No');
        Observer.Expect('stored after', 'Code=R1|Name=changed|Note=|Start=2025-01-01|');
        Observer.Expect('log', 'step set;run changed;run modified;run result Yes;modifyrecord exit Yes;step second close;queryclose OK;close;');
        Observer.Verify();
    end;

    [Test]
    procedure T6_Conflict_Whole_Text()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, true, 0);
        Log.SetFail(false);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2026-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('close text', 'LCF done');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;queryclose OK;close;step closed;step second close;');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Kind_EmptyError()
    var
        Row: Record "LCF Row Whole";
        P: TestPage "LCF List Sw";
    begin
        Initialize();
        Row.Owner := 'O1';
        Row.Label := 'first';
        Row.Start := 20250101D;
        Row.Insert();
        Commit();
        Log.SetCu(false, false, false, false, 0);
        Log.SetFail(false);
        Log.SetKind(8);
        asserterror begin
            P.OpenEdit();
            Log.Add('step open');
            Observer.Observe('log before goto', Log.Take());
            P.GoToRecord(Row);
            Log.Add('step goto');
            P.Start.SetValue(20260101D);
            Log.Take();
            Log.Add('step set');
            P.Close();
            Log.Add('step closed');
            ObserveStored(Row, 'stored in block');
            Error('LCF done');
        end;
        ObserveErrorText('close');
        Log.Add('step second close');
        asserterror begin
            P.Close();
            Error('LCF done');
        end;
        ObserveError('second close');
        ObserveStored(Row, 'stored after');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log before goto', 'open;step open;');
        Observer.Expect('stored in block', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('close error', 'Dialog own=No date=No');
        Observer.Expect('close text', 'LCF done');
        Observer.Expect('second close error', 'TestPageNotOpened own=No date=No');
        Observer.Expect('stored after', 'Id=set|Owner=O1|Label=first|Start=2025-01-01|Finish=|Extra=|');
        Observer.Expect('log', 'step set;page modify;run;step closed;step second close;');
        Observer.Verify();
    end;
}
// local object: the log and the switches that a test sets before the page closes
codeunit 65290 "LCF Log"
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
        KindV: Integer;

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
        KindV := 0;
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

    procedure SetKind(Value: Integer)
    begin
        KindV := Value;
    end;

    procedure Kind(): Integer
    begin
        exit(KindV);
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
codeunit 65291 "LCF Run"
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

// local object: the related table of the table relations (a table of the test app)
table 65307 "LCF Rel"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: the related table of a relation on the written date field
table 65308 "LCF Rel Day"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Day"; Date) { }
    }

    keys
    {
        key(PK; "Day") { Clustered = true; }
    }
}

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65309 "LCF Run Sw"
{
    TableNo = "LCF Row Whole";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Whole")
    var
        Stored: Record "LCF Row Whole";
        Log: Codeunit "LCF Log";
        D: Date;
        LongText: Text[30];
        Missing: Record "LCF Row Whole";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        case Log.Kind() of
            1:
                Evaluate(D, 'LCF not a date');
            2:
                begin
                    LongText := '123456789012345678901234567890';
                    Stored.Owner := LongText;
                end;
            3:
                Error(ErrorInfo.Create('LCF refused (errorinfo)'));
            4:
                Stored.TestField(Label, 'LCF expected');
            5:
                Missing.Get(2147000000);
            6:
                if Confirm('LCF confirm?') then
                    Log.Add('confirmed');
            7:
                Message('LCF message');
            8:
                Error('');
        end;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65310 "LCF List Sw"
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Sw", Rec);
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

    var
        IsClosed: Boolean;
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65311 "LCF List Edit Rec"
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
                field(Start; Rec.Start) { ApplicationArea = All; Editable = IsOpen; }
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
        IsOpen := true;
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Sw", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65312 "LCF List Edit Open"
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
                field(Start; Rec.Start) { ApplicationArea = All; Editable = IsOpen; }
                field(Finish; Rec.Finish) { ApplicationArea = All; Editable = IsClosed; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('open');
        IsOpen := true;
    end;

    trigger OnAfterGetRecord()
    begin
        IsClosed := Rec.Finish <> 0D;
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Sw", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65313 "LCF List Edit False"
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
                field(Start; Rec.Start) { ApplicationArea = All; Editable = IsOpen; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Sw", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65314 "LCF List Edit Lit"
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
                field(Start; Rec.Start) { ApplicationArea = All; Editable = false; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Sw", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65315 "LCF Row Tr Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; RelOwn; Code[10]) { TableRelation = "LCF Rel"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65316 "LCF Run Tr Own"
{
    TableNo = "LCF Row Tr Own";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Tr Own")
    var
        Stored: Record "LCF Row Tr Own";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65317 "LCF List Tr Own Hid"
{
    PageType = List;
    SourceTable = "LCF Row Tr Own";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Own", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65318 "LCF List Tr Own Shw"
{
    PageType = List;
    SourceTable = "LCF Row Tr Own";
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
                field(RelOwn; Rec.RelOwn) { ApplicationArea = All; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Own", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65319 "LCF Row Tr Base"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; RelBase; Code[20]) { TableRelation = Customer; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65320 "LCF Run Tr Base"
{
    TableNo = "LCF Row Tr Base";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Tr Base")
    var
        Stored: Record "LCF Row Tr Base";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65321 "LCF List Tr Base Hid"
{
    PageType = List;
    SourceTable = "LCF Row Tr Base";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Base", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65322 "LCF List Tr Base Shw"
{
    PageType = List;
    SourceTable = "LCF Row Tr Base";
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
                field(RelBase; Rec.RelBase) { ApplicationArea = All; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Base", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65323 "LCF Row Tr Cond"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; Flag; Boolean) { }
        field(11; RelCond; Code[20]) { TableRelation = if (Flag = const(false)) Customer else "LCF Rel"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65324 "LCF Run Tr Cond"
{
    TableNo = "LCF Row Tr Cond";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Tr Cond")
    var
        Stored: Record "LCF Row Tr Cond";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65325 "LCF List Tr Cond Hid"
{
    PageType = List;
    SourceTable = "LCF Row Tr Cond";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Cond", Rec);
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
        IsOpen: Boolean;
}

// local object: the page's own triggers and properties are under test
page 65326 "LCF List Tr Cond Shw"
{
    PageType = List;
    SourceTable = "LCF Row Tr Cond";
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
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(RelCond; Rec.RelCond) { ApplicationArea = All; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Cond", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65327 "LCF Row Tr Wr"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { TableRelation = "LCF Rel Day"; }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65328 "LCF Run Tr Wr"
{
    TableNo = "LCF Row Tr Wr";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Tr Wr")
    var
        Stored: Record "LCF Row Tr Wr";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65329 "LCF List Tr Wr"
{
    PageType = List;
    SourceTable = "LCF Row Tr Wr";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Wr", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65330 "LCF Row Tr Date"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { TableRelation = Date."Period Start"; }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65331 "LCF Run Tr Date"
{
    TableNo = "LCF Row Tr Date";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Tr Date")
    var
        Stored: Record "LCF Row Tr Date";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65332 "LCF List Tr Date"
{
    PageType = List;
    SourceTable = "LCF Row Tr Date";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Tr Date", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65333 "LCF Row Ff"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("LCF Rel"); Editable = false; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65334 "LCF Run Ff"
{
    TableNo = "LCF Row Ff";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Ff")
    var
        Stored: Record "LCF Row Ff";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65335 "LCF List Ff"
{
    PageType = List;
    SourceTable = "LCF Row Ff";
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
                field(Cnt; Rec.Cnt) { ApplicationArea = All; }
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Ff", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65336 "LCF Row Bl"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; Pic; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65337 "LCF Run Bl"
{
    TableNo = "LCF Row Bl";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Bl")
    var
        Stored: Record "LCF Row Bl";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65338 "LCF List Bl"
{
    PageType = List;
    SourceTable = "LCF Row Bl";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Bl", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65339 "LCF Row K2"
{
    DataClassification = SystemMetadata;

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
        key(Alt; Label) { }
        key(Alt2; Finish, Owner) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65340 "LCF Run K2"
{
    TableNo = "LCF Row K2";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row K2")
    var
        Stored: Record "LCF Row K2";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65341 "LCF List K2"
{
    PageType = List;
    SourceTable = "LCF Row K2";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run K2", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65342 "LCF Row F15"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; N1; Text[30]) { }
        field(11; N2; Text[30]) { }
        field(12; N3; Code[10]) { }
        field(13; D1; Decimal) { }
        field(14; D2; Decimal) { }
        field(15; I1; Integer) { }
        field(16; I2; Integer) { }
        field(17; B1; Boolean) { }
        field(18; E1; Enum "LCF Kind") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65343 "LCF Run F15"
{
    TableNo = "LCF Row F15";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row F15")
    var
        Stored: Record "LCF Row F15";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Start := Entry.Start;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65344 "LCF List F15"
{
    PageType = List;
    SourceTable = "LCF Row F15";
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
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run F15", Rec);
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
        IsOpen: Boolean;
}

// local object: the table's own fields, keys and trigger are under test
table 65345 "LCF Row Typ"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; Editable = false; }
        field(2; Owner; Code[20]) { }
        field(3; Label; Text[100]) { }
        field(4; Start; Date) { }
        field(5; Finish; Date) { }
        field(50000; Extra; Code[10]) { }
        field(10; Amount; Decimal) { }
        field(11; Qty; Integer) { }
        field(12; Flag; Boolean) { }
        field(13; Kind; Enum "LCF Kind") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Owner; Owner, Start) { }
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

// local object: the codeunit that the OnModifyRecord of the page runs: re-reads the row with a lock, copies the written fields, modifies
codeunit 65346 "LCF Run Typ"
{
    TableNo = "LCF Row Typ";

    trigger OnRun()
    begin
        Correct(Rec);
    end;

    procedure Correct(var Entry: Record "LCF Row Typ")
    var
        Stored: Record "LCF Row Typ";
        Log: Codeunit "LCF Log";
    begin
        Log.Add('run');
        Stored := Entry;
        Stored.LockTable();
        Stored.Find();
        Stored.Owner := Entry.Owner;
        Stored.Label := Entry.Label;
        Stored.Start := Entry.Start;
        Stored.Finish := Entry.Finish;
        Stored.Extra := Entry.Extra;
        Stored.Amount := Entry.Amount;
        Stored.Qty := Entry.Qty;
        Stored.Flag := Entry.Flag;
        Stored.Kind := Entry.Kind;
        if Log.CuFails() then
            Error('LCF refused (codeunit)');
        Stored.Modify(Log.Fail());
        Entry := Stored;
    end;
}

// local object: the page's own triggers and properties are under test
page 65347 "LCF List Typ"
{
    PageType = List;
    SourceTable = "LCF Row Typ";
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
                field(Owner; Rec.Owner) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
                field(Start; Rec.Start) { ApplicationArea = All; }
                field(Finish; Rec.Finish) { ApplicationArea = All; }
                field(Extra; Rec.Extra) { ApplicationArea = All; }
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

    trigger OnAfterGetRecord()
    begin
        IsClosed := Rec.Finish <> 0D;
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LCF Log";
    begin
        Log.Add('page modify');
        Codeunit.Run(Codeunit::"LCF Run Typ", Rec);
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
        IsOpen: Boolean;
}
