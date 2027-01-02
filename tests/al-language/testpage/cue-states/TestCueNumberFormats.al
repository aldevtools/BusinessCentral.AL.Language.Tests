// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-value-method (and AsInteger, AsDecimal, AsBoolean, AsDate, AssertEquals)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: tables 70162 and 70163 and page 70164 of TestCueWithoutRow.al; BC versions: 27.5+
//
// Area: what an Integer and a Decimal in a cuegroup of a Card with BlankZero, BlankNumbers, DecimalPlaces or AutoFormatType, on the
// control or on its table field, and an Option with a long ordinal answer on a stored row, where a cue shows `999+` for a long Integer;
// and AsDate of whole numbers.
// Result: an Integer or an ordinal of more than three characters shows `999+` and a shorter one itself, also 0 and negative ones, whatever
// the blank properties say. A Decimal shows its decimal places and never `999+`. AsDate of an Integer, in and outside a cuegroup, and of
// an Option in a cuegroup: 0 a blank date, 1 and 2 0001-01-02, 999 to 693596 the date half that many days
// after the year 1 began, and a negative number and 3 to 367 raise DateInvalid. Outside a cuegroup AsDate of an Option whose ordinal has no member is blank, and AsInteger 0.
// local object: page 70168 shows an Option whose stored ordinal has no member
page 70168 "TP Cue State Option"
{
    PageType = Card;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(OptCue; Rec.OptValue) { }
                field(IntCue; Rec.IntValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(OptWide; Rec.OptValue) { }
            }
            group(General)
            {
                field(OptPlain; Rec.OptValue) { }
                field(IntPlain; Rec.IntValue) { }
            }
        }
    }
}

