// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-joker-string-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73476, helper codeunit 73476, test codeunit 73477
// Probe (AL Runner issue 8219, item 3): Evaluate of a filter expression, or of a text of spaces, into a number: a Decimal variable (the
//   issue's cell), an Integer and a BigInteger variable, and a Decimal field of a record (Evaluate(Row.Dec, T)).
//   Comparison texts: '<300', '>300', '<=300', '>=300', '<>300', '=300', '<' and '<-1.5'.
//   Other texts: '300..400', '..300', '300..', '300|400', '*', '300*', ' 300', '300 ' and a text of 25 spaces.
//   Every target holds 7 before each Evaluate. Two forms per text:
//     <text> bool: Ok := Evaluate(X, T); records "<Ok> <Format(X, 0, 9)>".
//     <text> stmt: the statement Evaluate(X, T) in a TryFunction; records "ok <Format(X, 0, 9)>" or "E: <GetLastErrorText> | <GetLastErrorCode>".
//   A test is <Target>_<Group>. The texts are written in brackets in the names ([<300] bool) so the spaces can be seen.
//   Not repeated: Evaluate(D, ''), '1,000', 'abc' and '(100)' (EvaluateDecimal.al and EvalDecimalEn.al).
//   Measured on BC 29.0 (Linux, W1, en-US session) with an invented app holding these objects; the values are that run's readings,
//   turned into Expect and Verify by convert.py verbatim. This pull request's CI checks them on 27.5, 28.5 and 29.0.
//   Facts (BC 29.0), the same for all four targets: every comparison text, every range, '300|400', '*', '300*' and the text of
//   25 spaces fail: the Boolean form returns No and leaves the target at 7; the statement raises 'The value "<text>" can't be
//   evaluated into type <Decimal|Integer|BigInteger>.' with GetLastErrorCode 'Evaluate'. ' 300' and '300 ' evaluate to 300 in both
//   forms.
//   Review additions (measured on a local BC 29.0.54011.57673 on 2026-11-28; on BC 27.5 by this pull request's CI observe run
//   46135846648, both 27.5 legs alike; one block where 27.5 equals BC 29, #if BC28PLUS / #else where it differs):
//   AllTargets_OneSpace: a text of one space fails like the 25-space text: No and the target unchanged, and 'The value " " can't
//   be evaluated into type <Decimal|Integer|BigInteger>.' (Evaluate).
//   Number texts (AL Runner issue 8219, the review of its fix): NumberTexts() is every operator (< > <= >= <> =) before a number and `*`
//   after it, and each operator and `*` alone: 343 texts. The numbers are whole numbers of 1, 2, 3, 9, 10, 11, 19, 20, 29 and 100 digits (0, 007,
//   both sides of the Integer, BigInteger and Decimal limits among them) and decimal numbers with 1 to 100 digits on each side of the
//   point, each with and without a minus sign.
//   A test NumberTexts_<Target> gives every text to a Decimal, an Integer and a BigInteger target of that kind. For each text it checks:
//     the result used, once without and once with an earlier last error: No, the target keeps 7, the last error is as before (none, or
//     the earlier one); the statement in a TryFunction: 'The value "<text>" can't be evaluated into type <type>.', code 'Evaluate'.
//   The observation is '<n> of 343 rejected' and, for each text that is not rejected like this, the text and what it gives
//   (NumberTexts_ControlWithANumber shows one).
//   Measured on a local BC 28.5 and a local BC 27.5 (Linux, W1, en-US session), both alike: all 343 texts are rejected into every target.
// BC versions: 27, 28, 29 by CI
table 73476 "LT ECF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Int; Integer) { }
        field(4; Big; BigInteger) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    procedure UsedOwnDec(T: Text; var After: Text) Ok: Boolean
    begin
        Dec := 7;
        Ok := Evaluate(Dec, T);
        After := Format(Dec, 0, 9);
    end;

    procedure StmtOwnDec(T: Text)
    begin
        Evaluate(Dec, T);
    end;

    procedure UsedOwnRecDec(T: Text; var After: Text) Ok: Boolean
    begin
        Rec.Dec := 7;
        Ok := Evaluate(Rec.Dec, T);
        After := Format(Rec.Dec, 0, 9);
    end;

    procedure StmtOwnRecDec(T: Text)
    begin
        Evaluate(Rec.Dec, T);
    end;

    procedure UsedOwnInt(T: Text; var After: Text) Ok: Boolean
    begin
        Int := 7;
        Ok := Evaluate(Int, T);
        After := Format(Int, 0, 9);
    end;

    procedure StmtOwnInt(T: Text)
    begin
        Evaluate(Int, T);
    end;

    procedure UsedOwnRecInt(T: Text; var After: Text) Ok: Boolean
    begin
        Rec.Int := 7;
        Ok := Evaluate(Rec.Int, T);
        After := Format(Rec.Int, 0, 9);
    end;

    procedure StmtOwnRecInt(T: Text)
    begin
        Evaluate(Rec.Int, T);
    end;

    procedure UsedOwnBig(T: Text; var After: Text) Ok: Boolean
    begin
        Big := 7;
        Ok := Evaluate(Big, T);
        After := Format(Big, 0, 9);
    end;

    procedure StmtOwnBig(T: Text)
    begin
        Evaluate(Big, T);
    end;

    procedure UsedOwnRecBig(T: Text; var After: Text) Ok: Boolean
    begin
        Rec.Big := 7;
        Ok := Evaluate(Rec.Big, T);
        After := Format(Rec.Big, 0, 9);
    end;

    procedure StmtOwnRecBig(T: Text)
    begin
        Evaluate(Rec.Big, T);
    end;
}

tableextension 73477 "LT ECF Row Ext" extends "LT ECF Row"
{
    fields
    {
        field(73477; "Ext Dec"; Decimal) { DataClassification = SystemMetadata; }
        field(73478; "Ext Int"; Integer) { DataClassification = SystemMetadata; }
        field(73479; "Ext Big"; BigInteger) { DataClassification = SystemMetadata; }
    }
}

