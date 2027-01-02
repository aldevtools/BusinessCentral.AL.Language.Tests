// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (FFM Ops *)
// local object: the CalcFormula definitions and their OnValidate triggers are what the tests measure.
// Area: FlowField and FlowFilter matrix, operations. Every CalcFormula kind (sum, -sum, average, min, max, count, -count, exist, lookup of a Text
//   and of a Decimal field, -lookup) crossed with: Validate with a value and without (with and without an OnValidate trigger, the value and the
//   trigger log afterwards, whether a later CalcFields overwrites it), assignment then CalcFields, SetAutoCalcFields (Get, Find, FindSet and Next),
//   SetRange and SetFilter on the FlowField (the rows found and Count), SetCurrentKey with the FlowField (the row order).
//   CalcSums on a FlowField does not compile (tests/must-not-compile/cases, AL0827).
//   Loops that change the looked up rows while they read in the order of a lookup and a -lookup of a Decimal: the row Next reads, with and without
//   CalcFields. Not covered: a Commit in the loop without an asserterror after it, a temporary header table, RecordRef, other FlowField kinds.
// Nearby: TestCalcFormulaValidationTests.Codeunit.al, TestSetAutoCalcFieldsOnGet.Codeunit.al, record/keys-sorting/PwFlowFieldKeyRule.al
// Probe: values recorded on BC; the corpus CI matrix checks the other versions.

