// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 94750-94774
// Probe: al-runner issue 10599. Observed on BC 28.5 (Linux container).
// Facts: FieldError(ErrorInfo) on an Enum field next to an Option field.
// BC versions: 27, 28, 29

codeunit 94773 "LT EXR Enum Info"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: Record.FieldError(ErrorInfo) with a message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure RecordFieldError_ErrorInfoMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRecMsg(Filled, No);
                Rec(StrSubstNo('Msg_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Msg_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Kind | Kind literal message in LT EXR Row Code=''R1''.');
        Observer.Expect('Msg_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Color | Color literal message in LT EXR Row Code=''R1''.');
        Observer.Expect('Msg_4_No', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Kind | Kind literal message in LT EXR Row Code=''''.');
        Observer.Expect('Msg_5_No', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Color | Color literal message in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: Record.FieldError(ErrorInfo) with an empty message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure RecordFieldError_ErrorInfoEmptyMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRecEmpty(Filled, No);
                Rec(StrSubstNo('Empty_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Empty_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Empty_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Empty_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Empty_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: Record.FieldError(ErrorInfo) with no message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure RecordFieldError_ErrorInfoNoMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRecNone(Filled, No);
                Rec(StrSubstNo('None_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('None_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('None_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('None_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('None_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: FieldRef.FieldError(ErrorInfo) with a message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure FieldRefFieldError_ErrorInfoMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRefMsg(Filled, No);
                Rec(StrSubstNo('Msg_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Msg_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Kind | Kind literal message in LT EXR Row Code=''R1''.');
        Observer.Expect('Msg_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Color | Color literal message in LT EXR Row Code=''R1''.');
        Observer.Expect('Msg_4_No', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Kind | Kind literal message in LT EXR Row Code=''''.');
        Observer.Expect('Msg_5_No', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Color | Color literal message in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: FieldRef.FieldError(ErrorInfo) with an empty message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure FieldRefFieldError_ErrorInfoEmptyMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRefEmpty(Filled, No);
                Rec(StrSubstNo('Empty_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('Empty_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('Empty_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('Empty_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('Empty_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
        Observer.Verify();
    end;





    // CLAIM: FieldRef.FieldError(ErrorInfo) with no message answers the same for an Enum field as for an Option field, filled and blank.
    [Test]
    procedure FieldRefFieldError_ErrorInfoNoMessage_EnumAndOption()
    var
        Filled: Boolean;
        No: Integer;
        Ok: Boolean;
    begin
        Clear(Observer);
        foreach Filled in BothStates() do
            foreach No in FieldNos(4, 5) do begin
                Ok := TryRefNone(Filled, No);
                Rec(StrSubstNo('None_%1_%2', No, Filled), Ok, '');
            end;
        Observer.Expect('None_4_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be Second in LT EXR Row Code=''R1''.');
        Observer.Expect('None_5_Yes', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Green in LT EXR Row Code=''R1''.');
        Observer.Expect('None_4_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Kind | Kind must not be First in LT EXR Row Code=''''.');
        Observer.Expect('None_5_No', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Color | Color must not be Red in LT EXR Row Code=''''.');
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
    local procedure TryRecMsg(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
    begin
        Fill(Row, Filled);
        case No of
            2:
                Row.FieldError(Name, ErrorInfo.Create('literal message', true));
            3:
                Row.FieldError(Qty, ErrorInfo.Create('literal message', true));
            4:
                Row.FieldError(Kind, ErrorInfo.Create('literal message', true));
            5:
                Row.FieldError(Color, ErrorInfo.Create('literal message', true));
        end;
    end;

    [TryFunction]
    local procedure TryRefMsg(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
    begin
        Fill(Row, Filled);
        R.GetTable(Row);
        F := R.Field(No);
        F.FieldError(ErrorInfo.Create('literal message', true));
    end;

    [TryFunction]
    local procedure TryRecEmpty(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
    begin
        Fill(Row, Filled);
        case No of
            2:
                Row.FieldError(Name, ErrorInfo.Create('', true));
            3:
                Row.FieldError(Qty, ErrorInfo.Create('', true));
            4:
                Row.FieldError(Kind, ErrorInfo.Create('', true));
            5:
                Row.FieldError(Color, ErrorInfo.Create('', true));
        end;
    end;

    [TryFunction]
    local procedure TryRefEmpty(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
    begin
        Fill(Row, Filled);
        R.GetTable(Row);
        F := R.Field(No);
        F.FieldError(ErrorInfo.Create('', true));
    end;

    [TryFunction]
    local procedure TryRecNone(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
    begin
        Fill(Row, Filled);
        case No of
            2:
                Row.FieldError(Name, ErrorInfo.Create());
            3:
                Row.FieldError(Qty, ErrorInfo.Create());
            4:
                Row.FieldError(Kind, ErrorInfo.Create());
            5:
                Row.FieldError(Color, ErrorInfo.Create());
        end;
    end;

    [TryFunction]
    local procedure TryRefNone(Filled: Boolean; No: Integer)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
    begin
        Fill(Row, Filled);
        R.GetTable(Row);
        F := R.Field(No);
        F.FieldError(ErrorInfo.Create());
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