codeunit 73476 "LT ECF Probe"
{
    var
        GlobalRow: Record "LT ECF Row";
        GlobalFldRef: FieldRef;
        GlobalDec: Decimal;
        GlobalInt: Integer;
        GlobalBig: BigInteger;
        GlobalArrayDec: array[2] of Decimal;
        GlobalArrayInt: array[2] of Integer;
        GlobalArrayBig: array[2] of BigInteger;

    procedure Spaces25(): Text
    begin
        exit(PadStr('', 25, ' '));
    end;

    [TryFunction]
    local procedure TryDec(var X: Decimal; T: Text)
    begin
        Evaluate(X, T);
    end;

    [TryFunction]
    local procedure TryInt(var X: Integer; T: Text)
    begin
        Evaluate(X, T);
    end;

    [TryFunction]
    local procedure TryBig(var X: BigInteger; T: Text)
    begin
        Evaluate(X, T);
    end;

    [TryFunction]
    local procedure TryField(var Row: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(Row.Dec, T);
    end;

    local procedure Stmt(var Observer: Codeunit "Probe Observer"; T: Text; Ok: Boolean; Value: Text)
    begin
        if Ok then
            Observer.Observe('[' + T + '] stmt', 'ok ' + Value)
        else
            Observer.Observe('[' + T + '] stmt', 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
    end;

    procedure CellDec(var Observer: Codeunit "Probe Observer"; T: Text)
    var
        X: Decimal;
        Ok: Boolean;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        Observer.Observe('[' + T + '] bool', Format(Ok) + ' ' + Format(X, 0, 9));
        X := 7;
        Ok := TryDec(X, T);
        Stmt(Observer, T, Ok, Format(X, 0, 9));
    end;

    procedure CellInt(var Observer: Codeunit "Probe Observer"; T: Text)
    var
        X: Integer;
        Ok: Boolean;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        Observer.Observe('[' + T + '] bool', Format(Ok) + ' ' + Format(X, 0, 9));
        X := 7;
        Ok := TryInt(X, T);
        Stmt(Observer, T, Ok, Format(X, 0, 9));
    end;

    procedure CellBig(var Observer: Codeunit "Probe Observer"; T: Text)
    var
        X: BigInteger;
        Ok: Boolean;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        Observer.Observe('[' + T + '] bool', Format(Ok) + ' ' + Format(X, 0, 9));
        X := 7;
        Ok := TryBig(X, T);
        Stmt(Observer, T, Ok, Format(X, 0, 9));
    end;

    procedure CellField(var Observer: Codeunit "Probe Observer"; T: Text)
    var
        Row: Record "LT ECF Row";
        Ok: Boolean;
    begin
        Row.Dec := 7;
        Ok := Evaluate(Row.Dec, T);
        Observer.Observe('[' + T + '] bool', Format(Ok) + ' ' + Format(Row.Dec, 0, 9));
        Row.Dec := 7;
        Ok := TryField(Row, T);
        Stmt(Observer, T, Ok, Format(Row.Dec, 0, 9));
    end;

    procedure Texts(Group: Text) Result: List of [Text]
    begin
        if Group = 'Comparison' then begin
            Result.Add('<300');
            Result.Add('>300');
            Result.Add('<=300');
            Result.Add('>=300');
            Result.Add('<>300');
            Result.Add('=300');
            Result.Add('<');
            Result.Add('<-1.5');
            exit;
        end;
        Result.Add('300..400');
        Result.Add('..300');
        Result.Add('300..');
        Result.Add('300|400');
        Result.Add('*');
        Result.Add('300*');
        Result.Add(' 300');
        Result.Add('300 ');
        Result.Add(Spaces25());
    end;

    local procedure UsedLocalDec(T: Text; var After: Text) Ok: Boolean
    var
        X: Decimal;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtLocalDec(T: Text)
    var
        X: Decimal;
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarParamDec(var X: Decimal; T: Text; var After: Text) Ok: Boolean
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtVarParamDec(var X: Decimal; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedValueParamDec(X: Decimal; T: Text; var After: Text) Ok: Boolean
    begin
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtValueParamDec(X: Decimal; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarRecordDec(var R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Dec := 7;
        Ok := Evaluate(R.Dec, T);
        After := Format(R.Dec, 0, 9);
    end;

    local procedure StmtVarRecordDec(var R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Dec, T);
    end;

    local procedure UsedValueRecordDec(R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Dec := 7;
        Ok := Evaluate(R.Dec, T);
        After := Format(R.Dec, 0, 9);
    end;

    local procedure StmtValueRecordDec(R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Dec, T);
    end;

    local procedure UsedVarArrayDec(var A: array[2] of Decimal; T: Text; var After: Text) Ok: Boolean
    begin
        A[2] := 7;
        Ok := Evaluate(A[2], T);
        After := Format(A[2], 0, 9);
    end;

    local procedure StmtVarArrayDec(var A: array[2] of Decimal; T: Text)
    begin
        Evaluate(A[2], T);
    end;

    local procedure UsedReturnValueDec(T: Text; var Ok: Boolean) X: Decimal
    begin
        X := 7;
        Ok := Evaluate(X, T);
    end;

    local procedure StmtReturnValueDec(T: Text) X: Decimal
    begin
        Evaluate(X, T);
    end;

    local procedure UsedLocalInt(T: Text; var After: Text) Ok: Boolean
    var
        X: Integer;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtLocalInt(T: Text)
    var
        X: Integer;
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarParamInt(var X: Integer; T: Text; var After: Text) Ok: Boolean
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtVarParamInt(var X: Integer; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedValueParamInt(X: Integer; T: Text; var After: Text) Ok: Boolean
    begin
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtValueParamInt(X: Integer; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarRecordInt(var R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Int := 7;
        Ok := Evaluate(R.Int, T);
        After := Format(R.Int, 0, 9);
    end;

    local procedure StmtVarRecordInt(var R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Int, T);
    end;

    local procedure UsedValueRecordInt(R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Int := 7;
        Ok := Evaluate(R.Int, T);
        After := Format(R.Int, 0, 9);
    end;

    local procedure StmtValueRecordInt(R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Int, T);
    end;

    local procedure UsedVarArrayInt(var A: array[2] of Integer; T: Text; var After: Text) Ok: Boolean
    begin
        A[2] := 7;
        Ok := Evaluate(A[2], T);
        After := Format(A[2], 0, 9);
    end;

    local procedure StmtVarArrayInt(var A: array[2] of Integer; T: Text)
    begin
        Evaluate(A[2], T);
    end;

    local procedure UsedReturnValueInt(T: Text; var Ok: Boolean) X: Integer
    begin
        X := 7;
        Ok := Evaluate(X, T);
    end;

    local procedure StmtReturnValueInt(T: Text) X: Integer
    begin
        Evaluate(X, T);
    end;

    local procedure UsedLocalBig(T: Text; var After: Text) Ok: Boolean
    var
        X: BigInteger;
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtLocalBig(T: Text)
    var
        X: BigInteger;
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarParamBig(var X: BigInteger; T: Text; var After: Text) Ok: Boolean
    begin
        X := 7;
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtVarParamBig(var X: BigInteger; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedValueParamBig(X: BigInteger; T: Text; var After: Text) Ok: Boolean
    begin
        Ok := Evaluate(X, T);
        After := Format(X, 0, 9);
    end;

    local procedure StmtValueParamBig(X: BigInteger; T: Text)
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarRecordBig(var R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Big := 7;
        Ok := Evaluate(R.Big, T);
        After := Format(R.Big, 0, 9);
    end;

    local procedure StmtVarRecordBig(var R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Big, T);
    end;

    local procedure UsedValueRecordBig(R: Record "LT ECF Row"; T: Text; var After: Text) Ok: Boolean
    begin
        R.Big := 7;
        Ok := Evaluate(R.Big, T);
        After := Format(R.Big, 0, 9);
    end;

    local procedure StmtValueRecordBig(R: Record "LT ECF Row"; T: Text)
    begin
        Evaluate(R.Big, T);
    end;

    local procedure UsedVarArrayBig(var A: array[2] of BigInteger; T: Text; var After: Text) Ok: Boolean
    begin
        A[2] := 7;
        Ok := Evaluate(A[2], T);
        After := Format(A[2], 0, 9);
    end;

    local procedure StmtVarArrayBig(var A: array[2] of BigInteger; T: Text)
    begin
        Evaluate(A[2], T);
    end;

    local procedure UsedReturnValueBig(T: Text; var Ok: Boolean) X: BigInteger
    begin
        X := 7;
        Ok := Evaluate(X, T);
    end;

    local procedure StmtReturnValueBig(T: Text) X: BigInteger
    begin
        Evaluate(X, T);
    end;

    local procedure UsedVarFieldRef(var F: FieldRef; T: Text; var After: Text) Ok: Boolean
    begin
        F.Value := 7;
        Ok := Evaluate(F, T);
        After := Format(F.Value, 0, 9);
    end;

    local procedure StmtVarFieldRef(var F: FieldRef; T: Text)
    begin
        Evaluate(F, T);
    end;

    // Ok := Evaluate(<target>, T); After: the target's value after it (7 before).
    local procedure Used(Target: Text; T: Text; var After: Text) Ok: Boolean
    var
        Row: Record "LT ECF Row";
        TempRow: Record "LT ECF Row" temporary;
        Rows: array[2] of Record "LT ECF Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        XDec: Decimal;
        XInt: Integer;
        XBig: BigInteger;
        ArrayDec: array[2] of Decimal;
        ArrayInt: array[2] of Integer;
        ArrayBig: array[2] of BigInteger;
    begin
        case Target of
            'LocalDec':
                exit(UsedLocalDec(T, After));
            'LocalInt':
                exit(UsedLocalInt(T, After));
            'LocalBig':
                exit(UsedLocalBig(T, After));
            'VarParamDec':
                exit(UsedVarParamDec(XDec, T, After));
            'VarParamInt':
                exit(UsedVarParamInt(XInt, T, After));
            'VarParamBig':
                exit(UsedVarParamBig(XBig, T, After));
            'GlobalAsVarParamDec':
                exit(UsedVarParamDec(GlobalDec, T, After));
            'GlobalAsVarParamInt':
                exit(UsedVarParamInt(GlobalInt, T, After));
            'GlobalAsVarParamBig':
                exit(UsedVarParamBig(GlobalBig, T, After));
            'GlobalDec':
                begin
                    GlobalDec := 7;
                    Ok := Evaluate(GlobalDec, T);
                    After := Format(GlobalDec, 0, 9);
                end;
            'GlobalInt':
                begin
                    GlobalInt := 7;
                    Ok := Evaluate(GlobalInt, T);
                    After := Format(GlobalInt, 0, 9);
                end;
            'GlobalBig':
                begin
                    GlobalBig := 7;
                    Ok := Evaluate(GlobalBig, T);
                    After := Format(GlobalBig, 0, 9);
                end;
            'ValueParamDec':
                exit(UsedValueParamDec(7, T, After));
            'ValueParamInt':
                exit(UsedValueParamInt(7, T, After));
            'ValueParamBig':
                exit(UsedValueParamBig(7, T, After));
            'ReturnValueDec':
                After := Format(UsedReturnValueDec(T, Ok), 0, 9);
            'ReturnValueInt':
                After := Format(UsedReturnValueInt(T, Ok), 0, 9);
            'ReturnValueBig':
                After := Format(UsedReturnValueBig(T, Ok), 0, 9);
            'ArrayElementDec':
                begin
                    ArrayDec[2] := 7;
                    Ok := Evaluate(ArrayDec[2], T);
                    After := Format(ArrayDec[2], 0, 9);
                end;
            'ArrayElementInt':
                begin
                    ArrayInt[2] := 7;
                    Ok := Evaluate(ArrayInt[2], T);
                    After := Format(ArrayInt[2], 0, 9);
                end;
            'ArrayElementBig':
                begin
                    ArrayBig[2] := 7;
                    Ok := Evaluate(ArrayBig[2], T);
                    After := Format(ArrayBig[2], 0, 9);
                end;
            'GlobalArrayElementDec':
                begin
                    GlobalArrayDec[2] := 7;
                    Ok := Evaluate(GlobalArrayDec[2], T);
                    After := Format(GlobalArrayDec[2], 0, 9);
                end;
            'GlobalArrayElementInt':
                begin
                    GlobalArrayInt[2] := 7;
                    Ok := Evaluate(GlobalArrayInt[2], T);
                    After := Format(GlobalArrayInt[2], 0, 9);
                end;
            'GlobalArrayElementBig':
                begin
                    GlobalArrayBig[2] := 7;
                    Ok := Evaluate(GlobalArrayBig[2], T);
                    After := Format(GlobalArrayBig[2], 0, 9);
                end;
            'FieldDec':
                begin
                    Row.Dec := 7;
                    Ok := Evaluate(Row.Dec, T);
                    After := Format(Row.Dec, 0, 9);
                end;
            'FieldInt':
                begin
                    Row.Int := 7;
                    Ok := Evaluate(Row.Int, T);
                    After := Format(Row.Int, 0, 9);
                end;
            'FieldBig':
                begin
                    Row.Big := 7;
                    Ok := Evaluate(Row.Big, T);
                    After := Format(Row.Big, 0, 9);
                end;
            'GlobalRecordFieldDec':
                begin
                    GlobalRow.Dec := 7;
                    Ok := Evaluate(GlobalRow.Dec, T);
                    After := Format(GlobalRow.Dec, 0, 9);
                end;
            'GlobalRecordFieldInt':
                begin
                    GlobalRow.Int := 7;
                    Ok := Evaluate(GlobalRow.Int, T);
                    After := Format(GlobalRow.Int, 0, 9);
                end;
            'GlobalRecordFieldBig':
                begin
                    GlobalRow.Big := 7;
                    Ok := Evaluate(GlobalRow.Big, T);
                    After := Format(GlobalRow.Big, 0, 9);
                end;
            'RecordArrayFieldDec':
                begin
                    Rows[2].Dec := 7;
                    Ok := Evaluate(Rows[2].Dec, T);
                    After := Format(Rows[2].Dec, 0, 9);
                end;
            'RecordArrayFieldInt':
                begin
                    Rows[2].Int := 7;
                    Ok := Evaluate(Rows[2].Int, T);
                    After := Format(Rows[2].Int, 0, 9);
                end;
            'RecordArrayFieldBig':
                begin
                    Rows[2].Big := 7;
                    Ok := Evaluate(Rows[2].Big, T);
                    After := Format(Rows[2].Big, 0, 9);
                end;
            'TempFieldDec':
                begin
                    TempRow.Dec := 7;
                    Ok := Evaluate(TempRow.Dec, T);
                    After := Format(TempRow.Dec, 0, 9);
                end;
            'TempFieldInt':
                begin
                    TempRow.Int := 7;
                    Ok := Evaluate(TempRow.Int, T);
                    After := Format(TempRow.Int, 0, 9);
                end;
            'TempFieldBig':
                begin
                    TempRow.Big := 7;
                    Ok := Evaluate(TempRow.Big, T);
                    After := Format(TempRow.Big, 0, 9);
                end;
            'VarRecordFieldDec':
                exit(UsedVarRecordDec(Row, T, After));
            'VarRecordFieldInt':
                exit(UsedVarRecordInt(Row, T, After));
            'VarRecordFieldBig':
                exit(UsedVarRecordBig(Row, T, After));
            'ValueRecordFieldDec':
                exit(UsedValueRecordDec(Row, T, After));
            'ValueRecordFieldInt':
                exit(UsedValueRecordInt(Row, T, After));
            'ValueRecordFieldBig':
                exit(UsedValueRecordBig(Row, T, After));
            'ExtensionFieldDec':
                begin
                    Row."Ext Dec" := 7;
                    Ok := Evaluate(Row."Ext Dec", T);
                    After := Format(Row."Ext Dec", 0, 9);
                end;
            'ExtensionFieldInt':
                begin
                    Row."Ext Int" := 7;
                    Ok := Evaluate(Row."Ext Int", T);
                    After := Format(Row."Ext Int", 0, 9);
                end;
            'ExtensionFieldBig':
                begin
                    Row."Ext Big" := 7;
                    Ok := Evaluate(Row."Ext Big", T);
                    After := Format(Row."Ext Big", 0, 9);
                end;
            'OwnTableFieldDec':
                exit(Row.UsedOwnDec(T, After));
            'OwnTableFieldInt':
                exit(Row.UsedOwnInt(T, After));
            'OwnTableFieldBig':
                exit(Row.UsedOwnBig(T, After));
            'OwnTableRecFieldDec':
                exit(Row.UsedOwnRecDec(T, After));
            'OwnTableRecFieldInt':
                exit(Row.UsedOwnRecInt(T, After));
            'OwnTableRecFieldBig':
                exit(Row.UsedOwnRecBig(T, After));
            'VarArrayElementDec':
                exit(UsedVarArrayDec(ArrayDec, T, After));
            'VarArrayElementInt':
                exit(UsedVarArrayInt(ArrayInt, T, After));
            'VarArrayElementBig':
                exit(UsedVarArrayBig(ArrayBig, T, After));
            'FieldRefDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            'FieldRefInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(3);
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            'FieldRefBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(4);
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            'FieldRefVarParamDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(2);
                    exit(UsedVarFieldRef(FldRef, T, After));
                end;
            'FieldRefVarParamInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(3);
                    exit(UsedVarFieldRef(FldRef, T, After));
                end;
            'FieldRefVarParamBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(4);
                    exit(UsedVarFieldRef(FldRef, T, After));
                end;
            'GlobalFieldRefDec':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(2);
                    GlobalFldRef.Value := 7;
                    Ok := Evaluate(GlobalFldRef, T);
                    After := Format(GlobalFldRef.Value, 0, 9);
                end;
            'GlobalFieldRefInt':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(3);
                    GlobalFldRef.Value := 7;
                    Ok := Evaluate(GlobalFldRef, T);
                    After := Format(GlobalFldRef.Value, 0, 9);
                end;
            'GlobalFieldRefBig':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(4);
                    GlobalFldRef.Value := 7;
                    Ok := Evaluate(GlobalFldRef, T);
                    After := Format(GlobalFldRef.Value, 0, 9);
                end;
            'FieldRefExtensionFieldDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Dec"));
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            'FieldRefExtensionFieldInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Int"));
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            'FieldRefExtensionFieldBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Big"));
                    FldRef.Value := 7;
                    Ok := Evaluate(FldRef, T);
                    After := Format(FldRef.Value, 0, 9);
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    // The statement Evaluate(<target>, T).
    [TryFunction]
    local procedure TryStatement(Target: Text; T: Text)
    var
        Row: Record "LT ECF Row";
        TempRow: Record "LT ECF Row" temporary;
        Rows: array[2] of Record "LT ECF Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        XDec: Decimal;
        XInt: Integer;
        XBig: BigInteger;
        ArrayDec: array[2] of Decimal;
        ArrayInt: array[2] of Integer;
        ArrayBig: array[2] of BigInteger;
    begin
        case Target of
            'LocalDec':
                StmtLocalDec(T);
            'LocalInt':
                StmtLocalInt(T);
            'LocalBig':
                StmtLocalBig(T);
            'VarParamDec':
                StmtVarParamDec(XDec, T);
            'VarParamInt':
                StmtVarParamInt(XInt, T);
            'VarParamBig':
                StmtVarParamBig(XBig, T);
            'GlobalAsVarParamDec':
                StmtVarParamDec(GlobalDec, T);
            'GlobalAsVarParamInt':
                StmtVarParamInt(GlobalInt, T);
            'GlobalAsVarParamBig':
                StmtVarParamBig(GlobalBig, T);
            'GlobalDec':
                Evaluate(GlobalDec, T);
            'GlobalInt':
                Evaluate(GlobalInt, T);
            'GlobalBig':
                Evaluate(GlobalBig, T);
            'ValueParamDec':
                StmtValueParamDec(7, T);
            'ValueParamInt':
                StmtValueParamInt(7, T);
            'ValueParamBig':
                StmtValueParamBig(7, T);
            'ReturnValueDec':
                if StmtReturnValueDec(T) = 0 then;
            'ReturnValueInt':
                if StmtReturnValueInt(T) = 0 then;
            'ReturnValueBig':
                if StmtReturnValueBig(T) = 0 then;
            'ArrayElementDec':
                Evaluate(ArrayDec[2], T);
            'ArrayElementInt':
                Evaluate(ArrayInt[2], T);
            'ArrayElementBig':
                Evaluate(ArrayBig[2], T);
            'GlobalArrayElementDec':
                Evaluate(GlobalArrayDec[2], T);
            'GlobalArrayElementInt':
                Evaluate(GlobalArrayInt[2], T);
            'GlobalArrayElementBig':
                Evaluate(GlobalArrayBig[2], T);
            'FieldDec':
                Evaluate(Row.Dec, T);
            'FieldInt':
                Evaluate(Row.Int, T);
            'FieldBig':
                Evaluate(Row.Big, T);
            'GlobalRecordFieldDec':
                Evaluate(GlobalRow.Dec, T);
            'GlobalRecordFieldInt':
                Evaluate(GlobalRow.Int, T);
            'GlobalRecordFieldBig':
                Evaluate(GlobalRow.Big, T);
            'RecordArrayFieldDec':
                Evaluate(Rows[2].Dec, T);
            'RecordArrayFieldInt':
                Evaluate(Rows[2].Int, T);
            'RecordArrayFieldBig':
                Evaluate(Rows[2].Big, T);
            'TempFieldDec':
                Evaluate(TempRow.Dec, T);
            'TempFieldInt':
                Evaluate(TempRow.Int, T);
            'TempFieldBig':
                Evaluate(TempRow.Big, T);
            'VarRecordFieldDec':
                StmtVarRecordDec(Row, T);
            'VarRecordFieldInt':
                StmtVarRecordInt(Row, T);
            'VarRecordFieldBig':
                StmtVarRecordBig(Row, T);
            'ValueRecordFieldDec':
                StmtValueRecordDec(Row, T);
            'ValueRecordFieldInt':
                StmtValueRecordInt(Row, T);
            'ValueRecordFieldBig':
                StmtValueRecordBig(Row, T);
            'ExtensionFieldDec':
                Evaluate(Row."Ext Dec", T);
            'ExtensionFieldInt':
                Evaluate(Row."Ext Int", T);
            'ExtensionFieldBig':
                Evaluate(Row."Ext Big", T);
            'OwnTableFieldDec':
                Row.StmtOwnDec(T);
            'OwnTableFieldInt':
                Row.StmtOwnInt(T);
            'OwnTableFieldBig':
                Row.StmtOwnBig(T);
            'OwnTableRecFieldDec':
                Row.StmtOwnRecDec(T);
            'OwnTableRecFieldInt':
                Row.StmtOwnRecInt(T);
            'OwnTableRecFieldBig':
                Row.StmtOwnRecBig(T);
            'VarArrayElementDec':
                StmtVarArrayDec(ArrayDec, T);
            'VarArrayElementInt':
                StmtVarArrayInt(ArrayInt, T);
            'VarArrayElementBig':
                StmtVarArrayBig(ArrayBig, T);
            'FieldRefDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(2);
                    Evaluate(FldRef, T);
                end;
            'FieldRefInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(3);
                    Evaluate(FldRef, T);
                end;
            'FieldRefBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(4);
                    Evaluate(FldRef, T);
                end;
            'FieldRefVarParamDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(2);
                    StmtVarFieldRef(FldRef, T);
                end;
            'FieldRefVarParamInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(3);
                    StmtVarFieldRef(FldRef, T);
                end;
            'FieldRefVarParamBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(4);
                    StmtVarFieldRef(FldRef, T);
                end;
            'GlobalFieldRefDec':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(2);
                    Evaluate(GlobalFldRef, T);
                end;
            'GlobalFieldRefInt':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(3);
                    Evaluate(GlobalFldRef, T);
                end;
            'GlobalFieldRefBig':
                begin
                    RecRef.GetTable(Row);
                    GlobalFldRef := RecRef.Field(4);
                    Evaluate(GlobalFldRef, T);
                end;
            'FieldRefExtensionFieldDec':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Dec"));
                    Evaluate(FldRef, T);
                end;
            'FieldRefExtensionFieldInt':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Int"));
                    Evaluate(FldRef, T);
                end;
            'FieldRefExtensionFieldBig':
                begin
                    RecRef.GetTable(Row);
                    FldRef := RecRef.Field(Row.FieldNo("Ext Big"));
                    Evaluate(FldRef, T);
                end;
            else
                Error('no target %1', Target);
        end;
    end;

    [TryFunction]
    local procedure TryEarlier()
    begin
        Error('earlier');
    end;

    // Every operator before every number and `*` after it, and each operator and `*` alone. A number is a whole or a decimal number,
    // with and without a minus sign, of 1 to 100 digits on each side of the point.
    procedure NumberTexts() Result: List of [Text]
    var
        Numbers: List of [Text];
        Operators: List of [Text];
        Nines: Text;
        Number: Text;
        Operator: Text;
        Sign: Text;
    begin
        Nines := PadStr('', 100, '9');
        Numbers.AddRange('0', '5', '42', '007', '300', '123456789', '1234567890', '2147483647', '2147483648', '12345678901');
        Numbers.AddRange('9223372036854775807', '9223372036854775808', '12345678901234567890');
        Numbers.AddRange('79228162514264337593543950335', '79228162514264337593543950336', Nines);
        Numbers.AddRange('1.5', '12.75', '0.5', '007.50', '1234567890.5', Nines + '.5', '0.' + Nines, Nines + '.' + Nines);
        Operators.AddRange('<', '>', '<=', '>=', '<>', '=');
        foreach Operator in Operators do
            Result.Add(Operator);
        Result.Add('*');
        foreach Number in Numbers do
            foreach Sign in Signs() do begin
                foreach Operator in Operators do
                    Result.Add(Operator + Sign + Number);
                Result.Add(Sign + Number + '*');
            end;
    end;

    local procedure Signs() Result: List of [Text]
    begin
        Result.AddRange('', '-');
    end;

    // Counts the texts of List that Target rejects in every form and names each other text with what it gives:
    //   used: Evaluate answers No, the target keeps 7, and the last error is as before: none, or the error 'earlier';
    //   statement: it raises 'The value "<text>" can't be evaluated into type <type>.' with GetLastErrorCode 'Evaluate'.
    procedure CountRejected(var Observer: Codeunit "Probe Observer"; Target: Text; List: List of [Text])
    var
        T: Text;
        After: Text;
        Got: Text;
        Want: Text;
        Other: Text;
        Rejected: Integer;
    begin
        foreach T in List do begin
            ClearLastError();
            Got := Format(Used(Target, T, After)) + ' ' + After + ' [' + GetLastErrorText() + '|' + GetLastErrorCode() + '] ';
            if TryEarlier() then;
            Got += Format(Used(Target, T, After)) + ' ' + After + ' [' + GetLastErrorText() + '] ';
            ClearLastError();
            if TryStatement(Target, T) then
                Got += 'ok'
            else
                Got += 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
            Want := 'No 7 [|] No 7 [earlier] E: The value "' + T + '" can''t be evaluated into type ' + TypeOf(Target) + '. | Evaluate';
            if Got = Want then
                Rejected += 1
            else
                Other += '; ' + T + ' gives ' + Got;
        end;
        ClearLastError();
        Observer.Observe(Target, Format(Rejected) + ' of ' + Format(List.Count()) + ' rejected' + Other);
    end;

    local procedure TypeOf(Target: Text): Text
    begin
        case true of
            Target.EndsWith('Dec'):
                exit('Decimal');
            Target.EndsWith('Int'):
                exit('Integer');
        end;
        exit('BigInteger');
    end;
}

codeunit 73477 "LT ECF Evaluate Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Decimal_Comparison()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Comparison') do
            Probe.CellDec(Observer, T);
        Observer.Expect('[<300] bool', 'No 7');
        Observer.Expect('[<300] stmt', 'E: The value "<300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[>300] bool', 'No 7');
        Observer.Expect('[>300] stmt', 'E: The value ">300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<=300] bool', 'No 7');
        Observer.Expect('[<=300] stmt', 'E: The value "<=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[>=300] bool', 'No 7');
        Observer.Expect('[>=300] stmt', 'E: The value ">=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<>300] bool', 'No 7');
        Observer.Expect('[<>300] stmt', 'E: The value "<>300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[=300] bool', 'No 7');
        Observer.Expect('[=300] stmt', 'E: The value "=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<] bool', 'No 7');
        Observer.Expect('[<] stmt', 'E: The value "<" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<-1.5] bool', 'No 7');
        Observer.Expect('[<-1.5] stmt', 'E: The value "<-1.5" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_Other()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Other') do
            Probe.CellDec(Observer, T);
        Observer.Expect('[300..400] bool', 'No 7');
        Observer.Expect('[300..400] stmt', 'E: The value "300..400" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[..300] bool', 'No 7');
        Observer.Expect('[..300] stmt', 'E: The value "..300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300..] bool', 'No 7');
        Observer.Expect('[300..] stmt', 'E: The value "300.." can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300|400] bool', 'No 7');
        Observer.Expect('[300|400] stmt', 'E: The value "300|400" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[*] bool', 'No 7');
        Observer.Expect('[*] stmt', 'E: The value "*" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300*] bool', 'No 7');
        Observer.Expect('[300*] stmt', 'E: The value "300*" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[ 300] bool', 'Yes 300');
        Observer.Expect('[ 300] stmt', 'ok 300');
        Observer.Expect('[300 ] bool', 'Yes 300');
        Observer.Expect('[300 ] stmt', 'ok 300');
        Observer.Expect('[                         ] bool', 'No 7');
        Observer.Expect('[                         ] stmt', 'E: The value "                         " can''t be evaluated into type Decimal. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Comparison()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Comparison') do
            Probe.CellInt(Observer, T);
        Observer.Expect('[<300] bool', 'No 7');
        Observer.Expect('[<300] stmt', 'E: The value "<300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[>300] bool', 'No 7');
        Observer.Expect('[>300] stmt', 'E: The value ">300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[<=300] bool', 'No 7');
        Observer.Expect('[<=300] stmt', 'E: The value "<=300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[>=300] bool', 'No 7');
        Observer.Expect('[>=300] stmt', 'E: The value ">=300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[<>300] bool', 'No 7');
        Observer.Expect('[<>300] stmt', 'E: The value "<>300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[=300] bool', 'No 7');
        Observer.Expect('[=300] stmt', 'E: The value "=300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[<] bool', 'No 7');
        Observer.Expect('[<] stmt', 'E: The value "<" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[<-1.5] bool', 'No 7');
        Observer.Expect('[<-1.5] stmt', 'E: The value "<-1.5" can''t be evaluated into type Integer. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure Integer_Other()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Other') do
            Probe.CellInt(Observer, T);
        Observer.Expect('[300..400] bool', 'No 7');
        Observer.Expect('[300..400] stmt', 'E: The value "300..400" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[..300] bool', 'No 7');
        Observer.Expect('[..300] stmt', 'E: The value "..300" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[300..] bool', 'No 7');
        Observer.Expect('[300..] stmt', 'E: The value "300.." can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[300|400] bool', 'No 7');
        Observer.Expect('[300|400] stmt', 'E: The value "300|400" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[*] bool', 'No 7');
        Observer.Expect('[*] stmt', 'E: The value "*" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[300*] bool', 'No 7');
        Observer.Expect('[300*] stmt', 'E: The value "300*" can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[ 300] bool', 'Yes 300');
        Observer.Expect('[ 300] stmt', 'ok 300');
        Observer.Expect('[300 ] bool', 'Yes 300');
        Observer.Expect('[300 ] stmt', 'ok 300');
        Observer.Expect('[                         ] bool', 'No 7');
        Observer.Expect('[                         ] stmt', 'E: The value "                         " can''t be evaluated into type Integer. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Comparison()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Comparison') do
            Probe.CellBig(Observer, T);
        Observer.Expect('[<300] bool', 'No 7');
        Observer.Expect('[<300] stmt', 'E: The value "<300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[>300] bool', 'No 7');
        Observer.Expect('[>300] stmt', 'E: The value ">300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[<=300] bool', 'No 7');
        Observer.Expect('[<=300] stmt', 'E: The value "<=300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[>=300] bool', 'No 7');
        Observer.Expect('[>=300] stmt', 'E: The value ">=300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[<>300] bool', 'No 7');
        Observer.Expect('[<>300] stmt', 'E: The value "<>300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[=300] bool', 'No 7');
        Observer.Expect('[=300] stmt', 'E: The value "=300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[<] bool', 'No 7');
        Observer.Expect('[<] stmt', 'E: The value "<" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[<-1.5] bool', 'No 7');
        Observer.Expect('[<-1.5] stmt', 'E: The value "<-1.5" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure BigInteger_Other()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Other') do
            Probe.CellBig(Observer, T);
        Observer.Expect('[300..400] bool', 'No 7');
        Observer.Expect('[300..400] stmt', 'E: The value "300..400" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[..300] bool', 'No 7');
        Observer.Expect('[..300] stmt', 'E: The value "..300" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[300..] bool', 'No 7');
        Observer.Expect('[300..] stmt', 'E: The value "300.." can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[300|400] bool', 'No 7');
        Observer.Expect('[300|400] stmt', 'E: The value "300|400" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[*] bool', 'No 7');
        Observer.Expect('[*] stmt', 'E: The value "*" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[300*] bool', 'No 7');
        Observer.Expect('[300*] stmt', 'E: The value "300*" can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[ 300] bool', 'Yes 300');
        Observer.Expect('[ 300] stmt', 'ok 300');
        Observer.Expect('[300 ] bool', 'Yes 300');
        Observer.Expect('[300 ] stmt', 'ok 300');
        Observer.Expect('[                         ] bool', 'No 7');
        Observer.Expect('[                         ] stmt', 'E: The value "                         " can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalField_Comparison()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Comparison') do
            Probe.CellField(Observer, T);
        Observer.Expect('[<300] bool', 'No 7');
        Observer.Expect('[<300] stmt', 'E: The value "<300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[>300] bool', 'No 7');
        Observer.Expect('[>300] stmt', 'E: The value ">300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<=300] bool', 'No 7');
        Observer.Expect('[<=300] stmt', 'E: The value "<=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[>=300] bool', 'No 7');
        Observer.Expect('[>=300] stmt', 'E: The value ">=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<>300] bool', 'No 7');
        Observer.Expect('[<>300] stmt', 'E: The value "<>300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[=300] bool', 'No 7');
        Observer.Expect('[=300] stmt', 'E: The value "=300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<] bool', 'No 7');
        Observer.Expect('[<] stmt', 'E: The value "<" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[<-1.5] bool', 'No 7');
        Observer.Expect('[<-1.5] stmt', 'E: The value "<-1.5" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalField_Other()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        T: Text;
    begin
        foreach T in Probe.Texts('Other') do
            Probe.CellField(Observer, T);
        Observer.Expect('[300..400] bool', 'No 7');
        Observer.Expect('[300..400] stmt', 'E: The value "300..400" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[..300] bool', 'No 7');
        Observer.Expect('[..300] stmt', 'E: The value "..300" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300..] bool', 'No 7');
        Observer.Expect('[300..] stmt', 'E: The value "300.." can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300|400] bool', 'No 7');
        Observer.Expect('[300|400] stmt', 'E: The value "300|400" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[*] bool', 'No 7');
        Observer.Expect('[*] stmt', 'E: The value "*" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[300*] bool', 'No 7');
        Observer.Expect('[300*] stmt', 'E: The value "300*" can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[ 300] bool', 'Yes 300');
        Observer.Expect('[ 300] stmt', 'ok 300');
        Observer.Expect('[300 ] bool', 'Yes 300');
        Observer.Expect('[300 ] stmt', 'ok 300');
        Observer.Expect('[                         ] bool', 'No 7');
        Observer.Expect('[                         ] stmt', 'E: The value "                         " can''t be evaluated into type Decimal. | Evaluate');
        Observer.Verify();
    end;

    // A text of one space, into each target.
    [Test]
    procedure AllTargets_OneSpace()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CellDec(Observer, ' ');
        Probe.CellInt(Observer, ' ');
        Probe.CellBig(Observer, ' ');
        Probe.CellField(Observer, ' ');
        Observer.Expect('[ ] bool', 'No 7');
        Observer.Expect('[ ] stmt', 'E: The value " " can''t be evaluated into type Decimal. | Evaluate');
        Observer.Expect('[ ] bool', 'No 7');
        Observer.Expect('[ ] stmt', 'E: The value " " can''t be evaluated into type Integer. | Evaluate');
        Observer.Expect('[ ] bool', 'No 7');
        Observer.Expect('[ ] stmt', 'E: The value " " can''t be evaluated into type BigInteger. | Evaluate');
        Observer.Expect('[ ] bool', 'No 7');
        Observer.Expect('[ ] stmt', 'E: The value " " can''t be evaluated into type Decimal. | Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_Local()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'LocalDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'LocalInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'LocalBig', Probe.NumberTexts());
        Observer.Expect('LocalDec', '343 of 343 rejected');
        Observer.Expect('LocalInt', '343 of 343 rejected');
        Observer.Expect('LocalBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_VarParam()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'VarParamDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarParamInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarParamBig', Probe.NumberTexts());
        Observer.Expect('VarParamDec', '343 of 343 rejected');
        Observer.Expect('VarParamInt', '343 of 343 rejected');
        Observer.Expect('VarParamBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_GlobalAsVarParam()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'GlobalAsVarParamDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalAsVarParamInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalAsVarParamBig', Probe.NumberTexts());
        Observer.Expect('GlobalAsVarParamDec', '343 of 343 rejected');
        Observer.Expect('GlobalAsVarParamInt', '343 of 343 rejected');
        Observer.Expect('GlobalAsVarParamBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_Global()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'GlobalDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalBig', Probe.NumberTexts());
        Observer.Expect('GlobalDec', '343 of 343 rejected');
        Observer.Expect('GlobalInt', '343 of 343 rejected');
        Observer.Expect('GlobalBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_ValueParam()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'ValueParamDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ValueParamInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ValueParamBig', Probe.NumberTexts());
        Observer.Expect('ValueParamDec', '343 of 343 rejected');
        Observer.Expect('ValueParamInt', '343 of 343 rejected');
        Observer.Expect('ValueParamBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_ReturnValue()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'ReturnValueDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ReturnValueInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ReturnValueBig', Probe.NumberTexts());
        Observer.Expect('ReturnValueDec', '343 of 343 rejected');
        Observer.Expect('ReturnValueInt', '343 of 343 rejected');
        Observer.Expect('ReturnValueBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_ArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'ArrayElementDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ArrayElementInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ArrayElementBig', Probe.NumberTexts());
        Observer.Expect('ArrayElementDec', '343 of 343 rejected');
        Observer.Expect('ArrayElementInt', '343 of 343 rejected');
        Observer.Expect('ArrayElementBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_GlobalArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'GlobalArrayElementDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalArrayElementInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalArrayElementBig', Probe.NumberTexts());
        Observer.Expect('GlobalArrayElementDec', '343 of 343 rejected');
        Observer.Expect('GlobalArrayElementInt', '343 of 343 rejected');
        Observer.Expect('GlobalArrayElementBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_Field()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'FieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldBig', Probe.NumberTexts());
        Observer.Expect('FieldDec', '343 of 343 rejected');
        Observer.Expect('FieldInt', '343 of 343 rejected');
        Observer.Expect('FieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_GlobalRecordField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'GlobalRecordFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalRecordFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalRecordFieldBig', Probe.NumberTexts());
        Observer.Expect('GlobalRecordFieldDec', '343 of 343 rejected');
        Observer.Expect('GlobalRecordFieldInt', '343 of 343 rejected');
        Observer.Expect('GlobalRecordFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_RecordArrayField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'RecordArrayFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'RecordArrayFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'RecordArrayFieldBig', Probe.NumberTexts());
        Observer.Expect('RecordArrayFieldDec', '343 of 343 rejected');
        Observer.Expect('RecordArrayFieldInt', '343 of 343 rejected');
        Observer.Expect('RecordArrayFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_TempField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'TempFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'TempFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'TempFieldBig', Probe.NumberTexts());
        Observer.Expect('TempFieldDec', '343 of 343 rejected');
        Observer.Expect('TempFieldInt', '343 of 343 rejected');
        Observer.Expect('TempFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_VarRecordField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'VarRecordFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarRecordFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarRecordFieldBig', Probe.NumberTexts());
        Observer.Expect('VarRecordFieldDec', '343 of 343 rejected');
        Observer.Expect('VarRecordFieldInt', '343 of 343 rejected');
        Observer.Expect('VarRecordFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_ValueRecordField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'ValueRecordFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ValueRecordFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ValueRecordFieldBig', Probe.NumberTexts());
        Observer.Expect('ValueRecordFieldDec', '343 of 343 rejected');
        Observer.Expect('ValueRecordFieldInt', '343 of 343 rejected');
        Observer.Expect('ValueRecordFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_ExtensionField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'ExtensionFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ExtensionFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'ExtensionFieldBig', Probe.NumberTexts());
        Observer.Expect('ExtensionFieldDec', '343 of 343 rejected');
        Observer.Expect('ExtensionFieldInt', '343 of 343 rejected');
        Observer.Expect('ExtensionFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_OwnTableField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'OwnTableFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'OwnTableFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'OwnTableFieldBig', Probe.NumberTexts());
        Observer.Expect('OwnTableFieldDec', '343 of 343 rejected');
        Observer.Expect('OwnTableFieldInt', '343 of 343 rejected');
        Observer.Expect('OwnTableFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_OwnTableRecField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'OwnTableRecFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'OwnTableRecFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'OwnTableRecFieldBig', Probe.NumberTexts());
        Observer.Expect('OwnTableRecFieldDec', '343 of 343 rejected');
        Observer.Expect('OwnTableRecFieldInt', '343 of 343 rejected');
        Observer.Expect('OwnTableRecFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_VarArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'VarArrayElementDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarArrayElementInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'VarArrayElementBig', Probe.NumberTexts());
        Observer.Expect('VarArrayElementDec', '343 of 343 rejected');
        Observer.Expect('VarArrayElementInt', '343 of 343 rejected');
        Observer.Expect('VarArrayElementBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_FieldRef()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'FieldRefDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefBig', Probe.NumberTexts());
        Observer.Expect('FieldRefDec', '343 of 343 rejected');
        Observer.Expect('FieldRefInt', '343 of 343 rejected');
        Observer.Expect('FieldRefBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_FieldRefVarParam()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'FieldRefVarParamDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefVarParamInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefVarParamBig', Probe.NumberTexts());
        Observer.Expect('FieldRefVarParamDec', '343 of 343 rejected');
        Observer.Expect('FieldRefVarParamInt', '343 of 343 rejected');
        Observer.Expect('FieldRefVarParamBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_GlobalFieldRef()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'GlobalFieldRefDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalFieldRefInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'GlobalFieldRefBig', Probe.NumberTexts());
        Observer.Expect('GlobalFieldRefDec', '343 of 343 rejected');
        Observer.Expect('GlobalFieldRefInt', '343 of 343 rejected');
        Observer.Expect('GlobalFieldRefBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure NumberTexts_FieldRefExtensionField()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
    begin
        Probe.CountRejected(Observer, 'FieldRefExtensionFieldDec', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefExtensionFieldInt', Probe.NumberTexts());
        Probe.CountRejected(Observer, 'FieldRefExtensionFieldBig', Probe.NumberTexts());
        Observer.Expect('FieldRefExtensionFieldDec', '343 of 343 rejected');
        Observer.Expect('FieldRefExtensionFieldInt', '343 of 343 rejected');
        Observer.Expect('FieldRefExtensionFieldBig', '343 of 343 rejected');
        Observer.Verify();
    end;

    // The control: the same count with a number among the texts.
    [Test]
    procedure NumberTexts_ControlWithANumber()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT ECF Probe";
        List: List of [Text];
    begin
        List.AddRange('<5', '5', '*');
        Probe.CountRejected(Observer, 'LocalDec', List);
        Probe.CountRejected(Observer, 'GlobalInt', List);
        Probe.CountRejected(Observer, 'FieldRefBig', List);
        Observer.Expect('LocalDec', '2 of 3 rejected; 5 gives Yes 5 [|] Yes 5 [earlier] ok');
        Observer.Expect('GlobalInt', '2 of 3 rejected; 5 gives Yes 5 [|] Yes 5 [earlier] ok');
        Observer.Expect('FieldRefBig', '2 of 3 rejected; 5 gives Yes 5 [|] Yes 5 [earlier] ok');
        Observer.Verify();
    end;
}