table 64501 "FFM Ops Detail"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Owner; Code[10]) { }
        field(3; Amt; Decimal) { }
        field(4; Name; Text[30]) { }
        field(5; Day; Date) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 64502 "FFM Ops Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; DateF; Date) { FieldClass = FlowFilter; }
        field(100; SumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("FFM Ops Detail".Amt where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('SumF', Format(SumF));
            end;
        }
        field(101; NSumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = -sum("FFM Ops Detail".Amt where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('NSumF', Format(NSumF));
            end;
        }
        field(102; AvgF; Decimal) { FieldClass = FlowField; CalcFormula = average("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(103; MinF; Decimal) { FieldClass = FlowField; CalcFormula = min("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(104; MaxF; Decimal) { FieldClass = FlowField; CalcFormula = max("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(105; CntF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FFM Ops Detail" where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('CntF', Format(CntF));
            end;
        }
        field(106; NCntF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = -count("FFM Ops Detail" where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('NCntF', Format(NCntF));
            end;
        }
        field(107; ExF; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("FFM Ops Detail" where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('ExF', Format(ExF));
            end;
        }
        field(108; LkF; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("FFM Ops Detail".Name where(Owner = field(Code)));

            trigger OnValidate()
            var
                Log: Codeunit "FFM Ops Log";
            begin
                Log.Add('LkF', Format(LkF));
            end;
        }
        field(109; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
        field(110; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("FFM Ops Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 64500 "FFM Ops Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(Name: Text; Value: Text)
    begin
        Text += Name + '=' + Value + ';';
    end;

    procedure Get(): Text
    var
        Result: Text;
    begin
        Result := Text;
        Text := '';
        exit(Result);
    end;
}

codeunit 64503 "FFM Ops Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "FFM Ops Log";

    // Not a TryFunction: Validate of a Sum FlowField writes, and a write inside a TryFunction ends the test (INSERT is refused there, and that error is not caught).
    local procedure TryValidateSumF(var H: Record "FFM Ops Header"): Boolean
    begin
        H.Validate(SumF, 5.5);
        exit(true);
    end;

    // Not a TryFunction: Validate of a Sum FlowField writes, and a write inside a TryFunction ends the test (INSERT is refused there, and that error is not caught).
    local procedure TryValidateNoValueSumF(var H: Record "FFM Ops Header"): Boolean
    begin
        H.Validate(SumF);
        exit(true);
    end;

    // Not a TryFunction: Validate of a Sum FlowField writes, and a write inside a TryFunction ends the test (INSERT is refused there, and that error is not caught).
    local procedure TryValidateNSumF(var H: Record "FFM Ops Header"): Boolean
    begin
        H.Validate(NSumF, 5.5);
        exit(true);
    end;

    // Not a TryFunction: Validate of a Sum FlowField writes, and a write inside a TryFunction ends the test (INSERT is refused there, and that error is not caught).
    local procedure TryValidateNoValueNSumF(var H: Record "FFM Ops Header"): Boolean
    begin
        H.Validate(NSumF);
        exit(true);
    end;

    [TryFunction]
    local procedure TryValidateAvgF(var H: Record "FFM Ops Header")
    begin
        H.Validate(AvgF, 5.5);
    end;

    [TryFunction]
    local procedure TryValidateNoValueAvgF(var H: Record "FFM Ops Header")
    begin
        H.Validate(AvgF);
    end;

    [TryFunction]
    local procedure TryValidateMinF(var H: Record "FFM Ops Header")
    begin
        H.Validate(MinF, 5.5);
    end;

    [TryFunction]
    local procedure TryValidateNoValueMinF(var H: Record "FFM Ops Header")
    begin
        H.Validate(MinF);
    end;

    [TryFunction]
    local procedure TryValidateMaxF(var H: Record "FFM Ops Header")
    begin
        H.Validate(MaxF, 5.5);
    end;

    [TryFunction]
    local procedure TryValidateNoValueMaxF(var H: Record "FFM Ops Header")
    begin
        H.Validate(MaxF);
    end;

    [TryFunction]
    local procedure TryValidateCntF(var H: Record "FFM Ops Header")
    begin
        H.Validate(CntF, 7);
    end;

    [TryFunction]
    local procedure TryValidateNoValueCntF(var H: Record "FFM Ops Header")
    begin
        H.Validate(CntF);
    end;

    [TryFunction]
    local procedure TryValidateExF(var H: Record "FFM Ops Header")
    begin
        H.Validate(ExF, true);
    end;

    [TryFunction]
    local procedure TryValidateNoValueExF(var H: Record "FFM Ops Header")
    begin
        H.Validate(ExF);
    end;

    [TryFunction]
    local procedure TryValidateLkF(var H: Record "FFM Ops Header")
    begin
        H.Validate(LkF, 'zz');
    end;

    [TryFunction]
    local procedure TryValidateNoValueLkF(var H: Record "FFM Ops Header")
    begin
        H.Validate(LkF);
    end;

    [TryFunction]
    local procedure TryValidateLkDecF(var H: Record "FFM Ops Header")
    begin
        H.Validate(LkDecF, 5.5);
    end;

    [TryFunction]
    local procedure TryValidateNoValueLkDecF(var H: Record "FFM Ops Header")
    begin
        H.Validate(LkDecF);
    end;

    [TryFunction]
    local procedure TryValidateNLkDecF(var H: Record "FFM Ops Header")
    begin
        H.Validate(NLkDecF, 5.5);
    end;

    [TryFunction]
    local procedure TryValidateNoValueNLkDecF(var H: Record "FFM Ops Header")
    begin
        H.Validate(NLkDecF);
    end;

    [TryFunction]
    local procedure TryCalc_SumF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(SumF);
    end;

    [TryFunction]
    local procedure TryCalc_NSumF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(NSumF);
    end;

    [TryFunction]
    local procedure TryCalc_AvgF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(AvgF);
    end;

    [TryFunction]
    local procedure TryCalc_MinF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(MinF);
    end;

    [TryFunction]
    local procedure TryCalc_MaxF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(MaxF);
    end;

    [TryFunction]
    local procedure TryCalc_CntF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(CntF);
    end;

    [TryFunction]
    local procedure TryCalc_ExF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(ExF);
    end;

    [TryFunction]
    local procedure TryCalc_LkF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(LkF);
    end;

    [TryFunction]
    local procedure TryCalc_LkDecF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(LkDecF);
    end;

    [TryFunction]
    local procedure TryCalc_NLkDecF(var H: Record "FFM Ops Header")
    begin
        H.CalcFields(NLkDecF);
    end;

    [Test]
    procedure FlowFieldValidate_ValueAndTrigger_Group1()
    // CLAIM: Validate on SumF, NSumF, AvgF with a value, with none, and plain assignment: the result, the OnValidate log and what CalcFields does afterwards.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Get('H1');
        if not TryCalc_SumF(H) then
            Observer.ObserveError('SumF.calc1');
        Observer.Observe('SumF.calc', Format(H.SumF));
        Log.Get();
        if TryValidateSumF(H) then
            Observer.Observe('SumF.validate', 'ok')
        else
            Observer.Observe('SumF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('SumF.value', Format(H.SumF));
        Observer.Observe('SumF.log', Log.Get());
        if not TryCalc_SumF(H) then
            Observer.ObserveError('SumF.calc2');
        Observer.Observe('SumF.recalc', Format(H.SumF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueSumF(H) then
            Observer.Observe('SumF.validate1', 'ok')
        else
            Observer.Observe('SumF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('SumF.log1', Log.Get());
        H.SumF := 5.5;
        Observer.Observe('SumF.assigned', Format(H.SumF));
        if not TryCalc_SumF(H) then
            Observer.ObserveError('SumF.calc3');
        Observer.Observe('SumF.assigned.recalc', Format(H.SumF));
        H.Get('H1');
        if not TryCalc_NSumF(H) then
            Observer.ObserveError('NSumF.calc4');
        Observer.Observe('NSumF.calc', Format(H.NSumF));
        Log.Get();
        if TryValidateNSumF(H) then
            Observer.Observe('NSumF.validate', 'ok')
        else
            Observer.Observe('NSumF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('NSumF.value', Format(H.NSumF));
        Observer.Observe('NSumF.log', Log.Get());
        if not TryCalc_NSumF(H) then
            Observer.ObserveError('NSumF.calc5');
        Observer.Observe('NSumF.recalc', Format(H.NSumF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueNSumF(H) then
            Observer.Observe('NSumF.validate1', 'ok')
        else
            Observer.Observe('NSumF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('NSumF.log1', Log.Get());
        H.NSumF := 5.5;
        Observer.Observe('NSumF.assigned', Format(H.NSumF));
        if not TryCalc_NSumF(H) then
            Observer.ObserveError('NSumF.calc6');
        Observer.Observe('NSumF.assigned.recalc', Format(H.NSumF));
        H.Get('H1');
        if not TryCalc_AvgF(H) then
            Observer.ObserveError('AvgF.calc7');
        Observer.Observe('AvgF.calc', Format(H.AvgF));
        Log.Get();
        if TryValidateAvgF(H) then
            Observer.Observe('AvgF.validate', 'ok')
        else
            Observer.Observe('AvgF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('AvgF.value', Format(H.AvgF));
        Observer.Observe('AvgF.log', Log.Get());
        if not TryCalc_AvgF(H) then
            Observer.ObserveError('AvgF.calc8');
        Observer.Observe('AvgF.recalc', Format(H.AvgF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueAvgF(H) then
            Observer.Observe('AvgF.validate1', 'ok')
        else
            Observer.Observe('AvgF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('AvgF.log1', Log.Get());
        H.AvgF := 5.5;
        Observer.Observe('AvgF.assigned', Format(H.AvgF));
        if not TryCalc_AvgF(H) then
            Observer.ObserveError('AvgF.calc9');
        Observer.Observe('AvgF.assigned.recalc', Format(H.AvgF));
        Observer.Expect('SumF.calc', '150.75');
        Observer.Expect('SumF.validate', 'ok');
        Observer.Expect('SumF.value', '5.5');
        Observer.Expect('SumF.log', 'SumF=5.5;');
        Observer.Expect('SumF.recalc', '5.5');
        Observer.Expect('SumF.validate1', 'ok');
        Observer.Expect('SumF.log1', 'SumF=0;');
        Observer.Expect('SumF.assigned', '5.5');
        Observer.Expect('SumF.assigned.recalc', '0');
        Observer.Expect('NSumF.calc', '0');
        Observer.Expect('NSumF.validate', 'ok');
        Observer.Expect('NSumF.value', '5.5');
        Observer.Expect('NSumF.log', 'NSumF=5.5;');
        Observer.Expect('NSumF.recalc', '5.5');
        Observer.Expect('NSumF.validate1', 'ok');
        Observer.Expect('NSumF.log1', 'NSumF=0;');
        Observer.Expect('NSumF.assigned', '5.5');
        Observer.Expect('NSumF.assigned.recalc', '0');
        Observer.Expect('AvgF.calc', '0');
        Observer.Expect('AvgF.validate', 'error: The Calculation formula for the AvgF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('AvgF.value', '0');
        Observer.Expect('AvgF.log', '');
        Observer.Expect('AvgF.recalc', '0');
        Observer.Expect('AvgF.validate1', 'error: The Calculation formula for the AvgF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('AvgF.log1', '');
        Observer.Expect('AvgF.assigned', '5.5');
        Observer.Expect('AvgF.assigned.recalc', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldValidate_ValueAndTrigger_Group2()
    // CLAIM: Validate on MinF, MaxF, CntF with a value, with none, and plain assignment: the result, the OnValidate log and what CalcFields does afterwards.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Get('H1');
        if not TryCalc_MinF(H) then
            Observer.ObserveError('MinF.calc10');
        Observer.Observe('MinF.calc', Format(H.MinF));
        Log.Get();
        if TryValidateMinF(H) then
            Observer.Observe('MinF.validate', 'ok')
        else
            Observer.Observe('MinF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('MinF.value', Format(H.MinF));
        Observer.Observe('MinF.log', Log.Get());
        if not TryCalc_MinF(H) then
            Observer.ObserveError('MinF.calc11');
        Observer.Observe('MinF.recalc', Format(H.MinF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueMinF(H) then
            Observer.Observe('MinF.validate1', 'ok')
        else
            Observer.Observe('MinF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('MinF.log1', Log.Get());
        H.MinF := 5.5;
        Observer.Observe('MinF.assigned', Format(H.MinF));
        if not TryCalc_MinF(H) then
            Observer.ObserveError('MinF.calc12');
        Observer.Observe('MinF.assigned.recalc', Format(H.MinF));
        H.Get('H1');
        if not TryCalc_MaxF(H) then
            Observer.ObserveError('MaxF.calc13');
        Observer.Observe('MaxF.calc', Format(H.MaxF));
        Log.Get();
        if TryValidateMaxF(H) then
            Observer.Observe('MaxF.validate', 'ok')
        else
            Observer.Observe('MaxF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('MaxF.value', Format(H.MaxF));
        Observer.Observe('MaxF.log', Log.Get());
        if not TryCalc_MaxF(H) then
            Observer.ObserveError('MaxF.calc14');
        Observer.Observe('MaxF.recalc', Format(H.MaxF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueMaxF(H) then
            Observer.Observe('MaxF.validate1', 'ok')
        else
            Observer.Observe('MaxF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('MaxF.log1', Log.Get());
        H.MaxF := 5.5;
        Observer.Observe('MaxF.assigned', Format(H.MaxF));
        if not TryCalc_MaxF(H) then
            Observer.ObserveError('MaxF.calc15');
        Observer.Observe('MaxF.assigned.recalc', Format(H.MaxF));
        H.Get('H1');
        if not TryCalc_CntF(H) then
            Observer.ObserveError('CntF.calc16');
        Observer.Observe('CntF.calc', Format(H.CntF));
        Log.Get();
        if TryValidateCntF(H) then
            Observer.Observe('CntF.validate', 'ok')
        else
            Observer.Observe('CntF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('CntF.value', Format(H.CntF));
        Observer.Observe('CntF.log', Log.Get());
        if not TryCalc_CntF(H) then
            Observer.ObserveError('CntF.calc17');
        Observer.Observe('CntF.recalc', Format(H.CntF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueCntF(H) then
            Observer.Observe('CntF.validate1', 'ok')
        else
            Observer.Observe('CntF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('CntF.log1', Log.Get());
        H.CntF := 7;
        Observer.Observe('CntF.assigned', Format(H.CntF));
        if not TryCalc_CntF(H) then
            Observer.ObserveError('CntF.calc18');
        Observer.Observe('CntF.assigned.recalc', Format(H.CntF));
        Observer.Expect('MinF.calc', '10.5');
        Observer.Expect('MinF.validate', 'error: The Calculation formula for the MinF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('MinF.value', '10.5');
        Observer.Expect('MinF.log', '');
        Observer.Expect('MinF.recalc', '10.5');
        Observer.Expect('MinF.validate1', 'error: The Calculation formula for the MinF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('MinF.log1', '');
        Observer.Expect('MinF.assigned', '5.5');
        Observer.Expect('MinF.assigned.recalc', '10.5');
        Observer.Expect('MaxF.calc', '80');
        Observer.Expect('MaxF.validate', 'error: The Calculation formula for the MaxF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('MaxF.value', '80');
        Observer.Expect('MaxF.log', '');
        Observer.Expect('MaxF.recalc', '80');
        Observer.Expect('MaxF.validate1', 'error: The Calculation formula for the MaxF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('MaxF.log1', '');
        Observer.Expect('MaxF.assigned', '5.5');
        Observer.Expect('MaxF.assigned.recalc', '80');
        Observer.Expect('CntF.calc', '4');
        Observer.Expect('CntF.validate', 'error: The type of the CntF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('CntF.value', '4');
        Observer.Expect('CntF.log', 'CntF=7;');
        Observer.Expect('CntF.recalc', '4');
        Observer.Expect('CntF.validate1', 'error: The type of the CntF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('CntF.log1', 'CntF=0;');
        Observer.Expect('CntF.assigned', '7');
        Observer.Expect('CntF.assigned.recalc', '4');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldValidate_ValueAndTrigger_Group3()
    // CLAIM: Validate on ExF, LkF with a value, with none, and plain assignment: the result, the OnValidate log and what CalcFields does afterwards.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Get('H1');
        H.Get('H1');
        if not TryCalc_ExF(H) then
            Observer.ObserveError('ExF.calc19');
        Observer.Observe('ExF.calc', Format(H.ExF));
        Log.Get();
        if TryValidateExF(H) then
            Observer.Observe('ExF.validate', 'ok')
        else
            Observer.Observe('ExF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('ExF.value', Format(H.ExF));
        Observer.Observe('ExF.log', Log.Get());
        if not TryCalc_ExF(H) then
            Observer.ObserveError('ExF.calc20');
        Observer.Observe('ExF.recalc', Format(H.ExF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueExF(H) then
            Observer.Observe('ExF.validate1', 'ok')
        else
            Observer.Observe('ExF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('ExF.log1', Log.Get());
        H.ExF := true;
        Observer.Observe('ExF.assigned', Format(H.ExF));
        if not TryCalc_ExF(H) then
            Observer.ObserveError('ExF.calc21');
        Observer.Observe('ExF.assigned.recalc', Format(H.ExF));
        H.Get('H1');
        if not TryCalc_LkF(H) then
            Observer.ObserveError('LkF.calc22');
        Observer.Observe('LkF.calc', Format(H.LkF));
        Log.Get();
        if TryValidateLkF(H) then
            Observer.Observe('LkF.validate', 'ok')
        else
            Observer.Observe('LkF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('LkF.value', Format(H.LkF));
        Observer.Observe('LkF.log', Log.Get());
        if not TryCalc_LkF(H) then
            Observer.ObserveError('LkF.calc23');
        Observer.Observe('LkF.recalc', Format(H.LkF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueLkF(H) then
            Observer.Observe('LkF.validate1', 'ok')
        else
            Observer.Observe('LkF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('LkF.log1', Log.Get());
        H.LkF := 'zz';
        Observer.Observe('LkF.assigned', Format(H.LkF));
        if not TryCalc_LkF(H) then
            Observer.ObserveError('LkF.calc24');
        Observer.Observe('LkF.assigned.recalc', Format(H.LkF));
        Observer.Expect('ExF.calc', 'Yes');
        Observer.Expect('ExF.validate', 'error: The type of the ExF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('ExF.value', 'Yes');
        Observer.Expect('ExF.log', 'ExF=Yes;');
        Observer.Expect('ExF.recalc', 'Yes');
        Observer.Expect('ExF.validate1', 'error: The type of the ExF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('ExF.log1', 'ExF=No;');
        Observer.Expect('ExF.assigned', 'Yes');
        Observer.Expect('ExF.assigned.recalc', 'Yes');
        Observer.Expect('LkF.calc', 'alpha');
        Observer.Expect('LkF.validate', 'error: The type of the LkF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('LkF.value', 'alpha');
        Observer.Expect('LkF.log', 'LkF=zz;');
        Observer.Expect('LkF.recalc', 'alpha');
        Observer.Expect('LkF.validate1', 'error: The type of the LkF FlowField in the FFM Ops Header table must be Decimal.');
        Observer.Expect('LkF.log1', 'LkF=;');
        Observer.Expect('LkF.assigned', 'zz');
        Observer.Expect('LkF.assigned.recalc', 'alpha');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldValidate_ValueAndTrigger_Group4()
    // CLAIM: Validate on LkDecF, NLkDecF with a value, with none, and plain assignment: the result, the OnValidate log and what CalcFields does afterwards.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Get('H1');
        if not TryCalc_LkDecF(H) then
            Observer.ObserveError('LkDecF.calc25');
        Observer.Observe('LkDecF.calc', Format(H.LkDecF));
        Log.Get();
        if TryValidateLkDecF(H) then
            Observer.Observe('LkDecF.validate', 'ok')
        else
            Observer.Observe('LkDecF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('LkDecF.value', Format(H.LkDecF));
        Observer.Observe('LkDecF.log', Log.Get());
        if not TryCalc_LkDecF(H) then
            Observer.ObserveError('LkDecF.calc26');
        Observer.Observe('LkDecF.recalc', Format(H.LkDecF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueLkDecF(H) then
            Observer.Observe('LkDecF.validate1', 'ok')
        else
            Observer.Observe('LkDecF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('LkDecF.log1', Log.Get());
        H.LkDecF := 5.5;
        Observer.Observe('LkDecF.assigned', Format(H.LkDecF));
        if not TryCalc_LkDecF(H) then
            Observer.ObserveError('LkDecF.calc27');
        Observer.Observe('LkDecF.assigned.recalc', Format(H.LkDecF));
        H.Get('H1');
        if not TryCalc_NLkDecF(H) then
            Observer.ObserveError('NLkDecF.calc28');
        Observer.Observe('NLkDecF.calc', Format(H.NLkDecF));
        Log.Get();
        if TryValidateNLkDecF(H) then
            Observer.Observe('NLkDecF.validate', 'ok')
        else
            Observer.Observe('NLkDecF.validate', 'error: ' + GetLastErrorText());
        Observer.Observe('NLkDecF.value', Format(H.NLkDecF));
        Observer.Observe('NLkDecF.log', Log.Get());
        if not TryCalc_NLkDecF(H) then
            Observer.ObserveError('NLkDecF.calc29');
        Observer.Observe('NLkDecF.recalc', Format(H.NLkDecF));
        H.Get('H1');
        Log.Get();
        if TryValidateNoValueNLkDecF(H) then
            Observer.Observe('NLkDecF.validate1', 'ok')
        else
            Observer.Observe('NLkDecF.validate1', 'error: ' + GetLastErrorText());
        Observer.Observe('NLkDecF.log1', Log.Get());
        H.NLkDecF := 5.5;
        Observer.Observe('NLkDecF.assigned', Format(H.NLkDecF));
        if not TryCalc_NLkDecF(H) then
            Observer.ObserveError('NLkDecF.calc30');
        Observer.Observe('NLkDecF.assigned.recalc', Format(H.NLkDecF));
        Observer.Expect('LkDecF.calc', '10.5');
        Observer.Expect('LkDecF.validate', 'error: The Calculation formula for the LkDecF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('LkDecF.value', '10.5');
        Observer.Expect('LkDecF.log', '');
        Observer.Expect('LkDecF.recalc', '10.5');
        Observer.Expect('LkDecF.validate1', 'error: The Calculation formula for the LkDecF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('LkDecF.log1', '');
        Observer.Expect('LkDecF.assigned', '5.5');
        Observer.Expect('LkDecF.assigned.recalc', '10.5');
        Observer.Expect('NLkDecF.calc', '10.5');
        Observer.Expect('NLkDecF.validate', 'error: The Calculation formula for the NLkDecF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('NLkDecF.value', '10.5');
        Observer.Expect('NLkDecF.log', '');
        Observer.Expect('NLkDecF.recalc', '10.5');
        Observer.Expect('NLkDecF.validate1', 'error: The Calculation formula for the NLkDecF FlowField in the FFM Ops Header table must start with ''Sum(...''.');
        Observer.Expect('NLkDecF.log1', '');
        Observer.Expect('NLkDecF.assigned', '5.5');
        Observer.Expect('NLkDecF.assigned.recalc', '10.5');
        Observer.Verify();
    end;

    [Test]
    procedure SetAutoCalcFields_EveryKind_GetFindSetNext()
    // CLAIM: SetAutoCalcFields over every CalcFormula kind: values after Get, FindFirst, FindSet and Next, with and without a FlowFilter, and after a reset.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.SetAutoCalcFields(SumF, NSumF, CntF, ExF, LkF);
        H.Get('H1');
        Observer.Observe('get', Format(H.SumF) + '|' + Format(H.NSumF) + '|' + Format(H.CntF) + '|' + Format(H.ExF) + '|' + H.LkF);
        H.Get('H3');
        Observer.Observe('get.empty', Format(H.SumF) + '|' + Format(H.NSumF) + '|' + Format(H.CntF) + '|' + Format(H.ExF) + '|' + H.LkF);
        H.FindFirst();
        Observer.Observe('findfirst', H.Code + ':' + Format(H.SumF) + '|' + Format(H.CntF) + '|' + Format(H.ExF) + '|' + H.LkF);
        H.FindSet();
        repeat
            Observer.Observe('findset.' + H.Code, Format(H.SumF) + '|' + Format(H.NSumF) + '|' + Format(H.CntF) + '|' + Format(H.ExF) + '|' + H.LkF);
        until H.Next() = 0;
        H.SetRange(DateF, 20260201D, 20260430D);
        H.Get('H1');
        Observer.Observe('get.dateF', Format(H.SumF) + '|' + Format(H.CntF));
        H.SetAutoCalcFields();
        H.Get('H1');
        Observer.Observe('get.reset', Format(H.SumF) + '|' + Format(H.CntF));
        H.SetAutoCalcFields(AvgF, MinF, MaxF, LkDecF, NLkDecF);
        H.Get('H2');
        Observer.Observe('get.more', Format(H.AvgF) + '|' + Format(H.MinF) + '|' + Format(H.MaxF) + '|' + Format(H.LkDecF) + '|' + Format(H.NLkDecF));
        Observer.Expect('get', '150.75|-150.75|4|Yes|alpha');
        Observer.Expect('get.empty', '0|0|0|No|');
        Observer.Expect('findfirst', 'H1:150.75|4|Yes|alpha');
        Observer.Expect('findset.H1', '150.75|-150.75|4|Yes|alpha');
        Observer.Expect('findset.H2', '21|-21|2|Yes|echo');
        Observer.Expect('findset.H3', '0|0|0|No|');
        Observer.Expect('get.dateF', '150.75|4');
        Observer.Expect('get.reset', '0|0');
        Observer.Expect('get.more', '10.5|7|14|7|7');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_SetRangeSetFilter_Group1()
    // CLAIM: SetRange and SetFilter on SumF, NSumF, AvgF, MinF: the headers found, Count and GetFilter.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Reset();
        H.SetFilter(SumF, '>100');
        Observer.Observe('SumF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(SumF));
        H.Reset();
        H.SetRange(SumF, 5.5);
        Observer.Observe('SumF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(SumF, 0);
        Observer.Observe('SumF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(NSumF, '<-100');
        Observer.Observe('NSumF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(NSumF));
        H.Reset();
        H.SetRange(NSumF, 5.5);
        Observer.Observe('NSumF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(NSumF, 0);
        Observer.Observe('NSumF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(AvgF, '>30');
        Observer.Observe('AvgF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(AvgF));
        H.Reset();
        H.SetRange(AvgF, 5.5);
        Observer.Observe('AvgF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(AvgF, 0);
        Observer.Observe('AvgF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(MinF, '<=10.5');
        Observer.Observe('MinF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(MinF));
        H.Reset();
        H.SetRange(MinF, 5.5);
        Observer.Observe('MinF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(MinF, 0);
        Observer.Observe('MinF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        Observer.Expect('SumF.setfilter', '1:H1,:>100');
        Observer.Expect('SumF.setrange.value', '0:');
        Observer.Expect('SumF.setrange.zero', '1:H3,');
        Observer.Expect('NSumF.setfilter', '1:H1,:<-100');
        Observer.Expect('NSumF.setrange.value', '0:');
        Observer.Expect('NSumF.setrange.zero', '1:H3,');
        Observer.Expect('AvgF.setfilter', '1:H1,:>30');
        Observer.Expect('AvgF.setrange.value', '0:');
        Observer.Expect('AvgF.setrange.zero', '1:H3,');
        Observer.Expect('MinF.setfilter', '3:H1,H2,H3,:<=10.5');
        Observer.Expect('MinF.setrange.value', '0:');
        Observer.Expect('MinF.setrange.zero', '1:H3,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_SetRangeSetFilter_Group2()
    // CLAIM: SetRange and SetFilter on MaxF, CntF, NCntF, ExF: the headers found, Count and GetFilter.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Reset();
        H.SetFilter(MaxF, '>=80');
        Observer.Observe('MaxF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(MaxF));
        H.Reset();
        H.SetRange(MaxF, 5.5);
        Observer.Observe('MaxF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(MaxF, 0);
        Observer.Observe('MaxF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(CntF, '>2');
        Observer.Observe('CntF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(CntF));
        H.Reset();
        H.SetRange(CntF, 7);
        Observer.Observe('CntF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(CntF, 0);
        Observer.Observe('CntF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(NCntF, '<-2');
        Observer.Observe('NCntF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(NCntF));
        H.Reset();
        H.SetRange(NCntF, 7);
        Observer.Observe('NCntF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(NCntF, 0);
        Observer.Observe('NCntF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(ExF, true);
        Observer.Observe('ExF.setrange.true', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(ExF, false);
        Observer.Observe('ExF.setrange.false', Format(H.Count()) + ':' + Rows(H));
        Observer.Expect('MaxF.setfilter', '1:H1,:>=80');
        Observer.Expect('MaxF.setrange.value', '0:');
        Observer.Expect('MaxF.setrange.zero', '1:H3,');
        Observer.Expect('CntF.setfilter', '1:H1,:>2');
        Observer.Expect('CntF.setrange.value', '0:');
        Observer.Expect('CntF.setrange.zero', '1:H3,');
        Observer.Expect('NCntF.setfilter', '1:H1,:<-2');
        Observer.Expect('NCntF.setrange.value', '0:');
        Observer.Expect('NCntF.setrange.zero', '1:H3,');
        Observer.Expect('ExF.setrange.true', '2:H1,H2,');
        Observer.Expect('ExF.setrange.false', '1:H3,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldFilter_SetRangeSetFilter_Group3()
    // CLAIM: SetRange and SetFilter on LkF, LkDecF, NLkDecF: the headers found, Count and GetFilter.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Reset();
        H.SetFilter(LkF, 'a*');
        Observer.Observe('LkF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(LkF));
        H.Reset();
        H.SetRange(LkF, 'zz');
        Observer.Observe('LkF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(LkF, '');
        Observer.Observe('LkF.setrange.empty', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(LkDecF, '>10');
        Observer.Observe('LkDecF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(LkDecF));
        H.Reset();
        H.SetRange(LkDecF, 5.5);
        Observer.Observe('LkDecF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(LkDecF, 0);
        Observer.Observe('LkDecF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetFilter(NLkDecF, '<-10');
        Observer.Observe('NLkDecF.setfilter', Format(H.Count()) + ':' + Rows(H) + ':' + H.GetFilter(NLkDecF));
        H.Reset();
        H.SetRange(NLkDecF, 5.5);
        Observer.Observe('NLkDecF.setrange.value', Format(H.Count()) + ':' + Rows(H));
        H.Reset();
        H.SetRange(NLkDecF, 0);
        Observer.Observe('NLkDecF.setrange.zero', Format(H.Count()) + ':' + Rows(H));
        Observer.Expect('LkF.setfilter', '1:H1,:a*');
        Observer.Expect('LkF.setrange.value', '0:');
        Observer.Expect('LkF.setrange.empty', '1:H3,');
        Observer.Expect('LkDecF.setfilter', '1:H1,:>10');
        Observer.Expect('LkDecF.setrange.value', '0:');
        Observer.Expect('LkDecF.setrange.zero', '1:H3,');
        Observer.Expect('NLkDecF.setfilter', '1:H1,:<-10');
        Observer.Expect('NLkDecF.setrange.value', '0:');
        Observer.Expect('NLkDecF.setrange.zero', '1:H3,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_SetCurrentKeyFlowField_RowOrder()
    // CLAIM: SetCurrentKey on a FlowField of every CalcFormula kind: the CurrentKey and the row order read afterwards.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Rank := 0;
        H.Reset();
        H.SetCurrentKey(SumF);
        Observer.Observe('SumF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(NSumF);
        Observer.Observe('NSumF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(AvgF);
        Observer.Observe('AvgF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(MinF);
        Observer.Observe('MinF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(MaxF);
        Observer.Observe('MaxF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(CntF);
        Observer.Observe('CntF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(NCntF);
        Observer.Observe('NCntF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(ExF);
        Observer.Observe('ExF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(LkF);
        Observer.Observe('LkF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(LkDecF);
        Observer.Observe('LkDecF.key', H.CurrentKey() + ':' + Rows(H));
        H.Reset();
        H.SetCurrentKey(NLkDecF);
        Observer.Observe('NLkDecF.key', H.CurrentKey() + ':' + Rows(H));
        Observer.Expect('SumF.key', 'SumF:H3,H2,H1,');
        Observer.Expect('NSumF.key', 'NSumF:H1,H2,H3,');
        Observer.Expect('AvgF.key', 'AvgF:H3,H2,H1,');
        Observer.Expect('MinF.key', 'MinF:H3,H2,H1,');
        Observer.Expect('MaxF.key', 'MaxF:H3,H2,H1,');
        Observer.Expect('CntF.key', 'CntF:H3,H2,H1,');
        Observer.Expect('NCntF.key', 'NCntF:H1,H2,H3,');
        Observer.Expect('ExF.key', 'ExF:H3,H1,H2,');
        Observer.Expect('LkF.key', 'LkF:H3,H1,H2,');
        Observer.Expect('LkDecF.key', 'LkDecF:H3,H2,H1,');
        Observer.Expect('NLkDecF.key', 'NLkDecF:H1,H2,H3,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_FlowFieldFirstThenStoredField_RowOrder()
    // CLAIM: SetCurrentKey with a FlowField first and a stored field second, with a filter on the stored field, ascending and descending.
    var
        H: Record "FFM Ops Header";
    begin
        Initialize();
        H.Reset();
        H.SetCurrentKey(SumF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('SumF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(SumF, Rank);
        H.Ascending(false);
        Observer.Observe('SumF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(NSumF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('NSumF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(NSumF, Rank);
        H.Ascending(false);
        Observer.Observe('NSumF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(AvgF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('AvgF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(AvgF, Rank);
        H.Ascending(false);
        Observer.Observe('AvgF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(MinF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('MinF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(MinF, Rank);
        H.Ascending(false);
        Observer.Observe('MinF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(MaxF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('MaxF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(MaxF, Rank);
        H.Ascending(false);
        Observer.Observe('MaxF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(CntF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('CntF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(CntF, Rank);
        H.Ascending(false);
        Observer.Observe('CntF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(NCntF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('NCntF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(NCntF, Rank);
        H.Ascending(false);
        Observer.Observe('NCntF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(ExF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('ExF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(ExF, Rank);
        H.Ascending(false);
        Observer.Observe('ExF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(LkF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('LkF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(LkF, Rank);
        H.Ascending(false);
        Observer.Observe('LkF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(LkDecF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('LkDecF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(LkDecF, Rank);
        H.Ascending(false);
        Observer.Observe('LkDecF.key.desc', Rows(H));
        H.Reset();
        H.SetCurrentKey(NLkDecF, Rank);
        H.SetRange(Rank, 1, 9);
        Observer.Observe('NLkDecF.key.rank', H.CurrentKey() + ':' + Rows(H));
        H.SetCurrentKey(NLkDecF, Rank);
        H.Ascending(false);
        Observer.Observe('NLkDecF.key.desc', Rows(H));
        Observer.Expect('SumF.key.rank', 'SumF,Rank:H3,H2,H1,');
        Observer.Expect('SumF.key.desc', 'H1,H2,H3,');
        Observer.Expect('NSumF.key.rank', 'NSumF,Rank:H1,H2,H3,');
        Observer.Expect('NSumF.key.desc', 'H3,H2,H1,');
        Observer.Expect('AvgF.key.rank', 'AvgF,Rank:H3,H2,H1,');
        Observer.Expect('AvgF.key.desc', 'H1,H2,H3,');
        Observer.Expect('MinF.key.rank', 'MinF,Rank:H3,H2,H1,');
        Observer.Expect('MinF.key.desc', 'H1,H2,H3,');
        Observer.Expect('MaxF.key.rank', 'MaxF,Rank:H3,H2,H1,');
        Observer.Expect('MaxF.key.desc', 'H1,H2,H3,');
        Observer.Expect('CntF.key.rank', 'CntF,Rank:H3,H2,H1,');
        Observer.Expect('CntF.key.desc', 'H1,H2,H3,');
        Observer.Expect('NCntF.key.rank', 'NCntF,Rank:H1,H2,H3,');
        Observer.Expect('NCntF.key.desc', 'H3,H2,H1,');
        Observer.Expect('ExF.key.rank', 'ExF,Rank:H3,H2,H1,');
        Observer.Expect('ExF.key.desc', 'H1,H2,H3,');
        Observer.Expect('LkF.key.rank', 'LkF,Rank:H3,H1,H2,');
        Observer.Expect('LkF.key.desc', 'H2,H1,H3,');
        Observer.Expect('LkDecF.key.rank', 'LkDecF,Rank:H3,H2,H1,');
        Observer.Expect('LkDecF.key.desc', 'H1,H2,H3,');
        Observer.Expect('NLkDecF.key.rank', 'NLkDecF,Rank:H1,H2,H3,');
        Observer.Expect('NLkDecF.key.desc', 'H3,H2,H1,');
        Observer.Verify();
    end;

    local procedure Rows(var H: Record "FFM Ops Header"): Text
    var
        Result: Text;
    begin
        if H.FindSet() then
            repeat
                Result += H.Code + ',';
            until H.Next() = 0;
        exit(Result);
    end;

    local procedure Initialize()
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        AddDetail(1, 'H1', 10.5, 'alpha', 20260110D);
        AddDetail(2, 'H1', 20, 'bravo', 20260210D);
        AddDetail(3, 'H1', 40.25, 'charlie', 20260310D);
        AddDetail(4, 'H1', 80, 'delta', 20260410D);
        AddDetail(5, 'H2', 7, 'echo', 20260110D);
        AddDetail(6, 'H2', 14, 'foxtrot', 20260510D);
        AddHeader('H1', 3);
        AddHeader('H2', 2);
        AddHeader('H3', 1);
        Log.Get();
    end;

    local procedure AddDetail(EntryNo: Integer; OwnerCode: Code[10]; Amount: Decimal; NameValue: Text[30]; Date: Date)
    var
        D: Record "FFM Ops Detail";
    begin
        D.Init();
        D."Entry No." := EntryNo;
        D.Owner := OwnerCode;
        D.Amt := Amount;
        D.Name := NameValue;
        D.Day := Date;
        D.Insert();
    end;

    local procedure AddHeader(HeaderCode: Code[10]; RankValue: Integer)
    var
        H: Record "FFM Ops Header";
    begin
        H.Init();
        H.Code := HeaderCode;
        H.Rank := RankValue;
        H.Insert();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_NothingChanges()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when nothing changes in the loop, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'none'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'none'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'none'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'none'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'none'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowMovesLater()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) moves between two unread rows, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'later'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'later'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'later'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'later'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'later'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H2,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowMovesToEnd()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) moves behind the last row, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'end'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'end'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'end'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'end'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'end'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H4,H5,H2,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H4,H5,H2,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H4,H5,H2,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H4,H5,H2,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H4,H5,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowMovesEarlier()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) moves before the first row, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'earlier'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'earlier'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'earlier'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'earlier'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'earlier'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowKeepsItsPlace()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the value of the current row (H2) changes between the same neighbors, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'keep'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'keep'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'keep'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'keep'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'keep'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowTiesWithNext()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) gets the value of the next row, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'tie'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'tie'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'tie'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'tie'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'tie'));
        Observer.Expect('lookup.Plain', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_UnreadRowMovesBefore()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when an unread row (H4) moves before the current one, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'unreadbefore'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'unreadbefore'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'unreadbefore'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'unreadbefore'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'unreadbefore'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_UnreadRowMovesNext()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when an unread row (H5) moves right behind the current one, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'unreadnext'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'unreadnext'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'unreadnext'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'unreadnext'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'unreadnext'));
        Observer.Expect('lookup.Plain', 'H1,H2,H5,H3,H4,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H5,H3,H4,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H5,H3,H4,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H5,H3,H4,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H5,H3,H4,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_ReadRowMovesLater()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when a row already read (H1) moves behind the current one, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'readlater'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'readlater'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'readlater'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'readlater'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'readlater'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H1,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H1,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H1,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H1,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H3,H1,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_NextRowMovesLater()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the next row (H3) moves further on, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'nextlater'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'nextlater'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'nextlater'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'nextlater'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'nextlater'));
        Observer.Expect('lookup.Plain', 'H1,H2,H4,H3,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H4,H3,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H4,H3,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H4,H3,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,H4,H3,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_LaterRowDeleted()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the next row (H3) is deleted, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'deletenext'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'deletenext'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'deletenext'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'deletenext'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'deletenext'));
        Observer.Expect('lookup.Plain', 'H1,H2,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowDeleted()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) is deleted, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'deletecurrent'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'deletecurrent'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'deletecurrent'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'deletecurrent'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'deletecurrent'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_RowInsertedNext()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when a row (H25) is inserted right behind the current one, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'insertnext'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'insertnext'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'insertnext'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'insertnext'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'insertnext'));
        Observer.Expect('lookup.Plain', 'H1,H2,H25,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H25,H3,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H25,H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H25,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_CurrentRowMovesLaterAndRowModified()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next loop reads when the current row (H2) moves and another variable modifies a row of the same table, without CalcFields, with CalcFields of the FlowField and, for the lookup, with SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', ChangeLoop(false, 'Plain', 'latermodify'));
        Observer.Observe('lookup.CalcFields', ChangeLoop(false, 'CalcFields', 'latermodify'));
        Observer.Observe('lookup.AutoCalc', ChangeLoop(false, 'AutoCalc', 'latermodify'));
        Observer.Observe('neglookup.Plain', ChangeLoop(true, 'Plain', 'latermodify'));
        Observer.Observe('neglookup.CalcFields', ChangeLoop(true, 'CalcFields', 'latermodify'));
        Observer.Expect('lookup.Plain', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1,H2,H4,H5,');
        Observer.Expect('lookup.AutoCalc', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_Backward_CurrentRowMoves()
    // CLAIM: in the order of a lookup FlowField, the rows a FindLast and Next(-1) loop reads when nothing changes and when the current row (H2) moves later or earlier.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Backward.none', ChangeLoop(false, 'Backward', 'none'));
        Observer.Observe('lookup.BackwardCalc.none', ChangeLoop(false, 'BackwardCalc', 'none'));
        Observer.Observe('lookup.Backward.later', ChangeLoop(false, 'Backward', 'later'));
        Observer.Observe('lookup.BackwardCalc.later', ChangeLoop(false, 'BackwardCalc', 'later'));
        Observer.Observe('lookup.Backward.earlier', ChangeLoop(false, 'Backward', 'earlier'));
        Observer.Observe('lookup.BackwardCalc.earlier', ChangeLoop(false, 'BackwardCalc', 'earlier'));
        Observer.Expect('lookup.Backward.none', 'H5,H4,H3,H2,H1,');
        Observer.Expect('lookup.BackwardCalc.none', 'H5,H4,H3,H2,H1,');
        Observer.Expect('lookup.Backward.later', 'H5,H4,H3,H2,H1,');
        Observer.Expect('lookup.BackwardCalc.later', 'H5,H4,H3,H2,H1,');
        Observer.Expect('lookup.Backward.earlier', 'H5,H4,H3,H2,H1,H2,');
        Observer.Expect('lookup.BackwardCalc.earlier', 'H5,H4,H3,H2,H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_StepOfTwo_RowMoves()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows a FindSet and Next(2) loop reads when nothing changes and when the current row (H3) moves later, to the end or earlier.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.StepOfTwo.none', ChangeLoop(false, 'StepOfTwo', 'none'));
        Observer.Observe('lookup.StepOfTwoCalc.none', ChangeLoop(false, 'StepOfTwoCalc', 'none'));
        Observer.Observe('neglookup.StepOfTwo.none', ChangeLoop(true, 'StepOfTwo', 'none'));
        Observer.Observe('neglookup.StepOfTwoCalc.none', ChangeLoop(true, 'StepOfTwoCalc', 'none'));
        Observer.Observe('lookup.StepOfTwo.later3', ChangeLoop(false, 'StepOfTwo', 'later3'));
        Observer.Observe('lookup.StepOfTwoCalc.later3', ChangeLoop(false, 'StepOfTwoCalc', 'later3'));
        Observer.Observe('neglookup.StepOfTwo.later3', ChangeLoop(true, 'StepOfTwo', 'later3'));
        Observer.Observe('neglookup.StepOfTwoCalc.later3', ChangeLoop(true, 'StepOfTwoCalc', 'later3'));
        Observer.Observe('lookup.StepOfTwo.end3', ChangeLoop(false, 'StepOfTwo', 'end3'));
        Observer.Observe('lookup.StepOfTwoCalc.end3', ChangeLoop(false, 'StepOfTwoCalc', 'end3'));
        Observer.Observe('neglookup.StepOfTwo.end3', ChangeLoop(true, 'StepOfTwo', 'end3'));
        Observer.Observe('neglookup.StepOfTwoCalc.end3', ChangeLoop(true, 'StepOfTwoCalc', 'end3'));
        Observer.Observe('lookup.StepOfTwo.earlier3', ChangeLoop(false, 'StepOfTwo', 'earlier3'));
        Observer.Observe('lookup.StepOfTwoCalc.earlier3', ChangeLoop(false, 'StepOfTwoCalc', 'earlier3'));
        Observer.Observe('neglookup.StepOfTwo.earlier3', ChangeLoop(true, 'StepOfTwo', 'earlier3'));
        Observer.Observe('neglookup.StepOfTwoCalc.earlier3', ChangeLoop(true, 'StepOfTwoCalc', 'earlier3'));
        Observer.Expect('lookup.StepOfTwo.none', 'H1,H3,H5,');
        Observer.Expect('lookup.StepOfTwoCalc.none', 'H1,H3,H5,');
        Observer.Expect('neglookup.StepOfTwo.none', 'H1,H3,H5,');
        Observer.Expect('neglookup.StepOfTwoCalc.none', 'H1,H3,H5,');
        Observer.Expect('lookup.StepOfTwo.later3', 'H1,H3,H3,H5,');
        Observer.Expect('lookup.StepOfTwoCalc.later3', 'H1,H3,H3,H5,');
        Observer.Expect('neglookup.StepOfTwo.later3', 'H1,H3,H3,H5,');
        Observer.Expect('neglookup.StepOfTwoCalc.later3', 'H1,H3,H3,H5,');
        Observer.Expect('lookup.StepOfTwo.end3', 'H1,H3,H5,H3,');
        Observer.Expect('lookup.StepOfTwoCalc.end3', 'H1,H3,H5,H3,');
        Observer.Expect('neglookup.StepOfTwo.end3', 'H1,H3,H5,H3,');
        Observer.Expect('neglookup.StepOfTwoCalc.end3', 'H1,H3,H5,H3,');
        Observer.Expect('lookup.StepOfTwo.earlier3', 'H1,H3,H5,');
        Observer.Expect('lookup.StepOfTwoCalc.earlier3', 'H1,H3,H5,');
        Observer.Expect('neglookup.StepOfTwo.earlier3', 'H1,H3,H5,');
        Observer.Expect('neglookup.StepOfTwoCalc.earlier3', 'H1,H3,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverLookup_KeyWithSecondField_CurrentRowMoves()
    // CLAIM: in the order of the FlowField and a stored field, the rows a FindSet and Next loop reads when the current row (H2) moves later or ties with the next row.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.SecondField.later', ChangeLoop(false, 'SecondField', 'later'));
        Observer.Observe('lookup.SecondFieldCalc.later', ChangeLoop(false, 'SecondFieldCalc', 'later'));
        Observer.Observe('neglookup.SecondField.later', ChangeLoop(true, 'SecondField', 'later'));
        Observer.Observe('neglookup.SecondFieldCalc.later', ChangeLoop(true, 'SecondFieldCalc', 'later'));
        Observer.Observe('lookup.SecondField.tie', ChangeLoop(false, 'SecondField', 'tie'));
        Observer.Observe('lookup.SecondFieldCalc.tie', ChangeLoop(false, 'SecondFieldCalc', 'tie'));
        Observer.Observe('neglookup.SecondField.tie', ChangeLoop(true, 'SecondField', 'tie'));
        Observer.Observe('neglookup.SecondFieldCalc.tie', ChangeLoop(true, 'SecondFieldCalc', 'tie'));
        Observer.Expect('lookup.SecondField.later', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('lookup.SecondFieldCalc.later', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.SecondField.later', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('neglookup.SecondFieldCalc.later', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('lookup.SecondField.tie', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('lookup.SecondFieldCalc.tie', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('neglookup.SecondField.tie', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('neglookup.SecondFieldCalc.tie', 'H1,H2,H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_FindFirst_RowMoves()
    // CLAIM: in the order of a lookup FlowField, the rows Next reads after FindFirst when the row found (H1) moves between H3 and H4, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindFirst', 'move1', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindFirst', 'move1', true));
        Observer.Expect('lookup.Plain', 'H1:H2,H3,H1,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1:H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_FindFirst_NothingChanges()
    // CLAIM: in the order of a lookup FlowField, the rows Next reads after FindFirst when nothing changes, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindFirst', 'none', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindFirst', 'none', true));
        Observer.Expect('lookup.Plain', 'H1:H2,H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1:H2,H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_FindSet_RowMoves()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet when the row found (H1) moves between H3 and H4, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSet', 'move1', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSet', 'move1', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSet', 'move1', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSet', 'move1', true));
        Observer.Expect('lookup.Plain', 'H1:H2,H3,H1,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H1:H2,H3,H1,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H1:H2,H3,H1,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1:H2,H3,H1,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_RowMoves()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves between H4 and H5, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'move2', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'move2', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'move2', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'move2', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_FilterSet()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and a filter that keeps every row is set, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'filter', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'filter', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'filter', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'filter', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_SelectLatestVersion()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and SelectLatestVersion is called, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'selectlatest', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'selectlatest', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'selectlatest', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'selectlatest', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_KeySetAgain()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and the same key is set again, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'keyagain', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'keyagain', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'keyagain', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'keyagain', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_OtherRowModified()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and a row of the same table is modified, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'modify', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'modify', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'modify', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'modify', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_OtherTableModified()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when only the looked up row of H5 is modified, to the same place, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'other', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'other', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'other', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'other', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_NextZero()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and Next(0) is called, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'nextzero', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'nextzero', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'nextzero', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'nextzero', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_Copy()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and Copy takes the record into another variable, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'copy', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'copy', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'copy', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'copy', true));
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_ValueAssigned()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet, and after FindSet and Next, when a value between H3 and H4 is assigned to the FlowField.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.FindSet', NextAfter(false, 'FindSet', 'assign', false));
        Observer.Observe('lookup.FindSetNext', NextAfter(false, 'FindSetNext', 'assign', false));
        Observer.Observe('neglookup.FindSet', NextAfter(true, 'FindSet', 'assign', false));
        Observer.Observe('neglookup.FindSetNext', NextAfter(true, 'FindSetNext', 'assign', false));
        Observer.Expect('lookup.FindSet', 'H1:H4,H5,');
        Observer.Expect('lookup.FindSetNext', 'H2:H4,H5,');
        Observer.Expect('neglookup.FindSet', 'H1:H4,H5,');
        Observer.Expect('neglookup.FindSetNext', 'H2:H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_WriteTakenBack()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and a row of the same table is modified, which an asserterror takes back, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'takenback', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'takenback', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'takenback', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'takenback', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_LookedUpWriteTakenBack()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and a looked up row is modified, which an asserterror takes back, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'sourcetakenback', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'sourcetakenback', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'sourcetakenback', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'sourcetakenback', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_SecondRow_RollbackAlone()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when the current row (H2) moves and an asserterror after a Commit takes back nothing, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNext', 'rollback', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNext', 'rollback', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNext', 'rollback', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNext', 'rollback', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('lookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.Plain', 'H2:H3,H4,H2,H5,');
        Observer.Expect('neglookup.CalcFields', 'H2:H3,H4,H2,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterLookupRead_DirectionTurned()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows read after FindSet, Next and Next when the current row (H3) moves between H1 and H2 and Next(-1) turns the direction.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', NextAfter(false, 'FindSetNextNext', 'turn', false));
        Observer.Observe('lookup.CalcFields', NextAfter(false, 'FindSetNextNext', 'turn', true));
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindSetNextNext', 'turn', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindSetNextNext', 'turn', true));
        Observer.Expect('lookup.Plain', 'H3:H2/H3,H4,H5,');
        Observer.Expect('lookup.CalcFields', 'H3:H2/H3,H4,H5,');
        Observer.Expect('neglookup.Plain', 'H3:H2/H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H3:H2/H3,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverNegatedLookup_AutoCalcFields_RowsChange()
    // CLAIM: the rows a FindSet and Next loop reads in the order of a -lookup FlowField that SetAutoCalcFields calculates, for every change the tests above make without it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('none', ChangeLoop(true, 'AutoCalc', 'none'));
        Observer.Observe('later', ChangeLoop(true, 'AutoCalc', 'later'));
        Observer.Observe('end', ChangeLoop(true, 'AutoCalc', 'end'));
        Observer.Observe('earlier', ChangeLoop(true, 'AutoCalc', 'earlier'));
        Observer.Observe('keep', ChangeLoop(true, 'AutoCalc', 'keep'));
        Observer.Observe('tie', ChangeLoop(true, 'AutoCalc', 'tie'));
        Observer.Observe('unreadbefore', ChangeLoop(true, 'AutoCalc', 'unreadbefore'));
        Observer.Observe('unreadnext', ChangeLoop(true, 'AutoCalc', 'unreadnext'));
        Observer.Observe('readlater', ChangeLoop(true, 'AutoCalc', 'readlater'));
        Observer.Observe('nextlater', ChangeLoop(true, 'AutoCalc', 'nextlater'));
        Observer.Observe('deletenext', ChangeLoop(true, 'AutoCalc', 'deletenext'));
        Observer.Observe('deletecurrent', ChangeLoop(true, 'AutoCalc', 'deletecurrent'));
        Observer.Observe('insertnext', ChangeLoop(true, 'AutoCalc', 'insertnext'));
        Observer.Observe('latermodify', ChangeLoop(true, 'AutoCalc', 'latermodify'));
        Observer.Expect('none', 'H1,H2,H3,H4,H5,');
        Observer.Expect('later', 'H1,H2,H3,H2,H4,H5,');
        Observer.Expect('end', 'H1,H2,H3,H4,H5,H2,');
        Observer.Expect('earlier', 'H1,H2,H3,H4,H5,');
        Observer.Expect('keep', 'H1,H2,H3,H4,H5,');
        Observer.Expect('tie', 'H1,H2,H2,H3,H4,H5,');
        Observer.Expect('unreadbefore', 'H1,H2,H3,H5,');
        Observer.Expect('unreadnext', 'H1,H2,H5,H3,H4,');
        Observer.Expect('readlater', 'H1,H2,H3,H1,H4,H5,');
        Observer.Expect('nextlater', 'H1,H2,H4,H3,H5,');
        Observer.Expect('deletenext', 'H1,H2,H4,H5,');
        Observer.Expect('deletecurrent', 'H1,H2,H3,H4,H5,');
        Observer.Expect('insertnext', 'H1,H2,H25,H3,H4,H5,');
        Observer.Expect('latermodify', 'H1,H2,H3,H2,H4,H5,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_LoopOverNegatedLookup_Backward_CurrentRowMoves()
    // CLAIM: in the order of a -lookup FlowField, the rows a FindLast and Next(-1) loop reads when nothing changes and when the current row (H2) moves later or earlier.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('neglookup.Backward.none', ChangeLoop(true, 'Backward', 'none'));
        Observer.Observe('neglookup.BackwardCalc.none', ChangeLoop(true, 'BackwardCalc', 'none'));
        Observer.Observe('neglookup.Backward.later', ChangeLoop(true, 'Backward', 'later'));
        Observer.Observe('neglookup.BackwardCalc.later', ChangeLoop(true, 'BackwardCalc', 'later'));
        Observer.Observe('neglookup.Backward.earlier', ChangeLoop(true, 'Backward', 'earlier'));
        Observer.Observe('neglookup.BackwardCalc.earlier', ChangeLoop(true, 'BackwardCalc', 'earlier'));
        Observer.Expect('neglookup.Backward.none', 'H5,H4,H3,H2,H1,');
        Observer.Expect('neglookup.BackwardCalc.none', 'H5,H5,H4,H3,H2,H1,');
        Observer.Expect('neglookup.Backward.later', 'H5,H4,H3,H2,H1,');
        Observer.Expect('neglookup.BackwardCalc.later', 'H5,H5,H4,H3,H2,H1,');
        Observer.Expect('neglookup.Backward.earlier', 'H5,H4,H3,H2,H1,H2,');
        Observer.Expect('neglookup.BackwardCalc.earlier', 'H5,H5,H4,H3,H2,H1,H2,');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterNegatedLookupRead_FindFirst_RowMoves()
    // CLAIM: in the order of a -lookup FlowField, the rows Next reads after FindFirst when the row found (H1) moves between H3 and H4, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindFirst', 'move1', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindFirst', 'move1', true));
        Observer.Expect('neglookup.Plain', 'H1:H2,H3,H1,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_NextAfterNegatedLookupRead_FindFirst_NothingChanges()
    // CLAIM: in the order of a -lookup FlowField, the rows Next reads after FindFirst when nothing changes, without and with CalcFields of the FlowField before that.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('neglookup.Plain', NextAfter(true, 'FindFirst', 'none', false));
        Observer.Observe('neglookup.CalcFields', NextAfter(true, 'FindFirst', 'none', true));
        Observer.Expect('neglookup.Plain', 'H1:H2,H3,H4,H5,');
        Observer.Expect('neglookup.CalcFields', 'H1:');
        Observer.Verify();
    end;

    local procedure ChangeLoop(Negated: Boolean; Mode: Text; Change: Text): Text
    // Reads the rows H1..H5, whose key values are -50, -40, -30, -20 and -10, and makes the change once, at H2 (at H3 in the steps of two).
    var
        H: Record "FFM Ops Header";
        Changed: Boolean;
        More: Boolean;
        ChangeAt: Code[10];
        Rows: Integer;
        Step: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        SetLoopKey(H, Negated, Mode in ['SecondField', 'SecondFieldCalc']);
        ChangeAt := 'H2';
        Step := 1;
        case Mode of
            'AutoCalc':
                if Negated then
                    H.SetAutoCalcFields(NLkDecF)
                else
                    H.SetAutoCalcFields(LkDecF);
            'Backward', 'BackwardCalc':
                Step := -1;
            'StepOfTwo', 'StepOfTwoCalc':
                begin
                    ChangeAt := 'H3';
                    Step := 2;
                end;
        end;
        if Step = -1 then
            More := H.FindLast()
        else
            More := H.FindSet();
        while More and (Rows < 9) do begin
            Rows += 1;
            Result += H.Code + ',';
            if (H.Code = ChangeAt) and not Changed then begin
                Changed := true;
                MakeChange(Negated, Change);
            end;
            if Mode in ['CalcFields', 'BackwardCalc', 'StepOfTwoCalc', 'SecondFieldCalc'] then
                CalcLoopKey(H, Negated);
            More := H.Next(Step) <> 0;
        end;
        exit(Result);
    end;

    local procedure NextAfter(Negated: Boolean; Read: Text; Change: Text; Calc: Boolean): Text
    // Reads a row, makes the change, and then reads on with Next.
    var
        G: Record "FFM Ops Header";
        H: Record "FFM Ops Header";
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        SetLoopKey(H, Negated, false);
        if Read = 'FindFirst' then
            H.FindFirst()
        else
            H.FindSet();
        if Read in ['FindSetNext', 'FindSetNextNext'] then
            H.Next();
        if Read = 'FindSetNextNext' then
            H.Next();
        Result := H.Code + ':';
        MakeChange(Negated, Change);
        if Change = 'selectlatest' then
            SelectLatestVersion();
        if Calc then
            CalcLoopKey(H, Negated);
        case Change of
            'filter':
                H.SetRange(Rank, 1);
            'keyagain':
                SetLoopKey(H, Negated, false);
            'nextzero':
                H.Next(0);
            'assign':
                if Negated then
                    H.NLkDecF := -25
                else
                    H.LkDecF := -25;
            'copy':
                begin
                    G.Copy(H);
                    while (G.Next() <> 0) and (Rows < 9) do begin
                        Rows += 1;
                        Result += G.Code + ',';
                    end;
                    exit(Result);
                end;
            'turn':
                begin
                    H.Next(-1);
                    Result += H.Code + '/';
                end;
        end;
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
    end;

    local procedure MakeChange(Negated: Boolean; Change: Text)
    var
        H: Record "FFM Ops Header";
    begin
        case Change of
            'later':
                SetKeyValue(Negated, 2, -25);
            'latermodify':
                begin
                    SetKeyValue(Negated, 2, -25);
                    H.Get('H4');
                    H.Rank := 2;
                    H.Modify();
                end;
            'end':
                SetKeyValue(Negated, 2, -5);
            'earlier':
                SetKeyValue(Negated, 2, -60);
            'keep':
                SetKeyValue(Negated, 2, -41);
            'tie':
                SetKeyValue(Negated, 2, -30);
            'unreadbefore':
                SetKeyValue(Negated, 4, -60);
            'unreadnext':
                SetKeyValue(Negated, 5, -35);
            'readlater':
                SetKeyValue(Negated, 1, -25);
            'nextlater':
                SetKeyValue(Negated, 3, -15);
            'later3':
                SetKeyValue(Negated, 3, -15);
            'end3':
                SetKeyValue(Negated, 3, -5);
            'earlier3', 'turn':
                SetKeyValue(Negated, 3, -45);
            'move1':
                SetKeyValue(Negated, 1, -25);
            'move2', 'filter', 'selectlatest', 'keyagain', 'nextzero', 'copy':
                SetKeyValue(Negated, 2, -15);
            'other':
                SetKeyValue(Negated, 5, -9);
            'modify':
                begin
                    SetKeyValue(Negated, 2, -15);
                    H.Get('H4');
                    H.Rank := 2;
                    H.Modify();
                end;
            'takenback':
                begin
                    SetKeyValue(Negated, 2, -15);
                    Commit();
                    H.Get('H4');
                    H.Rank := 2;
                    H.Modify();
                    asserterror Error('taken back');
                end;
            'sourcetakenback':
                begin
                    SetKeyValue(Negated, 2, -15);
                    Commit();
                    SetKeyValue(Negated, 5, -9);
                    asserterror Error('taken back');
                end;
            'rollback':
                begin
                    SetKeyValue(Negated, 2, -15);
                    Commit();
                    asserterror Error('nothing to take back');
                end;
            'deletenext':
                begin
                    H.Get('H3');
                    H.Delete();
                end;
            'deletecurrent':
                begin
                    H.Get('H2');
                    H.Delete();
                end;
            'insertnext':
                begin
                    AddDetail(6, 'H25', KeyAmount(Negated, -35), '', 0D);
                    AddHeader('H25', 1);
                end;
        end;
    end;

    local procedure DeleteCommittedRows()
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        Commit();
    end;

    local procedure LoopRows(Negated: Boolean)
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
        I: Integer;
    begin
        D.DeleteAll();
        H.DeleteAll();
        for I := 1 to 5 do begin
            AddDetail(I, 'H' + Format(I), KeyAmount(Negated, 10 * I - 60), '', 0D);
            AddHeader('H' + Format(I), 1);
        end;
    end;

    local procedure SetKeyValue(Negated: Boolean; EntryNo: Integer; KeyValue: Decimal)
    var
        D: Record "FFM Ops Detail";
    begin
        D.Get(EntryNo);
        D.Amt := KeyAmount(Negated, KeyValue);
        D.Modify();
    end;

    local procedure KeyAmount(Negated: Boolean; KeyValue: Decimal): Decimal
    begin
        if Negated then
            exit(-KeyValue);
        exit(KeyValue);
    end;

    local procedure SetLoopKey(var H: Record "FFM Ops Header"; Negated: Boolean; SecondField: Boolean)
    begin
        case true of
            Negated and SecondField:
                H.SetCurrentKey(NLkDecF, Rank);
            Negated:
                H.SetCurrentKey(NLkDecF);
            SecondField:
                H.SetCurrentKey(LkDecF, Rank);
            else
                H.SetCurrentKey(LkDecF);
        end;
    end;

    local procedure CalcLoopKey(var H: Record "FFM Ops Header"; Negated: Boolean)
    begin
        if Negated then
            H.CalcFields(NLkDecF)
        else
            H.CalcFields(LkDecF);
    end;
}
