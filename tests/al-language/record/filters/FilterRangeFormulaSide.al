// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-entering-criteria-in-filters
// Scope: in-scope. SetFilter and FieldRef.SetFilter with a range one side of which is a bracketed date formula and the
//   other side empty ('..<+CM-3D>', '..<-1D>', '<-1D>..'), on Date, DateTime, Text and Integer fields; controls: the
//   formula alone and a formula on both sides of the range.
// Fixtures used: Probe Observer (codeunit 69160); own objects table 82985 "RFF Row", codeunit 82985 "Filter Range Formula Side"
// Probe: from al-runner issue 8213 (neighbor of FilterDotsOnlyTypes.al, which pins a lone '..'). A filter text that is
//   built from parts can reach SetFilter with a bracketed date formula next to an empty side of a range (a mutation
//   that skips the step turning the formula into a date produces it). What does BC do with that input?
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three); Record.SetFilter and
//   FieldRef.SetFilter answer the same in every case:
//   - Date field, '..<+CM-3D>' and '..<-1D>': error 'The right side of a range ('..') must be a value or empty.', code
//     Filter:CSide; '<-1D>..': error 'An error occurred while interpreting the filter: Did not expect '>'.' (its first line).
//   - DateTime and Integer fields, '..<+CM-3D>': error 'The value "+CM-3D" can't be evaluated into type <type>.'.
//   - Text field, '..<+CM-3D>': the right-side error.
//   - Controls on the Date field: '<+CM-3D>' and '<-CM>..<+CM>' are accepted (no error).
//   Only the first line of each error is compared; the error texts name this file's field and table. The accepted
//   filters are not compared as text: their dates depend on WorkDate and the session's date format.
// Observe round: the tests Date_FormulaAlone_Control_RangeMinMax, Date_FormulaBothSides_Control_RangeMinMax,
//   DateTime_FormulaLeft_EmptyRight, Text_FormulaLeft_EmptyRight and Integer_FormulaLeft_EmptyRight end with Observer.Finish()
//   and fail on purpose; the next commit asserts their readings. The two RangeMinMax tests read GetRangeMin and GetRangeMax
//   (format 9) of the accepted filters under the work date 2024-02-10, far from the day of any run, and the distance of each in
//   days to Today(). So the readings show which dates the formulas become and whether BC counts them from WorkDate or Today().
// BC versions: 27, 28, 29 by CI
table 82985 "RFF Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; D; Date) { }
        field(3; DT; DateTime) { }
        field(4; Txt; Text[250]) { }
        field(5; Num; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82985 "Filter Range Formula Side"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Range: Text;
        Distance: Text;

    [TryFunction]
    local procedure TryRecord(FieldNo: Integer; Filter: Text)
    var
        Row: Record "RFF Row" temporary;
    begin
        case FieldNo of
            2:
                Row.SetFilter(D, Filter);
            3:
                Row.SetFilter(DT, Filter);
            4:
                Row.SetFilter(Txt, Filter);
            5:
                Row.SetFilter(Num, Filter);
        end;
    end;

    [TryFunction]
    local procedure TryFieldRef(FieldNo: Integer; Filter: Text)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"RFF Row", true);
        RecRef.Field(FieldNo).SetFilter(Filter);
    end;

    local procedure SetRangeTexts(MinDate: Date; MaxDate: Date)
    begin
        Range := Format(MinDate, 0, 9) + ' to ' + Format(MaxDate, 0, 9);
        Distance := Format(MinDate - Today(), 0, 9) + ' to ' + Format(MaxDate - Today(), 0, 9);
    end;

    [TryFunction]
    local procedure TryRecordRange(Filter: Text)
    var
        Row: Record "RFF Row" temporary;
    begin
        Row.SetFilter(D, Filter);
        SetRangeTexts(Row.GetRangeMin(D), Row.GetRangeMax(D));
    end;

    [TryFunction]
    local procedure TryFieldRefRange(Filter: Text)
    var
        RecRef: RecordRef;
        FRef: FieldRef;
        MinDate: Date;
        MaxDate: Date;
    begin
        RecRef.Open(Database::"RFF Row", true);
        FRef := RecRef.Field(2);
        FRef.SetFilter(Filter);
        MinDate := FRef.GetRangeMin();
        MaxDate := FRef.GetRangeMax();
        SetRangeTexts(MinDate, MaxDate);
    end;

    local procedure ObserveRange(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean)
    begin
        if not Ok then begin
            Observer.Observe(Name, Outcome(false));
            exit;
        end;
        Observer.Observe(Name, Range);
        Observer.Observe(Name + '|days from today', Distance);
    end;

    local procedure ObserveRangeMinMax(Filter: Text)
    var
        Observer: Codeunit "Probe Observer";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        WorkDate(20240210D);
        ClearLastError();
        ObserveRange(Observer, 'record', TryRecordRange(Filter));
        ClearLastError();
        ObserveRange(Observer, 'fieldref', TryFieldRefRange(Filter));
        WorkDate(SavedWorkDate);
        Observer.Finish();
    end;

    local procedure ObserveOnly(FieldNo: Integer; Filter: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        Observer.Observe('record', Outcome(TryRecord(FieldNo, Filter)));
        ClearLastError();
        Observer.Observe('fieldref', Outcome(TryFieldRef(FieldNo, Filter)));
        Observer.Finish();
    end;

    local procedure FirstLine(T: Text): Text
    var
        P: Integer;
    begin
        // BC ends the first line of the '<-1D>..' text with '\\' (two line breaks in an AL message) and a link.
        P := StrPos(T, '\');
        if P = 0 then
            exit(T);
        exit(CopyStr(T, 1, P - 1));
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit('error:' + FirstLine(GetLastErrorText()) + '|' + GetLastErrorCode());
    end;

    local procedure Check(FieldNo: Integer; Filter: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        Observer.Observe('record', Outcome(TryRecord(FieldNo, Filter)));
        ClearLastError();
        Observer.Observe('fieldref', Outcome(TryFieldRef(FieldNo, Filter)));
        Observer.Expect('record', Expected);
        Observer.Expect('fieldref', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure Date_EmptyLeft_FormulaRight()
    begin
        Check(2, '..<+CM-3D>', 'error:The filter "..<+CM-3D>" is not valid for the D field on the RFF Row table. The right side of a range (''..'') must be a value or empty.|Filter:CSide');
    end;

    [Test]
    procedure Date_EmptyLeft_NegativeFormulaRight()
    begin
        Check(2, '..<-1D>', 'error:The filter "..<-1D>" is not valid for the D field on the RFF Row table. The right side of a range (''..'') must be a value or empty.|Filter:CSide');
    end;

    [Test]
    procedure Date_FormulaLeft_EmptyRight()
    begin
        Check(2, '<-1D>..', 'error:The filter "<-1D>.." is not valid for the D field on the RFF Row table. An error occurred while interpreting the filter: Did not expect ''>''.|Filter:CSide');
    end;

    [Test]
    procedure DateTime_EmptyLeft_FormulaRight()
    begin
        Check(3, '..<+CM-3D>', 'error:The filter "..<+CM-3D>" is not valid for the DT field on the RFF Row table. The value "+CM-3D" can''t be evaluated into type DateTime.|Filter:CSide');
    end;

    [Test]
    procedure Text_EmptyLeft_FormulaRight()
    begin
        Check(4, '..<+CM-3D>', 'error:The filter "..<+CM-3D>" is not valid for the Txt field on the RFF Row table. The right side of a range (''..'') must be a value or empty.|Filter:CSide');
    end;

    [Test]
    procedure Integer_EmptyLeft_FormulaRight()
    begin
        Check(5, '..<+CM-3D>', 'error:The filter "..<+CM-3D>" is not valid for the Num field on the RFF Row table. The value "+CM-3D" can''t be evaluated into type Integer.|Filter:CSide');
    end;

    [Test]
    procedure Date_FormulaAlone_Control()
    begin
        Check(2, '<+CM-3D>', 'ok');
    end;

    [Test]
    procedure Date_FormulaBothSides_Control()
    begin
        Check(2, '<-CM>..<+CM>', 'ok');
    end;

    [Test]
    procedure Date_FormulaAlone_Control_RangeMinMax()
    begin
        ObserveRangeMinMax('<+CM-3D>');
    end;

    [Test]
    procedure Date_FormulaBothSides_Control_RangeMinMax()
    begin
        ObserveRangeMinMax('<-CM>..<+CM>');
    end;

    [Test]
    procedure DateTime_FormulaLeft_EmptyRight()
    begin
        ObserveOnly(3, '<-1D>..');
    end;

    [Test]
    procedure Text_FormulaLeft_EmptyRight()
    begin
        ObserveOnly(4, '<-1D>..');
    end;

    [Test]
    procedure Integer_FormulaLeft_EmptyRight()
    begin
        ObserveOnly(5, '<-1D>..');
    end;
}