codeunit 70165 "TP Cue Number Formats"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "TP Cue State Row";
        Line: Record "TP Cue State Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Store(IntValue: Integer; DecValue: Decimal)
    var
        Row: Record "TP Cue State Row";
        Line: Record "TP Cue State Line";
    begin
        Row."No." := 'R1';
        Row.IntValue := IntValue;
        Row.IntBlankZero := IntValue;
        Row.IntBlankNeg := IntValue;
        Row.TextValue := 'Alpha';
        Row.DecValue := DecValue;
        Row.DecPlaces := DecValue;
        Row.DecAuto := DecValue;
        Row.OptValue := IntValue;
        Row.Insert();
        Line."Row No." := 'R1';
        Line."Line No." := 1;
        Line.Name := 'Beta';
        Line.Amount := DecValue;
        Line.Insert();
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    // Value of an Integer field that stores 5, for each number format.
    [Test]
    procedure Integer_5_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(5, 0);
        Pg.OpenView();
        CheckCard(Pg, 1,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '5');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_5_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(5, 0);
        Pg.OpenView();
        CheckCard(Pg, 16,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '5');
        Pg.Close();
    end;

    // AssertEquals of 5 and of an empty text on the same controls.
    [Test]
    procedure Integer_5_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(5, 0);
        Pg.OpenView();
        CheckCard(Pg, 31,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''5''');
        Pg.Close();
    end;

    // Value of an Integer field that stores 0, for each number format.
    [Test]
    procedure Integer_0_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 61,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '0');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_0_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 76,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '0');
        Pg.Close();
    end;

    // AssertEquals of 0 and of an empty text on the same controls.
    [Test]
    procedure Integer_0_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 91,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''0''');
        Pg.Close();
    end;

    // Value of an Integer field that stores -5, for each number format.
    [Test]
    procedure Integer_Minus5_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-5, 0);
        Pg.OpenView();
        CheckCard(Pg, 121,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '-5');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_Minus5_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-5, 0);
        Pg.OpenView();
        CheckCard(Pg, 136,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '-5');
        Pg.Close();
    end;

    // AssertEquals of -5 and of an empty text on the same controls.
    [Test]
    procedure Integer_Minus5_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-5, 0);
        Pg.OpenView();
        CheckCard(Pg, 151,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''-5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''-5''');
        Pg.Close();
    end;

    // Value of an Integer field that stores 999, for each number format.
    [Test]
    procedure Integer_999_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(999, 0);
        Pg.OpenView();
        CheckCard(Pg, 181,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '999');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_999_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(999, 0);
        Pg.OpenView();
        CheckCard(Pg, 196,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '999');
        Pg.Close();
    end;

    // AssertEquals of 999 and of an empty text on the same controls.
    [Test]
    procedure Integer_999_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(999, 0);
        Pg.OpenView();
        CheckCard(Pg, 211,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''999''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''999''');
        Pg.Close();
    end;

    // Value of an Integer field that stores 1000, for each number format.
    [Test]
    procedure Integer_1000_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 241,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '999+');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_1000_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 256,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '1000');
        Pg.Close();
    end;

    // AssertEquals of 1000 and of an empty text on the same controls.
    [Test]
    procedure Integer_1000_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 271,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''999+''');
        Pg.Close();
    end;

    // Value of an Integer field that stores -100, for each number format.
    [Test]
    procedure Integer_Minus100_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-100, 0);
        Pg.OpenView();
        CheckCard(Pg, 301,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '999+');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_Minus100_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-100, 0);
        Pg.OpenView();
        CheckCard(Pg, 316,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '-100');
        Pg.Close();
    end;

    // AssertEquals of -100 and of an empty text on the same controls.
    [Test]
    procedure Integer_Minus100_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-100, 0);
        Pg.OpenView();
        CheckCard(Pg, 331,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''999+''');
        Pg.Close();
    end;

    // Value of an Integer field that stores -1000, for each number format.
    [Test]
    procedure Integer_Minus1000_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 361,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '999+');
        Pg.Close();
    end;

    // AsInteger of the same controls.
    [Test]
    procedure Integer_Minus1000_AsInteger()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 376,
            'IntValue|FieldBlankZero|FieldBlankNeg|CtlBlankZero|CtlDontBlank|CtlNumsZero|CtlNumsNeg|CtlNumsPos|CtlNumsNegZero|CtlNumsZeroPos|' +
            'CtlIntAuto10|ExtInt|WideInt|WideBlankZero|WideNumsNeg',
            '-1000');
        Pg.Close();
    end;

    // AssertEquals of -1000 and of an empty text on the same controls.
    [Test]
    procedure Integer_Minus1000_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(-1000, 0);
        Pg.OpenView();
        CheckCard(Pg, 391,
            'IntValue_Stored|IntValue_Blank|FieldBlankZero_Stored|FieldBlankZero_Blank|FieldBlankNeg_Stored|FieldBlankNeg_Blank|' +
            'CtlBlankZero_Stored|CtlBlankZero_Blank|CtlDontBlank_Stored|CtlDontBlank_Blank|CtlNumsZero_Stored|CtlNumsZero_Blank|' +
            'CtlNumsNeg_Stored|CtlNumsNeg_Blank|CtlNumsPos_Stored|CtlNumsPos_Blank|CtlNumsNegZero_Stored|CtlNumsNegZero_Blank|' +
            'CtlNumsZeroPos_Stored|CtlNumsZeroPos_Blank|CtlIntAuto10_Stored|CtlIntAuto10_Blank|ExtInt_Stored|ExtInt_Blank|WideInt_Stored|' +
            'WideInt_Blank|WideBlankZero_Stored|WideBlankZero_Blank|WideNumsNeg_Stored|WideNumsNeg_Blank',
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntValue Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: FieldBlankNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDontBlank Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNeg Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsNegZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlNumsZeroPos Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: CtlIntAuto10 Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: ExtInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideInt Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideBlankZero Expected = '''', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = ''-1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideNumsNeg Expected = '''', Actual = ''999+''');
        Pg.Close();
    end;

    // Value of a Decimal field that stores 1.5, for each number format.
    [Test]
    procedure Decimal_1p5_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1.5);
        Pg.OpenView();
        CheckCard(Pg, 421,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '1.50|1.500|1.500|1.50|1.50|1.5|1.50|1.500');
        Pg.Close();
    end;

    // AsDecimal of the same controls.
    [Test]
    procedure Decimal_1p5_AsDecimal()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1.5);
        Pg.OpenView();
        CheckCard(Pg, 429,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '1.5');
        Pg.Close();
    end;

    // AssertEquals of 1.5 and of an empty text on the same controls.
    [Test]
    procedure Decimal_1p5_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1.5);
        Pg.OpenView();
        CheckCard(Pg, 437,
            'DecValue_Stored|DecValue_Blank|FieldPlaces_Stored|FieldPlaces_Blank|CtlPlaces_Stored|CtlPlaces_Blank|FieldAuto_Stored|' +
            'FieldAuto_Blank|CtlAuto1_Stored|CtlAuto1_Blank|CtlAuto10_Stored|CtlAuto10_Blank|CtlDecBlank_Stored|CtlDecBlank_Blank|' +
            'WidePlaces_Stored|WidePlaces_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: DecValue Expected = '''', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldPlaces Expected = '''', Actual = ''1.500''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlPlaces Expected = '''', Actual = ''1.500''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldAuto Expected = '''', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto1 Expected = '''', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto10 Expected = '''', Actual = ''1.5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDecBlank Expected = '''', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WidePlaces Expected = '''', Actual = ''1.500''');
        Pg.Close();
    end;

    // Value of a Decimal field that stores 0, for each number format.
    [Test]
    procedure Decimal_0_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 453,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '0.00|0.000|0.000|0.00|0.00|0.0|0.00|0.000');
        Pg.Close();
    end;

    // AsDecimal of the same controls.
    [Test]
    procedure Decimal_0_AsDecimal()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 461,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '0');
        Pg.Close();
    end;

    // AssertEquals of 0 and of an empty text on the same controls.
    [Test]
    procedure Decimal_0_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckCard(Pg, 469,
            'DecValue_Stored|DecValue_Blank|FieldPlaces_Stored|FieldPlaces_Blank|CtlPlaces_Stored|CtlPlaces_Blank|FieldAuto_Stored|' +
            'FieldAuto_Blank|CtlAuto1_Stored|CtlAuto1_Blank|CtlAuto10_Stored|CtlAuto10_Blank|CtlDecBlank_Stored|CtlDecBlank_Blank|' +
            'WidePlaces_Stored|WidePlaces_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: DecValue Expected = '''', Actual = ''0.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldPlaces Expected = '''', Actual = ''0.000''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlPlaces Expected = '''', Actual = ''0.000''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldAuto Expected = '''', Actual = ''0.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto1 Expected = '''', Actual = ''0.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto10 Expected = '''', Actual = ''0.0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDecBlank Expected = '''', Actual = ''0.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WidePlaces Expected = '''', Actual = ''0.000''');
        Pg.Close();
    end;

    // Value of a Decimal field that stores 1234.5, for each number format.
    [Test]
    procedure Decimal_1234p5_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1234.5);
        Pg.OpenView();
        CheckCard(Pg, 485,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '1,234.50|1,234.500|1,234.500|1,234.50|1,234.50|1,234.5|1,234.50|1,234.500');
        Pg.Close();
    end;

    // AsDecimal of the same controls.
    [Test]
    procedure Decimal_1234p5_AsDecimal()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1234.5);
        Pg.OpenView();
        CheckCard(Pg, 493,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '1234.5');
        Pg.Close();
    end;

    // AssertEquals of 1234.5 and of an empty text on the same controls.
    [Test]
    procedure Decimal_1234p5_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, 1234.5);
        Pg.OpenView();
        CheckCard(Pg, 501,
            'DecValue_Stored|DecValue_Blank|FieldPlaces_Stored|FieldPlaces_Blank|CtlPlaces_Stored|CtlPlaces_Blank|FieldAuto_Stored|' +
            'FieldAuto_Blank|CtlAuto1_Stored|CtlAuto1_Blank|CtlAuto10_Stored|CtlAuto10_Blank|CtlDecBlank_Stored|CtlDecBlank_Blank|' +
            'WidePlaces_Stored|WidePlaces_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: DecValue Expected = '''', Actual = ''1,234.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldPlaces Expected = '''', Actual = ''1,234.500''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlPlaces Expected = '''', Actual = ''1,234.500''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldAuto Expected = '''', Actual = ''1,234.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto1 Expected = '''', Actual = ''1,234.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto10 Expected = '''', Actual = ''1,234.5''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDecBlank Expected = '''', Actual = ''1,234.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WidePlaces Expected = '''', Actual = ''1,234.500''');
        Pg.Close();
    end;

    // Value of a Decimal field that stores -1000, for each number format.
    [Test]
    procedure Decimal_Minus1000_Value()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, -1000);
        Pg.OpenView();
        CheckCard(Pg, 517,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '-1,000.00|-1,000.000|-1,000.000|-1,000.00|-1,000.00|-1,000.0|-1,000.00|-1,000.000');
        Pg.Close();
    end;

    // AsDecimal of the same controls.
    [Test]
    procedure Decimal_Minus1000_AsDecimal()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, -1000);
        Pg.OpenView();
        CheckCard(Pg, 525,
            'DecValue|FieldPlaces|CtlPlaces|FieldAuto|CtlAuto1|CtlAuto10|CtlDecBlank|WidePlaces',
            '-1000');
        Pg.Close();
    end;

    // AssertEquals of -1000 and of an empty text on the same controls.
    [Test]
    procedure Decimal_Minus1000_AssertEquals()
    var
        Pg: TestPage "TP Cue State Card";
    begin
        Initialize();
        Store(0, -1000);
        Pg.OpenView();
        CheckCard(Pg, 533,
            'DecValue_Stored|DecValue_Blank|FieldPlaces_Stored|FieldPlaces_Blank|CtlPlaces_Stored|CtlPlaces_Blank|FieldAuto_Stored|' +
            'FieldAuto_Blank|CtlAuto1_Stored|CtlAuto1_Blank|CtlAuto10_Stored|CtlAuto10_Blank|CtlDecBlank_Stored|CtlDecBlank_Blank|' +
            'WidePlaces_Stored|WidePlaces_Blank',
            'equal|error TestAssertEquals: AssertEquals for Field: DecValue Expected = '''', Actual = ''-1,000.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldPlaces Expected = '''', Actual = ''-1,000.000''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlPlaces Expected = '''', Actual = ''-1,000.000''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: FieldAuto Expected = '''', Actual = ''-1,000.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto1 Expected = '''', Actual = ''-1,000.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlAuto10 Expected = '''', Actual = ''-1,000.0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: CtlDecBlank Expected = '''', Actual = ''-1,000.00''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WidePlaces Expected = '''', Actual = ''-1,000.000''');
        Pg.Close();
    end;

    // An Option field without a member for its ordinal 1, in a cuegroup, a wide cuegroup and a group.
    [Test]
    procedure Option_1_Reads()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(1, 0);
        Pg.OpenView();
        CheckOption(Pg, 1,
            'OptCue|OptCue_AsInteger|OptCue_Number|OptCue_Text|OptCue_Short|OptWide|OptWide_AsInteger|OptWide_Number|OptWide_Text|OptWide_Short|' +
            'OptPlain|OptPlain_AsInteger|OptPlain_Number|OptPlain_Text|OptPlain_Short',
            '1|1|equal|equal|error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''999+'', Actual = ''1''|1|1|equal|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''999+'', Actual = ''1''|One|1|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptPlain Expected = ''1'', Actual = ''One''|' +
            'error TestAssertEquals: AssertEquals for Field: OptPlain Expected = ''999+'', Actual = ''One''');
        Pg.Close();
    end;

    // An Option field without a member for its ordinal 999, in a cuegroup, a wide cuegroup and a group.
    [Test]
    procedure Option_999_Reads()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(999, 0);
        Pg.OpenView();
        CheckOption(Pg, 16,
            'OptCue|OptCue_AsInteger|OptCue_Number|OptCue_Text|OptCue_Short|OptWide|OptWide_AsInteger|OptWide_Number|OptWide_Text|OptWide_Short|' +
            'OptPlain|OptPlain_AsInteger|OptPlain_Number|OptPlain_Text|OptPlain_Short',
            '999|999|equal|equal|error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''999+'', Actual = ''999''|999|999|equal|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''999+'', Actual = ''999''|999|0|equal|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptPlain Expected = ''999+'', Actual = ''999''');
        Pg.Close();
    end;

    // An Option field without a member for its ordinal 1000, in a cuegroup, a wide cuegroup and a group.
    [Test]
    procedure Option_1000_Reads()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckOption(Pg, 31,
            'OptCue|OptCue_AsInteger|OptCue_Number|OptCue_Text|OptCue_Short|OptWide|OptWide_AsInteger|OptWide_Number|OptWide_Text|OptWide_Short|' +
            'OptPlain|OptPlain_AsInteger|OptPlain_Number|OptPlain_Text|OptPlain_Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''1000'', Actual = ''999+''|equal|999+|1000|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''1000'', Actual = ''999+''|equal|1000|0|equal|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptPlain Expected = ''999+'', Actual = ''1000''');
        Pg.Close();
    end;

    // An Option field without a member for its ordinal -100, in a cuegroup, a wide cuegroup and a group.
    [Test]
    procedure Option_Minus100_Reads()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(-100, 0);
        Pg.OpenView();
        CheckOption(Pg, 46,
            'OptCue|OptCue_AsInteger|OptCue_Number|OptCue_Text|OptCue_Short|OptWide|OptWide_AsInteger|OptWide_Number|OptWide_Text|OptWide_Short|' +
            'OptPlain|OptPlain_AsInteger|OptPlain_Number|OptPlain_Text|OptPlain_Short',
            '999+|-100|error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: OptCue Expected = ''-100'', Actual = ''999+''|equal|999+|-100|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''-100'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: OptWide Expected = ''-100'', Actual = ''999+''|equal|-100|0|equal|equal|' +
            'error TestAssertEquals: AssertEquals for Field: OptPlain Expected = ''999+'', Actual = ''-100''');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store -1, in a cuegroup and in a group.
    [Test]
    procedure AsDate_Minus1()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(-1, 0);
        Pg.OpenView();
        CheckOption(Pg, 61,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 0, in a cuegroup and in a group.
    [Test]
    procedure AsDate_0()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(0, 0);
        Pg.OpenView();
        CheckOption(Pg, 65,
            'IntCue|IntPlain|OptCue|OptPlain',
            '');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 1, in a cuegroup and in a group.
    [Test]
    procedure AsDate_1()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(1, 0);
        Pg.OpenView();
        CheckOption(Pg, 69,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0001-01-02');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 2, in a cuegroup and in a group.
    [Test]
    procedure AsDate_2()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(2, 0);
        Pg.OpenView();
        CheckOption(Pg, 73,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0001-01-02|0001-01-02|0001-01-02|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 3, in a cuegroup and in a group.
    [Test]
    procedure AsDate_3()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(3, 0);
        Pg.OpenView();
        CheckOption(Pg, 77,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 4, in a cuegroup and in a group.
    [Test]
    procedure AsDate_4()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(4, 0);
        Pg.OpenView();
        CheckOption(Pg, 81,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 5, in a cuegroup and in a group.
    [Test]
    procedure AsDate_5()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(5, 0);
        Pg.OpenView();
        CheckOption(Pg, 85,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 6, in a cuegroup and in a group.
    [Test]
    procedure AsDate_6()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(6, 0);
        Pg.OpenView();
        CheckOption(Pg, 89,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 7, in a cuegroup and in a group.
    [Test]
    procedure AsDate_7()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(7, 0);
        Pg.OpenView();
        CheckOption(Pg, 93,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 31, in a cuegroup and in a group.
    [Test]
    procedure AsDate_31()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(31, 0);
        Pg.OpenView();
        CheckOption(Pg, 97,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 32, in a cuegroup and in a group.
    [Test]
    procedure AsDate_32()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(32, 0);
        Pg.OpenView();
        CheckOption(Pg, 101,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 59, in a cuegroup and in a group.
    [Test]
    procedure AsDate_59()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(59, 0);
        Pg.OpenView();
        CheckOption(Pg, 105,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 60, in a cuegroup and in a group.
    [Test]
    procedure AsDate_60()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(60, 0);
        Pg.OpenView();
        CheckOption(Pg, 109,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 100, in a cuegroup and in a group.
    [Test]
    procedure AsDate_100()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(100, 0);
        Pg.OpenView();
        CheckOption(Pg, 113,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 365, in a cuegroup and in a group.
    [Test]
    procedure AsDate_365()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(365, 0);
        Pg.OpenView();
        CheckOption(Pg, 117,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 366, in a cuegroup and in a group.
    [Test]
    procedure AsDate_366()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(366, 0);
        Pg.OpenView();
        CheckOption(Pg, 121,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 367, in a cuegroup and in a group.
    [Test]
    procedure AsDate_367()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(367, 0);
        Pg.OpenView();
        CheckOption(Pg, 125,
            'IntCue|IntPlain|OptCue|OptPlain',
            'error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|error DateInvalid: The date is not valid.|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 999, in a cuegroup and in a group.
    [Test]
    procedure AsDate_999()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(999, 0);
        Pg.OpenView();
        CheckOption(Pg, 129,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0001-05-14|0001-05-14|0001-05-14|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 1000, in a cuegroup and in a group.
    [Test]
    procedure AsDate_1000()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckOption(Pg, 133,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0001-05-14|0001-05-14|0001-05-14|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 1001, in a cuegroup and in a group.
    [Test]
    procedure AsDate_1001()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(1001, 0);
        Pg.OpenView();
        CheckOption(Pg, 137,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0001-05-15|0001-05-15|0001-05-15|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 10000, in a cuegroup and in a group.
    [Test]
    procedure AsDate_10000()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(10000, 0);
        Pg.OpenView();
        CheckOption(Pg, 141,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0013-09-08|0013-09-08|0013-09-08|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 693595, in a cuegroup and in a group.
    [Test]
    procedure AsDate_693595()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(693595, 0);
        Pg.OpenView();
        CheckOption(Pg, 145,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0949-07-01|0949-07-01|0949-07-01|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 693596, in a cuegroup and in a group.
    [Test]
    procedure AsDate_693596()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(693596, 0);
        Pg.OpenView();
        CheckOption(Pg, 149,
            'IntCue|IntPlain|OptCue|OptPlain',
            '0949-07-01|0949-07-01|0949-07-01|');
        Pg.Close();
    end;

    // AsDate of an Integer and an Option that store 2958465, in a cuegroup and in a group.
    [Test]
    procedure AsDate_2958465()
    var
        Pg: TestPage "TP Cue State Option";
    begin
        Initialize();
        Store(2958465, 0);
        Pg.OpenView();
        CheckOption(Pg, 153,
            'IntCue|IntPlain|OptCue|OptPlain',
            '4049-12-31|4049-12-31|4049-12-31|');
        Pg.Close();
    end;

    [TryFunction]
    local procedure TryCard1(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntValue.Value();
            2: Shown := Pg.FieldBlankZero.Value();
            3: Shown := Pg.FieldBlankNeg.Value();
            4: Shown := Pg.CtlBlankZero.Value();
            5: Shown := Pg.CtlDontBlank.Value();
            6: Shown := Pg.CtlNumsZero.Value();
            7: Shown := Pg.CtlNumsNeg.Value();
            8: Shown := Pg.CtlNumsPos.Value();
            9: Shown := Pg.CtlNumsNegZero.Value();
            10: Shown := Pg.CtlNumsZeroPos.Value();
            11: Shown := Pg.CtlIntAuto10.Value();
            12: Shown := Pg.ExtInt.Value();
            13: Shown := Pg.WideInt.Value();
            14: Shown := Pg.WideBlankZero.Value();
            15: Shown := Pg.WideNumsNeg.Value();
            16: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            17: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            18: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            19: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            20: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
            21: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            22: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            23: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            24: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            25: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            26: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            27: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            28: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            29: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            30: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            31: Pg.IntValue.AssertEquals(5);
            32: Pg.IntValue.AssertEquals('');
            33: Pg.FieldBlankZero.AssertEquals(5);
            34: Pg.FieldBlankZero.AssertEquals('');
            35: Pg.FieldBlankNeg.AssertEquals(5);
            36: Pg.FieldBlankNeg.AssertEquals('');
            37: Pg.CtlBlankZero.AssertEquals(5);
            38: Pg.CtlBlankZero.AssertEquals('');
            39: Pg.CtlDontBlank.AssertEquals(5);
            40: Pg.CtlDontBlank.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard2(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            41: Pg.CtlNumsZero.AssertEquals(5);
            42: Pg.CtlNumsZero.AssertEquals('');
            43: Pg.CtlNumsNeg.AssertEquals(5);
            44: Pg.CtlNumsNeg.AssertEquals('');
            45: Pg.CtlNumsPos.AssertEquals(5);
            46: Pg.CtlNumsPos.AssertEquals('');
            47: Pg.CtlNumsNegZero.AssertEquals(5);
            48: Pg.CtlNumsNegZero.AssertEquals('');
            49: Pg.CtlNumsZeroPos.AssertEquals(5);
            50: Pg.CtlNumsZeroPos.AssertEquals('');
            51: Pg.CtlIntAuto10.AssertEquals(5);
            52: Pg.CtlIntAuto10.AssertEquals('');
            53: Pg.ExtInt.AssertEquals(5);
            54: Pg.ExtInt.AssertEquals('');
            55: Pg.WideInt.AssertEquals(5);
            56: Pg.WideInt.AssertEquals('');
            57: Pg.WideBlankZero.AssertEquals(5);
            58: Pg.WideBlankZero.AssertEquals('');
            59: Pg.WideNumsNeg.AssertEquals(5);
            60: Pg.WideNumsNeg.AssertEquals('');
            61: Shown := Pg.IntValue.Value();
            62: Shown := Pg.FieldBlankZero.Value();
            63: Shown := Pg.FieldBlankNeg.Value();
            64: Shown := Pg.CtlBlankZero.Value();
            65: Shown := Pg.CtlDontBlank.Value();
            66: Shown := Pg.CtlNumsZero.Value();
            67: Shown := Pg.CtlNumsNeg.Value();
            68: Shown := Pg.CtlNumsPos.Value();
            69: Shown := Pg.CtlNumsNegZero.Value();
            70: Shown := Pg.CtlNumsZeroPos.Value();
            71: Shown := Pg.CtlIntAuto10.Value();
            72: Shown := Pg.ExtInt.Value();
            73: Shown := Pg.WideInt.Value();
            74: Shown := Pg.WideBlankZero.Value();
            75: Shown := Pg.WideNumsNeg.Value();
            76: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            77: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            78: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            79: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            80: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryCard3(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            81: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            82: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            83: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            84: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            85: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            86: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            87: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            88: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            89: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            90: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            91: Pg.IntValue.AssertEquals(0);
            92: Pg.IntValue.AssertEquals('');
            93: Pg.FieldBlankZero.AssertEquals(0);
            94: Pg.FieldBlankZero.AssertEquals('');
            95: Pg.FieldBlankNeg.AssertEquals(0);
            96: Pg.FieldBlankNeg.AssertEquals('');
            97: Pg.CtlBlankZero.AssertEquals(0);
            98: Pg.CtlBlankZero.AssertEquals('');
            99: Pg.CtlDontBlank.AssertEquals(0);
            100: Pg.CtlDontBlank.AssertEquals('');
            101: Pg.CtlNumsZero.AssertEquals(0);
            102: Pg.CtlNumsZero.AssertEquals('');
            103: Pg.CtlNumsNeg.AssertEquals(0);
            104: Pg.CtlNumsNeg.AssertEquals('');
            105: Pg.CtlNumsPos.AssertEquals(0);
            106: Pg.CtlNumsPos.AssertEquals('');
            107: Pg.CtlNumsNegZero.AssertEquals(0);
            108: Pg.CtlNumsNegZero.AssertEquals('');
            109: Pg.CtlNumsZeroPos.AssertEquals(0);
            110: Pg.CtlNumsZeroPos.AssertEquals('');
            111: Pg.CtlIntAuto10.AssertEquals(0);
            112: Pg.CtlIntAuto10.AssertEquals('');
            113: Pg.ExtInt.AssertEquals(0);
            114: Pg.ExtInt.AssertEquals('');
            115: Pg.WideInt.AssertEquals(0);
            116: Pg.WideInt.AssertEquals('');
            117: Pg.WideBlankZero.AssertEquals(0);
            118: Pg.WideBlankZero.AssertEquals('');
            119: Pg.WideNumsNeg.AssertEquals(0);
            120: Pg.WideNumsNeg.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard4(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            121: Shown := Pg.IntValue.Value();
            122: Shown := Pg.FieldBlankZero.Value();
            123: Shown := Pg.FieldBlankNeg.Value();
            124: Shown := Pg.CtlBlankZero.Value();
            125: Shown := Pg.CtlDontBlank.Value();
            126: Shown := Pg.CtlNumsZero.Value();
            127: Shown := Pg.CtlNumsNeg.Value();
            128: Shown := Pg.CtlNumsPos.Value();
            129: Shown := Pg.CtlNumsNegZero.Value();
            130: Shown := Pg.CtlNumsZeroPos.Value();
            131: Shown := Pg.CtlIntAuto10.Value();
            132: Shown := Pg.ExtInt.Value();
            133: Shown := Pg.WideInt.Value();
            134: Shown := Pg.WideBlankZero.Value();
            135: Shown := Pg.WideNumsNeg.Value();
            136: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            137: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            138: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            139: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            140: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
            141: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            142: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            143: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            144: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            145: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            146: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            147: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            148: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            149: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            150: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            151: Pg.IntValue.AssertEquals(-5);
            152: Pg.IntValue.AssertEquals('');
            153: Pg.FieldBlankZero.AssertEquals(-5);
            154: Pg.FieldBlankZero.AssertEquals('');
            155: Pg.FieldBlankNeg.AssertEquals(-5);
            156: Pg.FieldBlankNeg.AssertEquals('');
            157: Pg.CtlBlankZero.AssertEquals(-5);
            158: Pg.CtlBlankZero.AssertEquals('');
            159: Pg.CtlDontBlank.AssertEquals(-5);
            160: Pg.CtlDontBlank.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard5(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            161: Pg.CtlNumsZero.AssertEquals(-5);
            162: Pg.CtlNumsZero.AssertEquals('');
            163: Pg.CtlNumsNeg.AssertEquals(-5);
            164: Pg.CtlNumsNeg.AssertEquals('');
            165: Pg.CtlNumsPos.AssertEquals(-5);
            166: Pg.CtlNumsPos.AssertEquals('');
            167: Pg.CtlNumsNegZero.AssertEquals(-5);
            168: Pg.CtlNumsNegZero.AssertEquals('');
            169: Pg.CtlNumsZeroPos.AssertEquals(-5);
            170: Pg.CtlNumsZeroPos.AssertEquals('');
            171: Pg.CtlIntAuto10.AssertEquals(-5);
            172: Pg.CtlIntAuto10.AssertEquals('');
            173: Pg.ExtInt.AssertEquals(-5);
            174: Pg.ExtInt.AssertEquals('');
            175: Pg.WideInt.AssertEquals(-5);
            176: Pg.WideInt.AssertEquals('');
            177: Pg.WideBlankZero.AssertEquals(-5);
            178: Pg.WideBlankZero.AssertEquals('');
            179: Pg.WideNumsNeg.AssertEquals(-5);
            180: Pg.WideNumsNeg.AssertEquals('');
            181: Shown := Pg.IntValue.Value();
            182: Shown := Pg.FieldBlankZero.Value();
            183: Shown := Pg.FieldBlankNeg.Value();
            184: Shown := Pg.CtlBlankZero.Value();
            185: Shown := Pg.CtlDontBlank.Value();
            186: Shown := Pg.CtlNumsZero.Value();
            187: Shown := Pg.CtlNumsNeg.Value();
            188: Shown := Pg.CtlNumsPos.Value();
            189: Shown := Pg.CtlNumsNegZero.Value();
            190: Shown := Pg.CtlNumsZeroPos.Value();
            191: Shown := Pg.CtlIntAuto10.Value();
            192: Shown := Pg.ExtInt.Value();
            193: Shown := Pg.WideInt.Value();
            194: Shown := Pg.WideBlankZero.Value();
            195: Shown := Pg.WideNumsNeg.Value();
            196: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            197: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            198: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            199: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            200: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryCard6(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            201: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            202: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            203: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            204: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            205: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            206: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            207: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            208: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            209: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            210: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            211: Pg.IntValue.AssertEquals(999);
            212: Pg.IntValue.AssertEquals('');
            213: Pg.FieldBlankZero.AssertEquals(999);
            214: Pg.FieldBlankZero.AssertEquals('');
            215: Pg.FieldBlankNeg.AssertEquals(999);
            216: Pg.FieldBlankNeg.AssertEquals('');
            217: Pg.CtlBlankZero.AssertEquals(999);
            218: Pg.CtlBlankZero.AssertEquals('');
            219: Pg.CtlDontBlank.AssertEquals(999);
            220: Pg.CtlDontBlank.AssertEquals('');
            221: Pg.CtlNumsZero.AssertEquals(999);
            222: Pg.CtlNumsZero.AssertEquals('');
            223: Pg.CtlNumsNeg.AssertEquals(999);
            224: Pg.CtlNumsNeg.AssertEquals('');
            225: Pg.CtlNumsPos.AssertEquals(999);
            226: Pg.CtlNumsPos.AssertEquals('');
            227: Pg.CtlNumsNegZero.AssertEquals(999);
            228: Pg.CtlNumsNegZero.AssertEquals('');
            229: Pg.CtlNumsZeroPos.AssertEquals(999);
            230: Pg.CtlNumsZeroPos.AssertEquals('');
            231: Pg.CtlIntAuto10.AssertEquals(999);
            232: Pg.CtlIntAuto10.AssertEquals('');
            233: Pg.ExtInt.AssertEquals(999);
            234: Pg.ExtInt.AssertEquals('');
            235: Pg.WideInt.AssertEquals(999);
            236: Pg.WideInt.AssertEquals('');
            237: Pg.WideBlankZero.AssertEquals(999);
            238: Pg.WideBlankZero.AssertEquals('');
            239: Pg.WideNumsNeg.AssertEquals(999);
            240: Pg.WideNumsNeg.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard7(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            241: Shown := Pg.IntValue.Value();
            242: Shown := Pg.FieldBlankZero.Value();
            243: Shown := Pg.FieldBlankNeg.Value();
            244: Shown := Pg.CtlBlankZero.Value();
            245: Shown := Pg.CtlDontBlank.Value();
            246: Shown := Pg.CtlNumsZero.Value();
            247: Shown := Pg.CtlNumsNeg.Value();
            248: Shown := Pg.CtlNumsPos.Value();
            249: Shown := Pg.CtlNumsNegZero.Value();
            250: Shown := Pg.CtlNumsZeroPos.Value();
            251: Shown := Pg.CtlIntAuto10.Value();
            252: Shown := Pg.ExtInt.Value();
            253: Shown := Pg.WideInt.Value();
            254: Shown := Pg.WideBlankZero.Value();
            255: Shown := Pg.WideNumsNeg.Value();
            256: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            257: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            258: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            259: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            260: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
            261: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            262: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            263: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            264: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            265: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            266: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            267: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            268: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            269: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            270: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            271: Pg.IntValue.AssertEquals(1000);
            272: Pg.IntValue.AssertEquals('');
            273: Pg.FieldBlankZero.AssertEquals(1000);
            274: Pg.FieldBlankZero.AssertEquals('');
            275: Pg.FieldBlankNeg.AssertEquals(1000);
            276: Pg.FieldBlankNeg.AssertEquals('');
            277: Pg.CtlBlankZero.AssertEquals(1000);
            278: Pg.CtlBlankZero.AssertEquals('');
            279: Pg.CtlDontBlank.AssertEquals(1000);
            280: Pg.CtlDontBlank.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard8(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            281: Pg.CtlNumsZero.AssertEquals(1000);
            282: Pg.CtlNumsZero.AssertEquals('');
            283: Pg.CtlNumsNeg.AssertEquals(1000);
            284: Pg.CtlNumsNeg.AssertEquals('');
            285: Pg.CtlNumsPos.AssertEquals(1000);
            286: Pg.CtlNumsPos.AssertEquals('');
            287: Pg.CtlNumsNegZero.AssertEquals(1000);
            288: Pg.CtlNumsNegZero.AssertEquals('');
            289: Pg.CtlNumsZeroPos.AssertEquals(1000);
            290: Pg.CtlNumsZeroPos.AssertEquals('');
            291: Pg.CtlIntAuto10.AssertEquals(1000);
            292: Pg.CtlIntAuto10.AssertEquals('');
            293: Pg.ExtInt.AssertEquals(1000);
            294: Pg.ExtInt.AssertEquals('');
            295: Pg.WideInt.AssertEquals(1000);
            296: Pg.WideInt.AssertEquals('');
            297: Pg.WideBlankZero.AssertEquals(1000);
            298: Pg.WideBlankZero.AssertEquals('');
            299: Pg.WideNumsNeg.AssertEquals(1000);
            300: Pg.WideNumsNeg.AssertEquals('');
            301: Shown := Pg.IntValue.Value();
            302: Shown := Pg.FieldBlankZero.Value();
            303: Shown := Pg.FieldBlankNeg.Value();
            304: Shown := Pg.CtlBlankZero.Value();
            305: Shown := Pg.CtlDontBlank.Value();
            306: Shown := Pg.CtlNumsZero.Value();
            307: Shown := Pg.CtlNumsNeg.Value();
            308: Shown := Pg.CtlNumsPos.Value();
            309: Shown := Pg.CtlNumsNegZero.Value();
            310: Shown := Pg.CtlNumsZeroPos.Value();
            311: Shown := Pg.CtlIntAuto10.Value();
            312: Shown := Pg.ExtInt.Value();
            313: Shown := Pg.WideInt.Value();
            314: Shown := Pg.WideBlankZero.Value();
            315: Shown := Pg.WideNumsNeg.Value();
            316: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            317: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            318: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            319: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            320: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryCard9(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            321: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            322: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            323: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            324: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            325: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            326: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            327: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            328: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            329: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            330: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            331: Pg.IntValue.AssertEquals(-100);
            332: Pg.IntValue.AssertEquals('');
            333: Pg.FieldBlankZero.AssertEquals(-100);
            334: Pg.FieldBlankZero.AssertEquals('');
            335: Pg.FieldBlankNeg.AssertEquals(-100);
            336: Pg.FieldBlankNeg.AssertEquals('');
            337: Pg.CtlBlankZero.AssertEquals(-100);
            338: Pg.CtlBlankZero.AssertEquals('');
            339: Pg.CtlDontBlank.AssertEquals(-100);
            340: Pg.CtlDontBlank.AssertEquals('');
            341: Pg.CtlNumsZero.AssertEquals(-100);
            342: Pg.CtlNumsZero.AssertEquals('');
            343: Pg.CtlNumsNeg.AssertEquals(-100);
            344: Pg.CtlNumsNeg.AssertEquals('');
            345: Pg.CtlNumsPos.AssertEquals(-100);
            346: Pg.CtlNumsPos.AssertEquals('');
            347: Pg.CtlNumsNegZero.AssertEquals(-100);
            348: Pg.CtlNumsNegZero.AssertEquals('');
            349: Pg.CtlNumsZeroPos.AssertEquals(-100);
            350: Pg.CtlNumsZeroPos.AssertEquals('');
            351: Pg.CtlIntAuto10.AssertEquals(-100);
            352: Pg.CtlIntAuto10.AssertEquals('');
            353: Pg.ExtInt.AssertEquals(-100);
            354: Pg.ExtInt.AssertEquals('');
            355: Pg.WideInt.AssertEquals(-100);
            356: Pg.WideInt.AssertEquals('');
            357: Pg.WideBlankZero.AssertEquals(-100);
            358: Pg.WideBlankZero.AssertEquals('');
            359: Pg.WideNumsNeg.AssertEquals(-100);
            360: Pg.WideNumsNeg.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard10(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            361: Shown := Pg.IntValue.Value();
            362: Shown := Pg.FieldBlankZero.Value();
            363: Shown := Pg.FieldBlankNeg.Value();
            364: Shown := Pg.CtlBlankZero.Value();
            365: Shown := Pg.CtlDontBlank.Value();
            366: Shown := Pg.CtlNumsZero.Value();
            367: Shown := Pg.CtlNumsNeg.Value();
            368: Shown := Pg.CtlNumsPos.Value();
            369: Shown := Pg.CtlNumsNegZero.Value();
            370: Shown := Pg.CtlNumsZeroPos.Value();
            371: Shown := Pg.CtlIntAuto10.Value();
            372: Shown := Pg.ExtInt.Value();
            373: Shown := Pg.WideInt.Value();
            374: Shown := Pg.WideBlankZero.Value();
            375: Shown := Pg.WideNumsNeg.Value();
            376: Shown := Format(Pg.IntValue.AsInteger(), 0, 9);
            377: Shown := Format(Pg.FieldBlankZero.AsInteger(), 0, 9);
            378: Shown := Format(Pg.FieldBlankNeg.AsInteger(), 0, 9);
            379: Shown := Format(Pg.CtlBlankZero.AsInteger(), 0, 9);
            380: Shown := Format(Pg.CtlDontBlank.AsInteger(), 0, 9);
            381: Shown := Format(Pg.CtlNumsZero.AsInteger(), 0, 9);
            382: Shown := Format(Pg.CtlNumsNeg.AsInteger(), 0, 9);
            383: Shown := Format(Pg.CtlNumsPos.AsInteger(), 0, 9);
            384: Shown := Format(Pg.CtlNumsNegZero.AsInteger(), 0, 9);
            385: Shown := Format(Pg.CtlNumsZeroPos.AsInteger(), 0, 9);
            386: Shown := Format(Pg.CtlIntAuto10.AsInteger(), 0, 9);
            387: Shown := Format(Pg.ExtInt.AsInteger(), 0, 9);
            388: Shown := Format(Pg.WideInt.AsInteger(), 0, 9);
            389: Shown := Format(Pg.WideBlankZero.AsInteger(), 0, 9);
            390: Shown := Format(Pg.WideNumsNeg.AsInteger(), 0, 9);
            391: Pg.IntValue.AssertEquals(-1000);
            392: Pg.IntValue.AssertEquals('');
            393: Pg.FieldBlankZero.AssertEquals(-1000);
            394: Pg.FieldBlankZero.AssertEquals('');
            395: Pg.FieldBlankNeg.AssertEquals(-1000);
            396: Pg.FieldBlankNeg.AssertEquals('');
            397: Pg.CtlBlankZero.AssertEquals(-1000);
            398: Pg.CtlBlankZero.AssertEquals('');
            399: Pg.CtlDontBlank.AssertEquals(-1000);
            400: Pg.CtlDontBlank.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard11(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            401: Pg.CtlNumsZero.AssertEquals(-1000);
            402: Pg.CtlNumsZero.AssertEquals('');
            403: Pg.CtlNumsNeg.AssertEquals(-1000);
            404: Pg.CtlNumsNeg.AssertEquals('');
            405: Pg.CtlNumsPos.AssertEquals(-1000);
            406: Pg.CtlNumsPos.AssertEquals('');
            407: Pg.CtlNumsNegZero.AssertEquals(-1000);
            408: Pg.CtlNumsNegZero.AssertEquals('');
            409: Pg.CtlNumsZeroPos.AssertEquals(-1000);
            410: Pg.CtlNumsZeroPos.AssertEquals('');
            411: Pg.CtlIntAuto10.AssertEquals(-1000);
            412: Pg.CtlIntAuto10.AssertEquals('');
            413: Pg.ExtInt.AssertEquals(-1000);
            414: Pg.ExtInt.AssertEquals('');
            415: Pg.WideInt.AssertEquals(-1000);
            416: Pg.WideInt.AssertEquals('');
            417: Pg.WideBlankZero.AssertEquals(-1000);
            418: Pg.WideBlankZero.AssertEquals('');
            419: Pg.WideNumsNeg.AssertEquals(-1000);
            420: Pg.WideNumsNeg.AssertEquals('');
            421: Shown := Pg.DecValue.Value();
            422: Shown := Pg.FieldPlaces.Value();
            423: Shown := Pg.CtlPlaces.Value();
            424: Shown := Pg.FieldAuto.Value();
            425: Shown := Pg.CtlAuto1.Value();
            426: Shown := Pg.CtlAuto10.Value();
            427: Shown := Pg.CtlDecBlank.Value();
            428: Shown := Pg.WidePlaces.Value();
            429: Shown := Format(Pg.DecValue.AsDecimal(), 0, 9);
            430: Shown := Format(Pg.FieldPlaces.AsDecimal(), 0, 9);
            431: Shown := Format(Pg.CtlPlaces.AsDecimal(), 0, 9);
            432: Shown := Format(Pg.FieldAuto.AsDecimal(), 0, 9);
            433: Shown := Format(Pg.CtlAuto1.AsDecimal(), 0, 9);
            434: Shown := Format(Pg.CtlAuto10.AsDecimal(), 0, 9);
            435: Shown := Format(Pg.CtlDecBlank.AsDecimal(), 0, 9);
            436: Shown := Format(Pg.WidePlaces.AsDecimal(), 0, 9);
            437: Pg.DecValue.AssertEquals(1.5);
            438: Pg.DecValue.AssertEquals('');
            439: Pg.FieldPlaces.AssertEquals(1.5);
            440: Pg.FieldPlaces.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard12(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            441: Pg.CtlPlaces.AssertEquals(1.5);
            442: Pg.CtlPlaces.AssertEquals('');
            443: Pg.FieldAuto.AssertEquals(1.5);
            444: Pg.FieldAuto.AssertEquals('');
            445: Pg.CtlAuto1.AssertEquals(1.5);
            446: Pg.CtlAuto1.AssertEquals('');
            447: Pg.CtlAuto10.AssertEquals(1.5);
            448: Pg.CtlAuto10.AssertEquals('');
            449: Pg.CtlDecBlank.AssertEquals(1.5);
            450: Pg.CtlDecBlank.AssertEquals('');
            451: Pg.WidePlaces.AssertEquals(1.5);
            452: Pg.WidePlaces.AssertEquals('');
            453: Shown := Pg.DecValue.Value();
            454: Shown := Pg.FieldPlaces.Value();
            455: Shown := Pg.CtlPlaces.Value();
            456: Shown := Pg.FieldAuto.Value();
            457: Shown := Pg.CtlAuto1.Value();
            458: Shown := Pg.CtlAuto10.Value();
            459: Shown := Pg.CtlDecBlank.Value();
            460: Shown := Pg.WidePlaces.Value();
            461: Shown := Format(Pg.DecValue.AsDecimal(), 0, 9);
            462: Shown := Format(Pg.FieldPlaces.AsDecimal(), 0, 9);
            463: Shown := Format(Pg.CtlPlaces.AsDecimal(), 0, 9);
            464: Shown := Format(Pg.FieldAuto.AsDecimal(), 0, 9);
            465: Shown := Format(Pg.CtlAuto1.AsDecimal(), 0, 9);
            466: Shown := Format(Pg.CtlAuto10.AsDecimal(), 0, 9);
            467: Shown := Format(Pg.CtlDecBlank.AsDecimal(), 0, 9);
            468: Shown := Format(Pg.WidePlaces.AsDecimal(), 0, 9);
            469: Pg.DecValue.AssertEquals(0);
            470: Pg.DecValue.AssertEquals('');
            471: Pg.FieldPlaces.AssertEquals(0);
            472: Pg.FieldPlaces.AssertEquals('');
            473: Pg.CtlPlaces.AssertEquals(0);
            474: Pg.CtlPlaces.AssertEquals('');
            475: Pg.FieldAuto.AssertEquals(0);
            476: Pg.FieldAuto.AssertEquals('');
            477: Pg.CtlAuto1.AssertEquals(0);
            478: Pg.CtlAuto1.AssertEquals('');
            479: Pg.CtlAuto10.AssertEquals(0);
            480: Pg.CtlAuto10.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure TryCard13(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            481: Pg.CtlDecBlank.AssertEquals(0);
            482: Pg.CtlDecBlank.AssertEquals('');
            483: Pg.WidePlaces.AssertEquals(0);
            484: Pg.WidePlaces.AssertEquals('');
            485: Shown := Pg.DecValue.Value();
            486: Shown := Pg.FieldPlaces.Value();
            487: Shown := Pg.CtlPlaces.Value();
            488: Shown := Pg.FieldAuto.Value();
            489: Shown := Pg.CtlAuto1.Value();
            490: Shown := Pg.CtlAuto10.Value();
            491: Shown := Pg.CtlDecBlank.Value();
            492: Shown := Pg.WidePlaces.Value();
            493: Shown := Format(Pg.DecValue.AsDecimal(), 0, 9);
            494: Shown := Format(Pg.FieldPlaces.AsDecimal(), 0, 9);
            495: Shown := Format(Pg.CtlPlaces.AsDecimal(), 0, 9);
            496: Shown := Format(Pg.FieldAuto.AsDecimal(), 0, 9);
            497: Shown := Format(Pg.CtlAuto1.AsDecimal(), 0, 9);
            498: Shown := Format(Pg.CtlAuto10.AsDecimal(), 0, 9);
            499: Shown := Format(Pg.CtlDecBlank.AsDecimal(), 0, 9);
            500: Shown := Format(Pg.WidePlaces.AsDecimal(), 0, 9);
            501: Pg.DecValue.AssertEquals(1234.5);
            502: Pg.DecValue.AssertEquals('');
            503: Pg.FieldPlaces.AssertEquals(1234.5);
            504: Pg.FieldPlaces.AssertEquals('');
            505: Pg.CtlPlaces.AssertEquals(1234.5);
            506: Pg.CtlPlaces.AssertEquals('');
            507: Pg.FieldAuto.AssertEquals(1234.5);
            508: Pg.FieldAuto.AssertEquals('');
            509: Pg.CtlAuto1.AssertEquals(1234.5);
            510: Pg.CtlAuto1.AssertEquals('');
            511: Pg.CtlAuto10.AssertEquals(1234.5);
            512: Pg.CtlAuto10.AssertEquals('');
            513: Pg.CtlDecBlank.AssertEquals(1234.5);
            514: Pg.CtlDecBlank.AssertEquals('');
            515: Pg.WidePlaces.AssertEquals(1234.5);
            516: Pg.WidePlaces.AssertEquals('');
            517: Shown := Pg.DecValue.Value();
            518: Shown := Pg.FieldPlaces.Value();
            519: Shown := Pg.CtlPlaces.Value();
            520: Shown := Pg.FieldAuto.Value();
        end;
    end;

    [TryFunction]
    local procedure TryCard14(var Pg: TestPage "TP Cue State Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            521: Shown := Pg.CtlAuto1.Value();
            522: Shown := Pg.CtlAuto10.Value();
            523: Shown := Pg.CtlDecBlank.Value();
            524: Shown := Pg.WidePlaces.Value();
            525: Shown := Format(Pg.DecValue.AsDecimal(), 0, 9);
            526: Shown := Format(Pg.FieldPlaces.AsDecimal(), 0, 9);
            527: Shown := Format(Pg.CtlPlaces.AsDecimal(), 0, 9);
            528: Shown := Format(Pg.FieldAuto.AsDecimal(), 0, 9);
            529: Shown := Format(Pg.CtlAuto1.AsDecimal(), 0, 9);
            530: Shown := Format(Pg.CtlAuto10.AsDecimal(), 0, 9);
            531: Shown := Format(Pg.CtlDecBlank.AsDecimal(), 0, 9);
            532: Shown := Format(Pg.WidePlaces.AsDecimal(), 0, 9);
            533: Pg.DecValue.AssertEquals(-1000);
            534: Pg.DecValue.AssertEquals('');
            535: Pg.FieldPlaces.AssertEquals(-1000);
            536: Pg.FieldPlaces.AssertEquals('');
            537: Pg.CtlPlaces.AssertEquals(-1000);
            538: Pg.CtlPlaces.AssertEquals('');
            539: Pg.FieldAuto.AssertEquals(-1000);
            540: Pg.FieldAuto.AssertEquals('');
            541: Pg.CtlAuto1.AssertEquals(-1000);
            542: Pg.CtlAuto1.AssertEquals('');
            543: Pg.CtlAuto10.AssertEquals(-1000);
            544: Pg.CtlAuto10.AssertEquals('');
            545: Pg.CtlDecBlank.AssertEquals(-1000);
            546: Pg.CtlDecBlank.AssertEquals('');
            547: Pg.WidePlaces.AssertEquals(-1000);
            548: Pg.WidePlaces.AssertEquals('');
        end;
    end;

    local procedure ReadCard(var Pg: TestPage "TP Cue State Card"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryCard1(Pg, Cell, Shown);
            1: Done := TryCard2(Pg, Cell, Shown);
            2: Done := TryCard3(Pg, Cell, Shown);
            3: Done := TryCard4(Pg, Cell, Shown);
            4: Done := TryCard5(Pg, Cell, Shown);
            5: Done := TryCard6(Pg, Cell, Shown);
            6: Done := TryCard7(Pg, Cell, Shown);
            7: Done := TryCard8(Pg, Cell, Shown);
            8: Done := TryCard9(Pg, Cell, Shown);
            9: Done := TryCard10(Pg, Cell, Shown);
            10: Done := TryCard11(Pg, Cell, Shown);
            11: Done := TryCard12(Pg, Cell, Shown);
            12: Done := TryCard13(Pg, Cell, Shown);
            13: Done := TryCard14(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckCard(var Pg: TestPage "TP Cue State Card"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadCard(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadCard(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryOption1(var Pg: TestPage "TP Cue State Option"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.OptCue.Value();
            2: Shown := Format(Pg.OptCue.AsInteger(), 0, 9);
            3: Pg.OptCue.AssertEquals(1);
            4: Pg.OptCue.AssertEquals('1');
            5: Pg.OptCue.AssertEquals('999+');
            6: Shown := Pg.OptWide.Value();
            7: Shown := Format(Pg.OptWide.AsInteger(), 0, 9);
            8: Pg.OptWide.AssertEquals(1);
            9: Pg.OptWide.AssertEquals('1');
            10: Pg.OptWide.AssertEquals('999+');
            11: Shown := Pg.OptPlain.Value();
            12: Shown := Format(Pg.OptPlain.AsInteger(), 0, 9);
            13: Pg.OptPlain.AssertEquals(1);
            14: Pg.OptPlain.AssertEquals('1');
            15: Pg.OptPlain.AssertEquals('999+');
            16: Shown := Pg.OptCue.Value();
            17: Shown := Format(Pg.OptCue.AsInteger(), 0, 9);
            18: Pg.OptCue.AssertEquals(999);
            19: Pg.OptCue.AssertEquals('999');
            20: Pg.OptCue.AssertEquals('999+');
            21: Shown := Pg.OptWide.Value();
            22: Shown := Format(Pg.OptWide.AsInteger(), 0, 9);
            23: Pg.OptWide.AssertEquals(999);
            24: Pg.OptWide.AssertEquals('999');
            25: Pg.OptWide.AssertEquals('999+');
            26: Shown := Pg.OptPlain.Value();
            27: Shown := Format(Pg.OptPlain.AsInteger(), 0, 9);
            28: Pg.OptPlain.AssertEquals(999);
            29: Pg.OptPlain.AssertEquals('999');
            30: Pg.OptPlain.AssertEquals('999+');
            31: Shown := Pg.OptCue.Value();
            32: Shown := Format(Pg.OptCue.AsInteger(), 0, 9);
            33: Pg.OptCue.AssertEquals(1000);
            34: Pg.OptCue.AssertEquals('1000');
            35: Pg.OptCue.AssertEquals('999+');
            36: Shown := Pg.OptWide.Value();
            37: Shown := Format(Pg.OptWide.AsInteger(), 0, 9);
            38: Pg.OptWide.AssertEquals(1000);
            39: Pg.OptWide.AssertEquals('1000');
            40: Pg.OptWide.AssertEquals('999+');
        end;
    end;

    [TryFunction]
    local procedure TryOption2(var Pg: TestPage "TP Cue State Option"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            41: Shown := Pg.OptPlain.Value();
            42: Shown := Format(Pg.OptPlain.AsInteger(), 0, 9);
            43: Pg.OptPlain.AssertEquals(1000);
            44: Pg.OptPlain.AssertEquals('1000');
            45: Pg.OptPlain.AssertEquals('999+');
            46: Shown := Pg.OptCue.Value();
            47: Shown := Format(Pg.OptCue.AsInteger(), 0, 9);
            48: Pg.OptCue.AssertEquals(-100);
            49: Pg.OptCue.AssertEquals('-100');
            50: Pg.OptCue.AssertEquals('999+');
            51: Shown := Pg.OptWide.Value();
            52: Shown := Format(Pg.OptWide.AsInteger(), 0, 9);
            53: Pg.OptWide.AssertEquals(-100);
            54: Pg.OptWide.AssertEquals('-100');
            55: Pg.OptWide.AssertEquals('999+');
            56: Shown := Pg.OptPlain.Value();
            57: Shown := Format(Pg.OptPlain.AsInteger(), 0, 9);
            58: Pg.OptPlain.AssertEquals(-100);
            59: Pg.OptPlain.AssertEquals('-100');
            60: Pg.OptPlain.AssertEquals('999+');
            61: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            62: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            63: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            64: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            65: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            66: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            67: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            68: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            69: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            70: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            71: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            72: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            73: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            74: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            75: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            76: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            77: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            78: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            79: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            80: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryOption3(var Pg: TestPage "TP Cue State Option"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            81: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            82: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            83: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            84: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            85: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            86: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            87: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            88: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            89: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            90: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            91: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            92: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            93: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            94: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            95: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            96: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            97: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            98: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            99: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            100: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            101: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            102: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            103: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            104: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            105: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            106: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            107: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            108: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            109: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            110: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            111: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            112: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            113: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            114: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            115: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            116: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            117: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            118: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            119: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            120: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryOption4(var Pg: TestPage "TP Cue State Option"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            121: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            122: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            123: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            124: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            125: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            126: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            127: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            128: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            129: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            130: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            131: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            132: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            133: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            134: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            135: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            136: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            137: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            138: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            139: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            140: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            141: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            142: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            143: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            144: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            145: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            146: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            147: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            148: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            149: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            150: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            151: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            152: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
            153: Shown := Format(Pg.IntCue.AsDate(), 0, 9);
            154: Shown := Format(Pg.IntPlain.AsDate(), 0, 9);
            155: Shown := Format(Pg.OptCue.AsDate(), 0, 9);
            156: Shown := Format(Pg.OptPlain.AsDate(), 0, 9);
        end;
    end;

    local procedure ReadOption(var Pg: TestPage "TP Cue State Option"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryOption1(Pg, Cell, Shown);
            1: Done := TryOption2(Pg, Cell, Shown);
            2: Done := TryOption3(Pg, Cell, Shown);
            3: Done := TryOption4(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckOption(var Pg: TestPage "TP Cue State Option"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadOption(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadOption(Pg, First + i - 1), Names.Get(i));
    end;
}
