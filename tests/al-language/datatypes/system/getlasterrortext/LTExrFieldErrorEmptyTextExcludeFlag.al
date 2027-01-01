// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 94750-94774
// Probe: al-runner issue 10599. Observed on BC 28.5 (Linux container).
// Facts: FieldError with an empty text, Record and FieldRef, filled and blank fields.
// BC versions: 27, 28, 29

codeunit 94772 "LT EXR Empty Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: Record.FieldError with an empty literal text answers as FieldError with no text, on a filled and a blank Text, Integer, Option and Enum field.
    [Test]
    procedure RecordFieldError_EmptyText()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(2, 3) do begin
                Ok := TryRecLit(Filled, No);
                Rec(StrSubstNo('Lit_%1_%2', No, Filled), Ok, '');
            end;
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRecLit(Filled, No);
                Rec(StrSubstNo('Lit_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Lit_2_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_3_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 5 in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_2_No', 'NCLCSRTS:TableErrorStr | FieldError for unspecified value of LT EXR Row.Name | You must specify Name in LT EXR Row Code=''''.');
        Observer.Expect('Lit_3_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 0 in LT EXR Row Code=''''.');
        Observer.Expect('Lit_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Lit_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: The same for an empty Text variable.
    [Test]
    procedure RecordFieldError_EmptyVariable()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(2, 3) do begin
                Ok := TryRecVar(Filled, No);
                Rec(StrSubstNo('Var_%1_%2', No, Filled), Ok, '');
            end;
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRecVar(Filled, No);
                Rec(StrSubstNo('Var_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Var_2_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_3_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 5 in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_2_No', 'NCLCSRTS:TableErrorStr | FieldError for unspecified value of LT EXR Row.Name | You must specify Name in LT EXR Row Code=''''.');
        Observer.Expect('Var_3_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 0 in LT EXR Row Code=''''.');
        Observer.Expect('Var_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Var_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: FieldRef.FieldError with an empty literal text answers as FieldError with no text, on a filled and a blank Text, Integer, Option and Enum field.
    [Test]
    procedure FieldRefFieldError_EmptyText()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(2, 3) do begin
                Ok := TryRefLit(Filled, No);
                Rec(StrSubstNo('Lit_%1_%2', No, Filled), Ok, '');
            end;
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRefLit(Filled, No);
                Rec(StrSubstNo('Lit_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Lit_2_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_3_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 5 in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_2_No', 'NCLCSRTS:TableErrorStr | FieldError for unspecified value of LT EXR Row.Name | You must specify Name in LT EXR Row Code=''''.');
        Observer.Expect('Lit_3_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 0 in LT EXR Row Code=''''.');
        Observer.Expect('Lit_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Lit_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Lit_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: The same for an empty Text variable.
    [Test]
    procedure FieldRefFieldError_EmptyVariable()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(2, 3) do begin
                Ok := TryRefVar(Filled, No);
                Rec(StrSubstNo('Var_%1_%2', No, Filled), Ok, '');
            end;
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRefVar(Filled, No);
                Rec(StrSubstNo('Var_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Var_2_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_3_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 5 in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_2_No', 'NCLCSRTS:TableErrorStr | FieldError for unspecified value of LT EXR Row.Name | You must specify Name in LT EXR Row Code=''''.');
        Observer.Expect('Var_3_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Qty | Qty must not be 0 in LT EXR Row Code=''''.');
        Observer.Expect('Var_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Var_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Var_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    local procedure Fill(var Row: Record "LT EXR Row"; Filled: Boolean)
    begin
        Clear(Row);
        if not Filled then
            exit;
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Row.Qty := 5;
        Row.Kind := Row.Kind::Second;
        Row.Color := Row.Color::Green;
    end;

    [TryFunction]
    local procedure TryRecLit(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        V: Text;
    begin
        Fill(Row, Filled);
        case No of
            2:
                Row.FieldError(Name, '');
            3:
                Row.FieldError(Qty, '');
            4:
                Row.FieldError(Kind, '');
            5:
                Row.FieldError(Color, '');
        end;
    end;

    [TryFunction]
    local procedure TryRefLit(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
        V: Text;
    begin
        Fill(Row, Filled);
        R.GetTable(Row);
        F := R.Field(No);
        F.FieldError('');
    end;

    [TryFunction]
    local procedure TryRecVar(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        V: Text;
    begin
        Fill(Row, Filled);
        case No of
            2:
                Row.FieldError(Name, V);
            3:
                Row.FieldError(Qty, V);
            4:
                Row.FieldError(Kind, V);
            5:
                Row.FieldError(Color, V);
        end;
    end;

    [TryFunction]
    local procedure TryRefVar(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
        V: Text;
    begin
        Fill(Row, Filled);
        R.GetTable(Row);
        F := R.Field(No);
        F.FieldError(V);
    end;
    local procedure BothStates() L: List of [Boolean]
    begin
        L.Add(true);
        L.Add(false);
    end;

    local procedure FieldNos(A: Integer; B: Integer) L: List of [Integer]
    begin
        L.Add(A);
        L.Add(B);
    end;

    local procedure Rec(N: Text; Ok: Boolean; Info: Text)
    begin
        if Ok then
            Observer.Observe(N, 'ok ' + Info)
        else
            Observer.Observe(N, GetLastErrorCode() + ' | ' + GetLastErrorText(true) + ' | ' + GetLastErrorText());
        ClearLastError();
    end;
}
