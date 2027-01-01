// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 67806 and 67807, test codeunit 67808
// local object: the TableRelation definitions are what the tests measure.
// Probe (al-runner issue 12766).
// Area: the result of Record.Validate, with the error code and text, when a where() condition of the relation names the related field
//   itself with a constant: where(Code = const('ZZZ')) and where(Code = filter('ZZZ')), plain and in the else arm of a conditional
//   relation. Values: one with a target row and one without, both other than the constant; the constant with and without a target
//   row; blank. Related table: primary key (Code).
// Result on BC 27.5, 28.5 and 29.0, the same for all three shapes: only the constant with its target row, and blank, are accepted; the other
//   measured values (with and without a target row) fail with DB:PrimRecordNotFound and the text "... contains a value (X) that cannot be found in the related table ...".
// BC versions: 27, 28, 29 by CI

table 67806 "REC SC Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 67807 "REC SC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; PlainConst; Code[20]) { TableRelation = "REC SC Target"."Code" where("Code" = const('ZZZ')); }
        field(4; PlainFilter; Code[20]) { TableRelation = "REC SC Target"."Code" where("Code" = filter('ZZZ')); }
        field(5; ElseConst; Code[20])
        {
            TableRelation = if (Kind = const('A')) "REC SC Target"."Code" else "REC SC Target"."Code" where("Code" = const('ZZZ'));
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 67808 "LT Relation Where Self Const"
{
    Subtype = Test;

    // CLAIM: plain where(Code = const('ZZZ')): Validate accepts only the constant with its target row, and blank; the other measured values fail with DB:PrimRecordNotFound.
    [Test]
    procedure Record_Validate_WhereSelfPlainConst_OtherValuesFailWithPrimRecordNotFound()
    begin
        Initialize();
        Measure(3, 'PlainConst');
    end;

    // CLAIM: plain where(Code = filter('ZZZ')): Validate accepts only the constant with its target row, and blank; the other measured values fail with DB:PrimRecordNotFound.
    [Test]
    procedure Record_Validate_WhereSelfPlainFilter_OtherValuesFailWithPrimRecordNotFound()
    begin
        Initialize();
        Measure(4, 'PlainFilter');
    end;

    // CLAIM: where(Code = const('ZZZ')) in an else arm: Validate accepts only the constant with its target row, and blank; the other measured values fail with DB:PrimRecordNotFound.
    [Test]
    procedure Record_Validate_WhereSelfElseArmConst_OtherValuesFailWithPrimRecordNotFound()
    begin
        Initialize();
        Measure(5, 'ElseConst');
    end;

    local procedure Initialize()
    var
        Target: Record "REC SC Target";
        Line: Record "REC SC Line";
    begin
        Target.DeleteAll();
        Line.DeleteAll();
        ClearLastError();
    end;

    local procedure Measure(FieldNo: Integer; FieldName: Text)
    var
        Obs: Codeunit "Probe Observer";
    begin
        Seed(true);
        Cells(Obs, FieldNo, 'ZZZ row: ');
        ExpectError(Obs, 'ZZZ row: AAA', FieldName, 'AAA');
        ExpectError(Obs, 'ZZZ row: NOPE', FieldName, 'NOPE');
        Obs.Expect('ZZZ row: ZZZ', 'ok');
        Obs.Expect('ZZZ row: blank', 'ok');

        Seed(false);
        Cells(Obs, FieldNo, 'no ZZZ row: ');
        ExpectError(Obs, 'no ZZZ row: AAA', FieldName, 'AAA');
        ExpectError(Obs, 'no ZZZ row: NOPE', FieldName, 'NOPE');
        ExpectError(Obs, 'no ZZZ row: ZZZ', FieldName, 'ZZZ');
        Obs.Expect('no ZZZ row: blank', 'ok');
        Obs.Verify();
    end;

    local procedure ExpectError(var Obs: Codeunit "Probe Observer"; Name: Text; FieldName: Text; Value: Text)
    var
        NotFoundTxt: Label 'The field %1 of table REC SC Line contains a value (%2) that cannot be found in the related table (REC SC Target).', Locked = true;
    begin
        Obs.Expect(Name + '|text', StrSubstNo(NotFoundTxt, FieldName, Value));
        Obs.Expect(Name + '|code', 'DB:PrimRecordNotFound');
    end;

    local procedure Seed(WithConstantRow: Boolean)
    var
        Target: Record "REC SC Target";
    begin
        Target.DeleteAll();
        Target.Code := 'AAA';
        Target.Insert();
        if WithConstantRow then begin
            Target.Code := 'ZZZ';
            Target.Insert();
        end;
    end;

    local procedure Cells(var Obs: Codeunit "Probe Observer"; FieldNo: Integer; Prefix: Text)
    begin
        Cell(Obs, Prefix + 'AAA', FieldNo, 'AAA');
        Cell(Obs, Prefix + 'NOPE', FieldNo, 'NOPE');
        Cell(Obs, Prefix + 'ZZZ', FieldNo, 'ZZZ');
        Cell(Obs, Prefix + 'blank', FieldNo, '');
    end;

    local procedure Cell(var Obs: Codeunit "Probe Observer"; Name: Text; FieldNo: Integer; Value: Code[20])
    var
        Line: Record "REC SC Line";
    begin
        ClearLastError();
        if TryValidate(Line, FieldNo, Value) then
            Obs.Observe(Name, 'ok')
        else
            Obs.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryValidate(var Line: Record "REC SC Line"; FieldNo: Integer; Value: Code[20])
    begin
        case FieldNo of
            3:
                Line.Validate(PlainConst, Value);
            4:
                Line.Validate(PlainFilter, Value);
            5:
                Line.Validate(ElseConst, Value);
        end;
    end;
}
