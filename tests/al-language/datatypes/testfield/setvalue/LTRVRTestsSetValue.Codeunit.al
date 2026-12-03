// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// local object: the pages' controls of every type, the tree and the control's OnValidate that changes the view are what is under test
// Fixtures used: shared Assert (60021); own table 97496, log codeunit 97497, pages 97498 and 97499, tests 97574
// Probe (al-runner issue 8698, read-only calls): the issue's page of ListValidateFilterRefresh.al (page 97583) with more controls, as a
//   List (page 97498) and as a tree (page 97499, ShowAsTree, C indented under B). The page stands on the last of three rows A (G0), B
//   and C (G1); SetValue on Name sets SetRange(G1) and calls CurrPage.Update(false); SetValue on Value calls CurrPage.Update(false);
//   then First(), a walk with Next() and Close. The test's read-only calls at three points: before the SetValue on Name, between the
//   two SetValues, after them before First. Block 1: the As* reads of the Integer, Decimal, Date, Time, DateTime and Boolean controls;
//   block 2: OptionCount and GetOption of the Option control, IsExpanded on the row; block 3: GetField by control id, then its Value.
//   And a SetValue that the control cannot take, then ValidationErrorCount and GetValidationError. Readings: the triggers each step
//   runs, the answers of the calls, the shown row, First and the walk, the stored rows.
// BC versions: 27, 28, 29

codeunit 56402 "LT RVR Tests SetValue"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RVR Log";
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT RVR Row";
    begin
        Row.DeleteAll();
        AddRow('G0', 1, 'A', Row.Kind::Alpha, 0);
        AddRow('G1', 2, 'B', Row.Kind::Beta, 0);
        AddRow('G1', 3, 'C', Row.Kind::Gamma, 1);
        Commit();
        Log.Take();
        Clear(Seen);
    end;

    local procedure AddRow(GroupCode: Code[10]; EntryNo: Integer; Name: Text[30]; Kind: Option; Indentation: Integer)
    var
        Row: Record "LT RVR Row";
    begin
        Row.Init();
        Row."Group Code" := GroupCode;
        Row."Entry No." := EntryNo;
        Row.Name := Name;
        Row.Kind := Kind;
        Row.Qty := EntryNo + 0.25;
        Row.Day := DMY2Date(EntryNo, 3, 2026);
        Row.At := 103000T;
        Row.Stamp := CreateDateTime(Row.Day, Row.At);
        Row.Flag := EntryNo = 3;
        Row.Indentation := Indentation;
        Row.Insert();
    end;

    local procedure StoredRows(): Text
    var
        Row: Record "LT RVR Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row.Name + '/' + Row.Value + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    // Last, then a SetValue the Qty control cannot take; the page's and the control's validation errors.
    local procedure RunLinesError()
    var
        Lines: TestPage "LT RVR Lines";
    begin
        Lines.OpenEdit();
        Lines.Last();
        Note('open', Log.Take());
        ClearLastError();
        if TryRunLinesQty(Lines) then
            Note('error', 'none')
        else
            Note('error', GetLastErrorText());
        Note('counts', Format(Lines.ValidationErrorCount()) + '/' + Format(Lines.Qty.ValidationErrorCount()) + ':' + Log.Take());
        if Lines.ValidationErrorCount() > 0 then
            Note('verror', Lines.GetValidationError(1));
        if Lines.Qty.ValidationErrorCount() > 0 then
            Note('cerror', Lines.Qty.GetValidationError(1));
        Note('shown', Lines.Name.Value() + '/' + Lines.Qty.Value());
        Lines.Close();
        Note('close', Log.Take());
        Note('stored', StoredRows());
    end;

    [TryFunction]
    local procedure TryRunLinesQty(var Lines: TestPage "LT RVR Lines")
    begin
        Lines.Qty.SetValue('X');
    end;

    // Last, then a SetValue the Qty control cannot take; the page's and the control's validation errors.
    local procedure RunTreeError()
    var
        Lines: TestPage "LT RVR Tree";
    begin
        Lines.OpenEdit();
        Lines.Last();
        Note('open', Log.Take());
        ClearLastError();
        if TryRunTreeQty(Lines) then
            Note('error', 'none')
        else
            Note('error', GetLastErrorText());
        Note('counts', Format(Lines.ValidationErrorCount()) + '/' + Format(Lines.Qty.ValidationErrorCount()) + ':' + Log.Take());
        if Lines.ValidationErrorCount() > 0 then
            Note('verror', Lines.GetValidationError(1));
        if Lines.Qty.ValidationErrorCount() > 0 then
            Note('cerror', Lines.Qty.GetValidationError(1));
        Note('shown', Lines.Name.Value() + '/' + Lines.Qty.Value());
        Lines.Close();
        Note('close', Log.Take());
        Note('stored', StoredRows());
    end;

    [TryFunction]
    local procedure TryRunTreeQty(var Lines: TestPage "LT RVR Tree")
    begin
        Lines.Qty.SetValue('X');
    end;

    [Test]
    procedure Lines_SetValueQtyNotANumber_ValidationError()
    begin
        Initialize();
        RunLinesError();
        Expect('open', 'P.AGR(A);P.AGR(B);P.AGR(C);P.AGR(A);');
        Expect('error', 'Validation error for Field: Qty,  Message = ''Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.''');
        Expect('counts', '1/1:');
        Expect('verror', 'Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.');
        Expect('cerror', 'Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.');
        Expect('shown', 'C/3.25');
        Expect('close', '');
        Expect('stored', 'A/,B/,C/,');
    end;

    [Test]
    procedure Tree_SetValueQtyNotANumber_ValidationError()
    begin
        Initialize();
        RunTreeError();
        Expect('open', 'P.AGR(A);P.AGR(B);P.AGR(C);P.AGR(A);');
        Expect('error', 'Validation error for Field: Qty,  Message = ''Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.''');
        Expect('counts', '1/1:');
        Expect('verror', 'Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.');
        Expect('cerror', 'Your entry of ''X'' is not an acceptable value for ''Qty''. ''X'' is not a part of a valid decimal expression.');
        Expect('shown', 'B/2.25');
        Expect('close', '');
        Expect('stored', 'A/,B/,C/,');
    end;
}
