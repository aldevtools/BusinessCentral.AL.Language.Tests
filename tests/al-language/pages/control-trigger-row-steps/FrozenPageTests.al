// The page after a refused move. A card with ModifyAllowed = false: a control trigger changes row 2 (drill-down with
// Rec.Modify(true)), Next is refused, then the test takes one step. The page keeps showing the held row, and no second
// change, filter, sort, GoTo or Close ends that state.
// Test name <Shape>_<Step>. Shapes: TempView (temporary rows, OpenView), TempEdit (the same page, OpenEdit), DbView and
// DbEdit (database table), VisiblePart and HiddenPart (card with a ListPart), AfterGetRecord, AfterGetCurr,
// PageModifyRecord, ExtModifyRecord (OnModifyRecord in a page extension), DbPartGetRecord (database table, ListPart
// and OnAfterGetRecord, OpenView).
// Refused asserts the refused move itself. Every other step asserts the trace from the step on, then the stored rows.
// A Delete, Rename, Assign, Modify, ModifySame, OtherVar or SaveRecord step is a second control-trigger change,
// followed by Next or Close. Every other step is followed by Next and Close; Close is the step alone.
codeunit 95271 "LT FZP Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT FZP Log";
        Assert: Codeunit Assert;

    // Shape and Step are the short codes the procedures below take: B TempView, E TempEdit, D DbView, DE DbEdit,
    // V VisiblePart, H HiddenPart, R AfterGetRecord, C AfterGetCurr, M PageModifyRecord, X ExtModifyRecord,
    // DP DbPartGetRecord.
    local procedure Check(Shape: Text; Step: Text)
    var
        Row: Record "LT FZP Row";
        Actual: Text;
        Ops: Text;
    begin
        case true of
            Step = 'REF':
                Ops := '';
            Step = 'CL':
                Ops := 'C';
            StrPos(Step, '_N') > 0:
                Ops := CopyStr(Step, 1, 2) + ',N,C';
            StrPos(Step, '_C') > 0:
                Ops := CopyStr(Step, 1, 2) + ',C';
            else
                Ops := Step + ',N,C';
        end;
        L.Start(Shape in ['D', 'DE', 'DP']);
        case Shape of
            'B':
                HTemp(Ops, false);
            'E':
                HTemp(Ops, true);
            'D':
                HDb(Ops, false);
            'DE':
                HDb(Ops, true);
            'V':
                HVisiblePart(Ops);
            'H':
                HHiddenPart(Ops);
            'R':
                HAfterGetRecord(Ops);
            'C':
                HAfterGetCurr(Ops);
            'M':
                HPageModify(Ops);
            'X':
                HExtModify(Ops);
            'DP':
                HDbPart(Ops);
        end;
        Actual := L.Result();
        // No committed fixture row stays after the last test.
        Row.DeleteAll();
        Commit();
        Assert.AreEqual(Expected(Shape, Step), Actual, Shape + '_' + Step);
    end;

    // One expected string per step, the same for all shapes, except where a shape's own trigger shows in it.
    local procedure Expected(Shape: Text; Step: Text): Text
    var
        Trace: Text;
    begin
        case Step of
            'REF':
                begin
                    Trace := 't tm2 N 2c ';
                    case Shape of
                        'R', 'DP':
                            Trace := 'gr1 gr2 ' + Trace;
                        'C':
                            Trace := 'gc1 gc2 ' + Trace;
                    end;
                    exit(Trace + '| 1n1 2c 3n3');
                end;
            'N':
                exit('/N N 2c /N N 2c /C | 1n1 2c 3n3');
            'P':
                exit('/P N 2c /N N 2c /C | 1n1 2c 3n3');
            'F':
                exit('/F Y 2c /N N 2c /C | 1n1 2c 3n3');
            'L':
                exit('/L Y 2c /N N 2c /C | 1n1 2c 3n3');
            'KH':
                exit('/KH Y 2c /N N 2c /C | 1n1 2c 3n3');
            'KO':
                exit('/KO N 2c /N N 2c /C | 1n1 2c 3n3');
            'RH':
                exit('/RH Y 2c /N N 2c /C | 1n1 2c 3n3');
            'RO':
                exit('/RO N 2c /N N 2c /C | 1n1 2c 3n3');
            'A0':
                exit('/A0 2c /N N 2c /C | 1n1 2c 3n3');
            'A1':
                exit('/A1 2c /N N 2c /C | 1n1 2c 3n3');
            'U0':
                exit('/U0 N 2c /N N 2c /C | 1n1 2c 3n3');
            'U1':
                exit('/U1 Y 2c /N N 2c /C | 1n1 2c 3n3');
            'SF':
                exit('/SF 2c /N N 2c /C | 1n1 2c 3n3');
            'RD':
                exit('/RD c 2c /N N 2c /C | 1n1 2c 3n3');
            'CL':
                exit('/C | 1n1 2c 3n3');
            'cA_N':
                exit('/cA u 2d /N N 2d /C | 1n1 2c 3n3');
            'cA_C':
                exit('/cA u 2d /C | 1n1 2c 3n3');
            'cM_N':
                exit('/cM u tm2 2d /N N 2d /C | 1n1 2d 3n3');
            'cM_C':
                exit('/cM u tm2 2d /C | 1n1 2d 3n3');
            'cS_N':
                exit('/cS u tm2 2c /N N 2c /C | 1n1 2c 3n3');
            'cS_C':
                exit('/cS u tm2 2c /C | 1n1 2c 3n3');
            'cO_N':
                exit('/cO u tm2 2c /N N 2c /C | 1n1 2d 3n3');
            'cO_C':
                exit('/cO u tm2 2c /C | 1n1 2d 3n3');
            'cV_N':
                exit('/cV u ' + OnModifyRecordLine(Shape) + 'tm2 2d /N N 2d /C | 1n1 2d 3n3');
            'cV_C':
                exit('/cV u ' + OnModifyRecordLine(Shape) + 'tm2 2d /C | 1n1 2d 3n3');
            'cD_N':
                begin
                    // A database row deleted by the second change: Next runs the close triggers twice and answers No.
                    if Shape in ['D', 'DE', 'DP'] then
                        exit('/cD u 2c /N qc2 cl2 qc2 cl2 N 2c /C | 1n1 3n3');
                    exit('/cD u 2c /N N 2c /C | 1n1 3n3');
                end;
            'cD_C':
                exit('/cD u 2c /C | 1n1 3n3');
            'cK_N':
                exit('/cK u 9c /N N 9c /C | 1n1 3n3 9c');
            'cK_C':
                exit('/cK u 9c /C | 1n1 3n3 9c');
        end;
    end;

    local procedure OnModifyRecordLine(Shape: Text): Text
    begin
        case Shape of
            'M':
                exit('mr2 ');
            'X':
                exit('xmr2 ');
        end;
        exit('');
    end;

    local procedure HTemp(Ops: Text; Edit: Boolean)
    var
        P: TestPage "LT FZP TempView";
        O: Text;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoTemp(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoTemp(var P: TestPage "LT FZP TempView"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HDb(Ops: Text; Edit: Boolean)
    var
        P: TestPage "LT FZP DbView";
        O: Text;
    begin
        if Edit then
            P.OpenEdit()
        else
            P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoDb(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoDb(var P: TestPage "LT FZP DbView"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HVisiblePart(Ops: Text)
    var
        P: TestPage "LT FZP VisiblePart";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoVisiblePart(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoVisiblePart(var P: TestPage "LT FZP VisiblePart"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HHiddenPart(Ops: Text)
    var
        P: TestPage "LT FZP HiddenPart";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoHiddenPart(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoHiddenPart(var P: TestPage "LT FZP HiddenPart"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HAfterGetRecord(Ops: Text)
    var
        P: TestPage "LT FZP AfterGetRecord";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoAfterGetRecord(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoAfterGetRecord(var P: TestPage "LT FZP AfterGetRecord"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HAfterGetCurr(Ops: Text)
    var
        P: TestPage "LT FZP AfterGetCurr";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoAfterGetCurr(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoAfterGetCurr(var P: TestPage "LT FZP AfterGetCurr"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HPageModify(Ops: Text)
    var
        P: TestPage "LT FZP PageModifyRecord";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoPageModify(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoPageModify(var P: TestPage "LT FZP PageModifyRecord"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HExtModify(Ops: Text)
    var
        P: TestPage "LT FZP ExtModifyRecord";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoExtModify(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoExtModify(var P: TestPage "LT FZP ExtModifyRecord"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    local procedure HDbPart(Ops: Text)
    var
        P: TestPage "LT FZP DbPartGetRecord";
        O: Text;
    begin
        P.OpenView();
        P.Next();
        P.DD.Drilldown();
        Commit();
        asserterror begin L.B(P.Next()); Commit(); Error('~'); end;
        L.After('R');
        L.Add(P.No.Value() + P.Status.Value());
        if Ops = '' then
            exit;
        L.Cut();
        foreach O in Ops.Split(',') do begin
            L.Add('/' + O);
            asserterror begin DoDbPart(P, O); Commit(); Error('~'); end;
            L.After(O);
            if L.Open() then
                L.Add(P.No.Value() + P.Status.Value());
        end;
    end;

    local procedure DoDbPart(var P: TestPage "LT FZP DbPartGetRecord"; O: Text)
    var
        Row: Record "LT FZP Row";
    begin
        case O of
            'N': L.B(P.Next());
            'P': L.B(P.Previous());
            'F': L.B(P.First());
            'L': L.B(P.Last());
            'KH': L.B(P.GoToKey(2));
            'KO': L.B(P.GoToKey(1));
            'RH': begin Row."No." := 2; L.B(P.GoToRecord(Row)); end;
            'RO': begin Row."No." := 1; L.B(P.GoToRecord(Row)); end;
            'A0': P.Filter.Ascending(false);
            'A1': P.Filter.Ascending(true);
            'U0': L.B(P.Filter.Ascending(false));
            'U1': L.B(P.Filter.Ascending(true));
            'SF': P.Filter.SetFilter("No.", '1..3');
            'RD': L.Add(P.Status.Value());
            'C': P.Close();
            else begin L.Mode(O); P.DD2.Drilldown(); end;
        end;
    end;

    [Test] procedure TempView_Refused() begin Check('B', 'REF'); end;
    [Test] procedure TempView_Next() begin Check('B', 'N'); end;
    [Test] procedure TempView_Previous() begin Check('B', 'P'); end;
    [Test] procedure TempView_First() begin Check('B', 'F'); end;
    [Test] procedure TempView_Last() begin Check('B', 'L'); end;
    [Test] procedure TempView_GoToKeyHeld() begin Check('B', 'KH'); end;
    [Test] procedure TempView_GoToKeyOther() begin Check('B', 'KO'); end;
    [Test] procedure TempView_GoToRecordHeld() begin Check('B', 'RH'); end;
    [Test] procedure TempView_GoToRecordOther() begin Check('B', 'RO'); end;
    [Test] procedure TempView_AscendingFalse() begin Check('B', 'A0'); end;
    [Test] procedure TempView_AscendingTrue() begin Check('B', 'A1'); end;
    [Test] procedure TempView_AscendingFalseUsed() begin Check('B', 'U0'); end;
    [Test] procedure TempView_AscendingTrueUsed() begin Check('B', 'U1'); end;
    [Test] procedure TempView_SetFilter() begin Check('B', 'SF'); end;
    [Test] procedure TempView_ReadField() begin Check('B', 'RD'); end;
    [Test] procedure TempView_Close() begin Check('B', 'CL'); end;
    [Test] procedure TempView_Assign_Next() begin Check('B', 'cA_N'); end;
    [Test] procedure TempView_Assign_Close() begin Check('B', 'cA_C'); end;
    [Test] procedure TempView_Modify_Next() begin Check('B', 'cM_N'); end;
    [Test] procedure TempView_Modify_Close() begin Check('B', 'cM_C'); end;
    [Test] procedure TempView_ModifySame_Next() begin Check('B', 'cS_N'); end;
    [Test] procedure TempView_ModifySame_Close() begin Check('B', 'cS_C'); end;
    [Test] procedure TempView_OtherVar_Next() begin Check('B', 'cO_N'); end;
    [Test] procedure TempView_OtherVar_Close() begin Check('B', 'cO_C'); end;
    [Test] procedure TempView_SaveRecord_Next() begin Check('B', 'cV_N'); end;
    [Test] procedure TempView_SaveRecord_Close() begin Check('B', 'cV_C'); end;
    [Test] procedure TempView_Delete_Next() begin Check('B', 'cD_N'); end;
    [Test] procedure TempView_Delete_Close() begin Check('B', 'cD_C'); end;
    [Test] procedure TempView_Rename_Next() begin Check('B', 'cK_N'); end;
    [Test] procedure TempView_Rename_Close() begin Check('B', 'cK_C'); end;

    [Test] procedure TempEdit_Refused() begin Check('E', 'REF'); end;
    [Test] procedure TempEdit_Next() begin Check('E', 'N'); end;
    [Test] procedure TempEdit_Previous() begin Check('E', 'P'); end;
    [Test] procedure TempEdit_First() begin Check('E', 'F'); end;
    [Test] procedure TempEdit_Last() begin Check('E', 'L'); end;
    [Test] procedure TempEdit_GoToKeyHeld() begin Check('E', 'KH'); end;
    [Test] procedure TempEdit_GoToKeyOther() begin Check('E', 'KO'); end;
    [Test] procedure TempEdit_GoToRecordHeld() begin Check('E', 'RH'); end;
    [Test] procedure TempEdit_GoToRecordOther() begin Check('E', 'RO'); end;
    [Test] procedure TempEdit_AscendingFalse() begin Check('E', 'A0'); end;
    [Test] procedure TempEdit_AscendingTrue() begin Check('E', 'A1'); end;
    [Test] procedure TempEdit_AscendingFalseUsed() begin Check('E', 'U0'); end;
    [Test] procedure TempEdit_AscendingTrueUsed() begin Check('E', 'U1'); end;
    [Test] procedure TempEdit_SetFilter() begin Check('E', 'SF'); end;
    [Test] procedure TempEdit_ReadField() begin Check('E', 'RD'); end;
    [Test] procedure TempEdit_Close() begin Check('E', 'CL'); end;
    [Test] procedure TempEdit_Assign_Next() begin Check('E', 'cA_N'); end;
    [Test] procedure TempEdit_Assign_Close() begin Check('E', 'cA_C'); end;
    [Test] procedure TempEdit_Modify_Next() begin Check('E', 'cM_N'); end;
    [Test] procedure TempEdit_Modify_Close() begin Check('E', 'cM_C'); end;
    [Test] procedure TempEdit_ModifySame_Next() begin Check('E', 'cS_N'); end;
    [Test] procedure TempEdit_ModifySame_Close() begin Check('E', 'cS_C'); end;
    [Test] procedure TempEdit_OtherVar_Next() begin Check('E', 'cO_N'); end;
    [Test] procedure TempEdit_OtherVar_Close() begin Check('E', 'cO_C'); end;
    [Test] procedure TempEdit_SaveRecord_Next() begin Check('E', 'cV_N'); end;
    [Test] procedure TempEdit_SaveRecord_Close() begin Check('E', 'cV_C'); end;
    [Test] procedure TempEdit_Delete_Next() begin Check('E', 'cD_N'); end;
    [Test] procedure TempEdit_Delete_Close() begin Check('E', 'cD_C'); end;
    [Test] procedure TempEdit_Rename_Next() begin Check('E', 'cK_N'); end;
    [Test] procedure TempEdit_Rename_Close() begin Check('E', 'cK_C'); end;

    [Test] procedure DbView_Refused() begin Check('D', 'REF'); end;
    [Test] procedure DbView_Next() begin Check('D', 'N'); end;
    [Test] procedure DbView_Previous() begin Check('D', 'P'); end;
    [Test] procedure DbView_First() begin Check('D', 'F'); end;
    [Test] procedure DbView_Last() begin Check('D', 'L'); end;
    [Test] procedure DbView_GoToKeyHeld() begin Check('D', 'KH'); end;
    [Test] procedure DbView_GoToKeyOther() begin Check('D', 'KO'); end;
    [Test] procedure DbView_GoToRecordHeld() begin Check('D', 'RH'); end;
    [Test] procedure DbView_GoToRecordOther() begin Check('D', 'RO'); end;
    [Test] procedure DbView_AscendingFalse() begin Check('D', 'A0'); end;
    [Test] procedure DbView_AscendingTrue() begin Check('D', 'A1'); end;
    [Test] procedure DbView_AscendingFalseUsed() begin Check('D', 'U0'); end;
    [Test] procedure DbView_AscendingTrueUsed() begin Check('D', 'U1'); end;
    [Test] procedure DbView_SetFilter() begin Check('D', 'SF'); end;
    [Test] procedure DbView_ReadField() begin Check('D', 'RD'); end;
    [Test] procedure DbView_Close() begin Check('D', 'CL'); end;
    [Test] procedure DbView_Assign_Next() begin Check('D', 'cA_N'); end;
    [Test] procedure DbView_Assign_Close() begin Check('D', 'cA_C'); end;
    [Test] procedure DbView_Modify_Next() begin Check('D', 'cM_N'); end;
    [Test] procedure DbView_Modify_Close() begin Check('D', 'cM_C'); end;
    [Test] procedure DbView_ModifySame_Next() begin Check('D', 'cS_N'); end;
    [Test] procedure DbView_ModifySame_Close() begin Check('D', 'cS_C'); end;
    [Test] procedure DbView_OtherVar_Next() begin Check('D', 'cO_N'); end;
    [Test] procedure DbView_OtherVar_Close() begin Check('D', 'cO_C'); end;
    [Test] procedure DbView_SaveRecord_Next() begin Check('D', 'cV_N'); end;
    [Test] procedure DbView_SaveRecord_Close() begin Check('D', 'cV_C'); end;
    [Test] procedure DbView_Delete_Next() begin Check('D', 'cD_N'); end;
    [Test] procedure DbView_Delete_Close() begin Check('D', 'cD_C'); end;
    [Test] procedure DbView_Rename_Next() begin Check('D', 'cK_N'); end;
    [Test] procedure DbView_Rename_Close() begin Check('D', 'cK_C'); end;

    [Test] procedure DbEdit_Refused() begin Check('DE', 'REF'); end;
    [Test] procedure DbEdit_Next() begin Check('DE', 'N'); end;
    [Test] procedure DbEdit_Previous() begin Check('DE', 'P'); end;
    [Test] procedure DbEdit_First() begin Check('DE', 'F'); end;
    [Test] procedure DbEdit_Last() begin Check('DE', 'L'); end;
    [Test] procedure DbEdit_GoToKeyHeld() begin Check('DE', 'KH'); end;
    [Test] procedure DbEdit_GoToKeyOther() begin Check('DE', 'KO'); end;
    [Test] procedure DbEdit_GoToRecordHeld() begin Check('DE', 'RH'); end;
    [Test] procedure DbEdit_GoToRecordOther() begin Check('DE', 'RO'); end;
    [Test] procedure DbEdit_AscendingFalse() begin Check('DE', 'A0'); end;
    [Test] procedure DbEdit_AscendingTrue() begin Check('DE', 'A1'); end;
    [Test] procedure DbEdit_AscendingFalseUsed() begin Check('DE', 'U0'); end;
    [Test] procedure DbEdit_AscendingTrueUsed() begin Check('DE', 'U1'); end;
    [Test] procedure DbEdit_SetFilter() begin Check('DE', 'SF'); end;
    [Test] procedure DbEdit_ReadField() begin Check('DE', 'RD'); end;
    [Test] procedure DbEdit_Close() begin Check('DE', 'CL'); end;
    [Test] procedure DbEdit_Assign_Next() begin Check('DE', 'cA_N'); end;
    [Test] procedure DbEdit_Assign_Close() begin Check('DE', 'cA_C'); end;
    [Test] procedure DbEdit_Modify_Next() begin Check('DE', 'cM_N'); end;
    [Test] procedure DbEdit_Modify_Close() begin Check('DE', 'cM_C'); end;
    [Test] procedure DbEdit_ModifySame_Next() begin Check('DE', 'cS_N'); end;
    [Test] procedure DbEdit_ModifySame_Close() begin Check('DE', 'cS_C'); end;
    [Test] procedure DbEdit_OtherVar_Next() begin Check('DE', 'cO_N'); end;
    [Test] procedure DbEdit_OtherVar_Close() begin Check('DE', 'cO_C'); end;
    [Test] procedure DbEdit_SaveRecord_Next() begin Check('DE', 'cV_N'); end;
    [Test] procedure DbEdit_SaveRecord_Close() begin Check('DE', 'cV_C'); end;
    [Test] procedure DbEdit_Delete_Next() begin Check('DE', 'cD_N'); end;
    [Test] procedure DbEdit_Delete_Close() begin Check('DE', 'cD_C'); end;
    [Test] procedure DbEdit_Rename_Next() begin Check('DE', 'cK_N'); end;
    [Test] procedure DbEdit_Rename_Close() begin Check('DE', 'cK_C'); end;

    [Test] procedure VisiblePart_Refused() begin Check('V', 'REF'); end;
    [Test] procedure VisiblePart_Next() begin Check('V', 'N'); end;
    [Test] procedure VisiblePart_Previous() begin Check('V', 'P'); end;
    [Test] procedure VisiblePart_First() begin Check('V', 'F'); end;
    [Test] procedure VisiblePart_Last() begin Check('V', 'L'); end;
    [Test] procedure VisiblePart_GoToKeyHeld() begin Check('V', 'KH'); end;
    [Test] procedure VisiblePart_GoToKeyOther() begin Check('V', 'KO'); end;
    [Test] procedure VisiblePart_GoToRecordHeld() begin Check('V', 'RH'); end;
    [Test] procedure VisiblePart_GoToRecordOther() begin Check('V', 'RO'); end;
    [Test] procedure VisiblePart_AscendingFalse() begin Check('V', 'A0'); end;
    [Test] procedure VisiblePart_AscendingTrue() begin Check('V', 'A1'); end;
    [Test] procedure VisiblePart_AscendingFalseUsed() begin Check('V', 'U0'); end;
    [Test] procedure VisiblePart_AscendingTrueUsed() begin Check('V', 'U1'); end;
    [Test] procedure VisiblePart_SetFilter() begin Check('V', 'SF'); end;
    [Test] procedure VisiblePart_ReadField() begin Check('V', 'RD'); end;
    [Test] procedure VisiblePart_Close() begin Check('V', 'CL'); end;
    [Test] procedure VisiblePart_Assign_Next() begin Check('V', 'cA_N'); end;
    [Test] procedure VisiblePart_Assign_Close() begin Check('V', 'cA_C'); end;
    [Test] procedure VisiblePart_Modify_Next() begin Check('V', 'cM_N'); end;
    [Test] procedure VisiblePart_Modify_Close() begin Check('V', 'cM_C'); end;
    [Test] procedure VisiblePart_ModifySame_Next() begin Check('V', 'cS_N'); end;
    [Test] procedure VisiblePart_ModifySame_Close() begin Check('V', 'cS_C'); end;
    [Test] procedure VisiblePart_OtherVar_Next() begin Check('V', 'cO_N'); end;
    [Test] procedure VisiblePart_OtherVar_Close() begin Check('V', 'cO_C'); end;
    [Test] procedure VisiblePart_SaveRecord_Next() begin Check('V', 'cV_N'); end;
    [Test] procedure VisiblePart_SaveRecord_Close() begin Check('V', 'cV_C'); end;
    [Test] procedure VisiblePart_Delete_Next() begin Check('V', 'cD_N'); end;
    [Test] procedure VisiblePart_Delete_Close() begin Check('V', 'cD_C'); end;
    [Test] procedure VisiblePart_Rename_Next() begin Check('V', 'cK_N'); end;
    [Test] procedure VisiblePart_Rename_Close() begin Check('V', 'cK_C'); end;

    [Test] procedure HiddenPart_Refused() begin Check('H', 'REF'); end;
    [Test] procedure HiddenPart_Next() begin Check('H', 'N'); end;
    [Test] procedure HiddenPart_Previous() begin Check('H', 'P'); end;
    [Test] procedure HiddenPart_First() begin Check('H', 'F'); end;
    [Test] procedure HiddenPart_Last() begin Check('H', 'L'); end;
    [Test] procedure HiddenPart_GoToKeyHeld() begin Check('H', 'KH'); end;
    [Test] procedure HiddenPart_GoToKeyOther() begin Check('H', 'KO'); end;
    [Test] procedure HiddenPart_GoToRecordHeld() begin Check('H', 'RH'); end;
    [Test] procedure HiddenPart_GoToRecordOther() begin Check('H', 'RO'); end;
    [Test] procedure HiddenPart_AscendingFalse() begin Check('H', 'A0'); end;
    [Test] procedure HiddenPart_AscendingTrue() begin Check('H', 'A1'); end;
    [Test] procedure HiddenPart_AscendingFalseUsed() begin Check('H', 'U0'); end;
    [Test] procedure HiddenPart_AscendingTrueUsed() begin Check('H', 'U1'); end;
    [Test] procedure HiddenPart_SetFilter() begin Check('H', 'SF'); end;
    [Test] procedure HiddenPart_ReadField() begin Check('H', 'RD'); end;
    [Test] procedure HiddenPart_Close() begin Check('H', 'CL'); end;
    [Test] procedure HiddenPart_Assign_Next() begin Check('H', 'cA_N'); end;
    [Test] procedure HiddenPart_Assign_Close() begin Check('H', 'cA_C'); end;
    [Test] procedure HiddenPart_Modify_Next() begin Check('H', 'cM_N'); end;
    [Test] procedure HiddenPart_Modify_Close() begin Check('H', 'cM_C'); end;
    [Test] procedure HiddenPart_ModifySame_Next() begin Check('H', 'cS_N'); end;
    [Test] procedure HiddenPart_ModifySame_Close() begin Check('H', 'cS_C'); end;
    [Test] procedure HiddenPart_OtherVar_Next() begin Check('H', 'cO_N'); end;
    [Test] procedure HiddenPart_OtherVar_Close() begin Check('H', 'cO_C'); end;
    [Test] procedure HiddenPart_SaveRecord_Next() begin Check('H', 'cV_N'); end;
    [Test] procedure HiddenPart_SaveRecord_Close() begin Check('H', 'cV_C'); end;
    [Test] procedure HiddenPart_Delete_Next() begin Check('H', 'cD_N'); end;
    [Test] procedure HiddenPart_Delete_Close() begin Check('H', 'cD_C'); end;
    [Test] procedure HiddenPart_Rename_Next() begin Check('H', 'cK_N'); end;
    [Test] procedure HiddenPart_Rename_Close() begin Check('H', 'cK_C'); end;

    [Test] procedure AfterGetRecord_Refused() begin Check('R', 'REF'); end;
    [Test] procedure AfterGetRecord_Next() begin Check('R', 'N'); end;
    [Test] procedure AfterGetRecord_Previous() begin Check('R', 'P'); end;
    [Test] procedure AfterGetRecord_First() begin Check('R', 'F'); end;
    [Test] procedure AfterGetRecord_Last() begin Check('R', 'L'); end;
    [Test] procedure AfterGetRecord_GoToKeyHeld() begin Check('R', 'KH'); end;
    [Test] procedure AfterGetRecord_GoToKeyOther() begin Check('R', 'KO'); end;
    [Test] procedure AfterGetRecord_GoToRecordHeld() begin Check('R', 'RH'); end;
    [Test] procedure AfterGetRecord_GoToRecordOther() begin Check('R', 'RO'); end;
    [Test] procedure AfterGetRecord_AscendingFalse() begin Check('R', 'A0'); end;
    [Test] procedure AfterGetRecord_AscendingTrue() begin Check('R', 'A1'); end;
    [Test] procedure AfterGetRecord_AscendingFalseUsed() begin Check('R', 'U0'); end;
    [Test] procedure AfterGetRecord_AscendingTrueUsed() begin Check('R', 'U1'); end;
    [Test] procedure AfterGetRecord_SetFilter() begin Check('R', 'SF'); end;
    [Test] procedure AfterGetRecord_ReadField() begin Check('R', 'RD'); end;
    [Test] procedure AfterGetRecord_Close() begin Check('R', 'CL'); end;
    [Test] procedure AfterGetRecord_Assign_Next() begin Check('R', 'cA_N'); end;
    [Test] procedure AfterGetRecord_Assign_Close() begin Check('R', 'cA_C'); end;
    [Test] procedure AfterGetRecord_Modify_Next() begin Check('R', 'cM_N'); end;
    [Test] procedure AfterGetRecord_Modify_Close() begin Check('R', 'cM_C'); end;
    [Test] procedure AfterGetRecord_ModifySame_Next() begin Check('R', 'cS_N'); end;
    [Test] procedure AfterGetRecord_ModifySame_Close() begin Check('R', 'cS_C'); end;
    [Test] procedure AfterGetRecord_OtherVar_Next() begin Check('R', 'cO_N'); end;
    [Test] procedure AfterGetRecord_OtherVar_Close() begin Check('R', 'cO_C'); end;
    [Test] procedure AfterGetRecord_SaveRecord_Next() begin Check('R', 'cV_N'); end;
    [Test] procedure AfterGetRecord_SaveRecord_Close() begin Check('R', 'cV_C'); end;
    [Test] procedure AfterGetRecord_Delete_Next() begin Check('R', 'cD_N'); end;
    [Test] procedure AfterGetRecord_Delete_Close() begin Check('R', 'cD_C'); end;
    [Test] procedure AfterGetRecord_Rename_Next() begin Check('R', 'cK_N'); end;
    [Test] procedure AfterGetRecord_Rename_Close() begin Check('R', 'cK_C'); end;

    [Test] procedure AfterGetCurr_Refused() begin Check('C', 'REF'); end;
    [Test] procedure AfterGetCurr_Next() begin Check('C', 'N'); end;
    [Test] procedure AfterGetCurr_Previous() begin Check('C', 'P'); end;
    [Test] procedure AfterGetCurr_First() begin Check('C', 'F'); end;
    [Test] procedure AfterGetCurr_Last() begin Check('C', 'L'); end;
    [Test] procedure AfterGetCurr_GoToKeyHeld() begin Check('C', 'KH'); end;
    [Test] procedure AfterGetCurr_GoToKeyOther() begin Check('C', 'KO'); end;
    [Test] procedure AfterGetCurr_GoToRecordHeld() begin Check('C', 'RH'); end;
    [Test] procedure AfterGetCurr_GoToRecordOther() begin Check('C', 'RO'); end;
    [Test] procedure AfterGetCurr_AscendingFalse() begin Check('C', 'A0'); end;
    [Test] procedure AfterGetCurr_AscendingTrue() begin Check('C', 'A1'); end;
    [Test] procedure AfterGetCurr_AscendingFalseUsed() begin Check('C', 'U0'); end;
    [Test] procedure AfterGetCurr_AscendingTrueUsed() begin Check('C', 'U1'); end;
    [Test] procedure AfterGetCurr_SetFilter() begin Check('C', 'SF'); end;
    [Test] procedure AfterGetCurr_ReadField() begin Check('C', 'RD'); end;
    [Test] procedure AfterGetCurr_Close() begin Check('C', 'CL'); end;
    [Test] procedure AfterGetCurr_Assign_Next() begin Check('C', 'cA_N'); end;
    [Test] procedure AfterGetCurr_Assign_Close() begin Check('C', 'cA_C'); end;
    [Test] procedure AfterGetCurr_Modify_Next() begin Check('C', 'cM_N'); end;
    [Test] procedure AfterGetCurr_Modify_Close() begin Check('C', 'cM_C'); end;
    [Test] procedure AfterGetCurr_ModifySame_Next() begin Check('C', 'cS_N'); end;
    [Test] procedure AfterGetCurr_ModifySame_Close() begin Check('C', 'cS_C'); end;
    [Test] procedure AfterGetCurr_OtherVar_Next() begin Check('C', 'cO_N'); end;
    [Test] procedure AfterGetCurr_OtherVar_Close() begin Check('C', 'cO_C'); end;
    [Test] procedure AfterGetCurr_SaveRecord_Next() begin Check('C', 'cV_N'); end;
    [Test] procedure AfterGetCurr_SaveRecord_Close() begin Check('C', 'cV_C'); end;
    [Test] procedure AfterGetCurr_Delete_Next() begin Check('C', 'cD_N'); end;
    [Test] procedure AfterGetCurr_Delete_Close() begin Check('C', 'cD_C'); end;
    [Test] procedure AfterGetCurr_Rename_Next() begin Check('C', 'cK_N'); end;
    [Test] procedure AfterGetCurr_Rename_Close() begin Check('C', 'cK_C'); end;

    [Test] procedure PageModifyRecord_Refused() begin Check('M', 'REF'); end;
    [Test] procedure PageModifyRecord_Next() begin Check('M', 'N'); end;
    [Test] procedure PageModifyRecord_Previous() begin Check('M', 'P'); end;
    [Test] procedure PageModifyRecord_First() begin Check('M', 'F'); end;
    [Test] procedure PageModifyRecord_Last() begin Check('M', 'L'); end;
    [Test] procedure PageModifyRecord_GoToKeyHeld() begin Check('M', 'KH'); end;
    [Test] procedure PageModifyRecord_GoToKeyOther() begin Check('M', 'KO'); end;
    [Test] procedure PageModifyRecord_GoToRecordHeld() begin Check('M', 'RH'); end;
    [Test] procedure PageModifyRecord_GoToRecordOther() begin Check('M', 'RO'); end;
    [Test] procedure PageModifyRecord_AscendingFalse() begin Check('M', 'A0'); end;
    [Test] procedure PageModifyRecord_AscendingTrue() begin Check('M', 'A1'); end;
    [Test] procedure PageModifyRecord_AscendingFalseUsed() begin Check('M', 'U0'); end;
    [Test] procedure PageModifyRecord_AscendingTrueUsed() begin Check('M', 'U1'); end;
    [Test] procedure PageModifyRecord_SetFilter() begin Check('M', 'SF'); end;
    [Test] procedure PageModifyRecord_ReadField() begin Check('M', 'RD'); end;
    [Test] procedure PageModifyRecord_Close() begin Check('M', 'CL'); end;
    [Test] procedure PageModifyRecord_Assign_Next() begin Check('M', 'cA_N'); end;
    [Test] procedure PageModifyRecord_Assign_Close() begin Check('M', 'cA_C'); end;
    [Test] procedure PageModifyRecord_Modify_Next() begin Check('M', 'cM_N'); end;
    [Test] procedure PageModifyRecord_Modify_Close() begin Check('M', 'cM_C'); end;
    [Test] procedure PageModifyRecord_ModifySame_Next() begin Check('M', 'cS_N'); end;
    [Test] procedure PageModifyRecord_ModifySame_Close() begin Check('M', 'cS_C'); end;
    [Test] procedure PageModifyRecord_OtherVar_Next() begin Check('M', 'cO_N'); end;
    [Test] procedure PageModifyRecord_OtherVar_Close() begin Check('M', 'cO_C'); end;
    [Test] procedure PageModifyRecord_SaveRecord_Next() begin Check('M', 'cV_N'); end;
    [Test] procedure PageModifyRecord_SaveRecord_Close() begin Check('M', 'cV_C'); end;
    [Test] procedure PageModifyRecord_Delete_Next() begin Check('M', 'cD_N'); end;
    [Test] procedure PageModifyRecord_Delete_Close() begin Check('M', 'cD_C'); end;
    [Test] procedure PageModifyRecord_Rename_Next() begin Check('M', 'cK_N'); end;
    [Test] procedure PageModifyRecord_Rename_Close() begin Check('M', 'cK_C'); end;

    [Test] procedure ExtModifyRecord_Refused() begin Check('X', 'REF'); end;
    [Test] procedure ExtModifyRecord_Next() begin Check('X', 'N'); end;
    [Test] procedure ExtModifyRecord_Previous() begin Check('X', 'P'); end;
    [Test] procedure ExtModifyRecord_First() begin Check('X', 'F'); end;
    [Test] procedure ExtModifyRecord_Last() begin Check('X', 'L'); end;
    [Test] procedure ExtModifyRecord_GoToKeyHeld() begin Check('X', 'KH'); end;
    [Test] procedure ExtModifyRecord_GoToKeyOther() begin Check('X', 'KO'); end;
    [Test] procedure ExtModifyRecord_GoToRecordHeld() begin Check('X', 'RH'); end;
    [Test] procedure ExtModifyRecord_GoToRecordOther() begin Check('X', 'RO'); end;
    [Test] procedure ExtModifyRecord_AscendingFalse() begin Check('X', 'A0'); end;
    [Test] procedure ExtModifyRecord_AscendingTrue() begin Check('X', 'A1'); end;
    [Test] procedure ExtModifyRecord_AscendingFalseUsed() begin Check('X', 'U0'); end;
    [Test] procedure ExtModifyRecord_AscendingTrueUsed() begin Check('X', 'U1'); end;
    [Test] procedure ExtModifyRecord_SetFilter() begin Check('X', 'SF'); end;
    [Test] procedure ExtModifyRecord_ReadField() begin Check('X', 'RD'); end;
    [Test] procedure ExtModifyRecord_Close() begin Check('X', 'CL'); end;
    [Test] procedure ExtModifyRecord_Assign_Next() begin Check('X', 'cA_N'); end;
    [Test] procedure ExtModifyRecord_Assign_Close() begin Check('X', 'cA_C'); end;
    [Test] procedure ExtModifyRecord_Modify_Next() begin Check('X', 'cM_N'); end;
    [Test] procedure ExtModifyRecord_Modify_Close() begin Check('X', 'cM_C'); end;
    [Test] procedure ExtModifyRecord_ModifySame_Next() begin Check('X', 'cS_N'); end;
    [Test] procedure ExtModifyRecord_ModifySame_Close() begin Check('X', 'cS_C'); end;
    [Test] procedure ExtModifyRecord_OtherVar_Next() begin Check('X', 'cO_N'); end;
    [Test] procedure ExtModifyRecord_OtherVar_Close() begin Check('X', 'cO_C'); end;
    [Test] procedure ExtModifyRecord_SaveRecord_Next() begin Check('X', 'cV_N'); end;
    [Test] procedure ExtModifyRecord_SaveRecord_Close() begin Check('X', 'cV_C'); end;
    [Test] procedure ExtModifyRecord_Delete_Next() begin Check('X', 'cD_N'); end;
    [Test] procedure ExtModifyRecord_Delete_Close() begin Check('X', 'cD_C'); end;
    [Test] procedure ExtModifyRecord_Rename_Next() begin Check('X', 'cK_N'); end;
    [Test] procedure ExtModifyRecord_Rename_Close() begin Check('X', 'cK_C'); end;

    [Test] procedure DbPartGetRecord_Refused() begin Check('DP', 'REF'); end;
    [Test] procedure DbPartGetRecord_Next() begin Check('DP', 'N'); end;
    [Test] procedure DbPartGetRecord_Previous() begin Check('DP', 'P'); end;
    [Test] procedure DbPartGetRecord_First() begin Check('DP', 'F'); end;
    [Test] procedure DbPartGetRecord_Last() begin Check('DP', 'L'); end;
    [Test] procedure DbPartGetRecord_GoToKeyHeld() begin Check('DP', 'KH'); end;
    [Test] procedure DbPartGetRecord_GoToKeyOther() begin Check('DP', 'KO'); end;
    [Test] procedure DbPartGetRecord_GoToRecordHeld() begin Check('DP', 'RH'); end;
    [Test] procedure DbPartGetRecord_GoToRecordOther() begin Check('DP', 'RO'); end;
    [Test] procedure DbPartGetRecord_AscendingFalse() begin Check('DP', 'A0'); end;
    [Test] procedure DbPartGetRecord_AscendingTrue() begin Check('DP', 'A1'); end;
    [Test] procedure DbPartGetRecord_AscendingFalseUsed() begin Check('DP', 'U0'); end;
    [Test] procedure DbPartGetRecord_AscendingTrueUsed() begin Check('DP', 'U1'); end;
    [Test] procedure DbPartGetRecord_SetFilter() begin Check('DP', 'SF'); end;
    [Test] procedure DbPartGetRecord_ReadField() begin Check('DP', 'RD'); end;
    [Test] procedure DbPartGetRecord_Close() begin Check('DP', 'CL'); end;
    [Test] procedure DbPartGetRecord_Assign_Next() begin Check('DP', 'cA_N'); end;
    [Test] procedure DbPartGetRecord_Assign_Close() begin Check('DP', 'cA_C'); end;
    [Test] procedure DbPartGetRecord_Modify_Next() begin Check('DP', 'cM_N'); end;
    [Test] procedure DbPartGetRecord_Modify_Close() begin Check('DP', 'cM_C'); end;
    [Test] procedure DbPartGetRecord_ModifySame_Next() begin Check('DP', 'cS_N'); end;
    [Test] procedure DbPartGetRecord_ModifySame_Close() begin Check('DP', 'cS_C'); end;
    [Test] procedure DbPartGetRecord_OtherVar_Next() begin Check('DP', 'cO_N'); end;
    [Test] procedure DbPartGetRecord_OtherVar_Close() begin Check('DP', 'cO_C'); end;
    [Test] procedure DbPartGetRecord_SaveRecord_Next() begin Check('DP', 'cV_N'); end;
    [Test] procedure DbPartGetRecord_SaveRecord_Close() begin Check('DP', 'cV_C'); end;
    [Test] procedure DbPartGetRecord_Delete_Next() begin Check('DP', 'cD_N'); end;
    [Test] procedure DbPartGetRecord_Delete_Close() begin Check('DP', 'cD_C'); end;
    [Test] procedure DbPartGetRecord_Rename_Next() begin Check('DP', 'cK_N'); end;
    [Test] procedure DbPartGetRecord_Rename_Close() begin Check('DP', 'cK_C'); end;
}
