// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: the page-variable cells.
// Result: observing.
// BC versions: 27-29

codeunit 84389 "LT ASC Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: TestPage "LT ASC Vars";

    [Test]
    procedure Var_TextEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextEmpty_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadTemporalV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextEmpty_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadDateTimeV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBlank()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBlank.Value());
        ReadV('TextBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBlank_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBlank.Value());
        ReadTemporalV('TextBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBlank_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBlank.Value());
        ReadDateTimeV('TextBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextWord()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextWord.Value());
        ReadV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextWord_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextWord.Value());
        ReadTemporalV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextWord_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextWord.Value());
        ReadDateTimeV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNum()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNum.Value());
        ReadV('TextNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNum_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNum.Value());
        ReadTemporalV('TextNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNum_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNum.Value());
        ReadDateTimeV('TextNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDec()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDec.Value());
        ReadV('TextDec', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDec_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDec.Value());
        ReadTemporalV('TextDec', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDec_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDec.Value());
        ReadDateTimeV('TextDec', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextYes()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextYes.Value());
        ReadV('TextYes', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextYes_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextYes.Value());
        ReadTemporalV('TextYes', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextYes_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextYes.Value());
        ReadDateTimeV('TextYes', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrue()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrue.Value());
        ReadV('TextTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrue_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrue.Value());
        ReadTemporalV('TextTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrue_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrue.Value());
        ReadDateTimeV('TextTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDate.Value());
        ReadV('TextDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDate_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDate.Value());
        ReadTemporalV('TextDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextDate_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDate.Value());
        ReadDateTimeV('TextDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTime.Value());
        ReadV('TextTime', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTime_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTime.Value());
        ReadTemporalV('TextTime', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTime_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTime.Value());
        ReadDateTimeV('TextTime', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextLocalDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextLocalDate.Value());
        ReadV('TextLocalDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextLocalDate_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextLocalDate.Value());
        ReadTemporalV('TextLocalDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextLocalDate_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextLocalDate.Value());
        ReadDateTimeV('TextLocalDate', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextThousand()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextThousand.Value());
        ReadV('TextThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextThousand_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextThousand.Value());
        ReadTemporalV('TextThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextThousand_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextThousand.Value());
        ReadDateTimeV('TextThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNegative()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNegative.Value());
        ReadV('TextNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNegative_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNegative.Value());
        ReadTemporalV('TextNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNegative_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNegative.Value());
        ReadDateTimeV('TextNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNo()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNo.Value());
        ReadV('TextNo', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNo_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNo.Value());
        ReadTemporalV('TextNo', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextNo_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNo.Value());
        ReadDateTimeV('TextNo', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextZero()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextZero.Value());
        ReadV('TextZero', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextZero_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextZero.Value());
        ReadTemporalV('TextZero', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextZero_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextZero.Value());
        ReadDateTimeV('TextZero', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextFalse()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextFalse.Value());
        ReadV('TextFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextFalse_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextFalse.Value());
        ReadTemporalV('TextFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextFalse_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextFalse.Value());
        ReadDateTimeV('TextFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrueSpaced()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrueSpaced.Value());
        ReadV('TextTrueSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrueSpaced_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrueSpaced.Value());
        ReadTemporalV('TextTrueSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextTrueSpaced_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrueSpaced.Value());
        ReadDateTimeV('TextTrueSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextIntSpaced()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextIntSpaced.Value());
        ReadV('TextIntSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextIntSpaced_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextIntSpaced.Value());
        ReadTemporalV('TextIntSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextIntSpaced_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextIntSpaced.Value());
        ReadDateTimeV('TextIntSpaced', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextPlus()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextPlus.Value());
        ReadV('TextPlus', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextPlus_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextPlus.Value());
        ReadTemporalV('TextPlus', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextPlus_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextPlus.Value());
        ReadDateTimeV('TextPlus', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBig()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBig.Value());
        ReadV('TextBig', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBig_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBig.Value());
        ReadTemporalV('TextBig', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextBig_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBig.Value());
        ReadDateTimeV('TextBig', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextExp()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextExp.Value());
        ReadV('TextExp', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextExp_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextExp.Value());
        ReadTemporalV('TextExp', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TextExp_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextExp.Value());
        ReadDateTimeV('TextExp', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeEmpty.Value());
        ReadV('CodeEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeEmpty_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeEmpty.Value());
        ReadTemporalV('CodeEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeEmpty_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeEmpty.Value());
        ReadDateTimeV('CodeEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeWord()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeWord.Value());
        ReadV('CodeWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeWord_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeWord.Value());
        ReadTemporalV('CodeWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeWord_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeWord.Value());
        ReadDateTimeV('CodeWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeNum()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeNum.Value());
        ReadV('CodeNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeNum_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeNum.Value());
        ReadTemporalV('CodeNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_CodeNum_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeNum.Value());
        ReadDateTimeV('CodeNum', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int0.Value());
        ReadV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int0_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int0.Value());
        ReadTemporalV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int0_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int0.Value());
        ReadDateTimeV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1.Value());
        ReadV('Int1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1.Value());
        ReadTemporalV('Int1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1.Value());
        ReadDateTimeV('Int1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int5.Value());
        ReadV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int5_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int5.Value());
        ReadTemporalV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int5_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int5.Value());
        ReadDateTimeV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BigInt5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BigInt5.Value());
        ReadV('BigInt5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BigInt5_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BigInt5.Value());
        ReadTemporalV('BigInt5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BigInt5_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BigInt5.Value());
        ReadDateTimeV('BigInt5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec0.Value());
        ReadV('Dec0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec0_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec0.Value());
        ReadTemporalV('Dec0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec0_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec0.Value());
        ReadDateTimeV('Dec0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec2()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec2.Value());
        ReadV('Dec2', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec2_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec2.Value());
        ReadTemporalV('Dec2', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec2_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec2.Value());
        ReadDateTimeV('Dec2', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec25()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec25.Value());
        ReadV('Dec25', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec25_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec25.Value());
        ReadTemporalV('Dec25', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dec25_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec25.Value());
        ReadDateTimeV('Dec25', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1000()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1000.Value());
        ReadV('Int1000', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1000_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1000.Value());
        ReadTemporalV('Int1000', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Int1000_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1000.Value());
        ReadDateTimeV('Int1000', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_IntNegative()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.IntNegative.Value());
        ReadV('IntNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_IntNegative_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.IntNegative.Value());
        ReadTemporalV('IntNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_IntNegative_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.IntNegative.Value());
        ReadDateTimeV('IntNegative', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DecThousand()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DecThousand.Value());
        ReadV('DecThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DecThousand_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DecThousand.Value());
        ReadTemporalV('DecThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DecThousand_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DecThousand.Value());
        ReadDateTimeV('DecThousand', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolFalse()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolFalse.Value());
        ReadV('BoolFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolFalse_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolFalse.Value());
        ReadTemporalV('BoolFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolFalse_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolFalse.Value());
        ReadDateTimeV('BoolFalse', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolTrue()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolTrue.Value());
        ReadV('BoolTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolTrue_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolTrue.Value());
        ReadTemporalV('BoolTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_BoolTrue_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolTrue.Value());
        ReadDateTimeV('BoolTrue', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsIntegerV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsDecimalV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsBooleanV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsDateV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsTimeV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateBlank_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadDateTimeV('DateBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsIntegerV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsDecimalV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsBooleanV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsDateV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsTimeV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DateSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadDateTimeV('DateSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsIntegerV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsDecimalV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsBooleanV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsDateV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsTimeV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeBlank_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadDateTimeV('TimeBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsIntegerV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsDecimalV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsBooleanV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsDateV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsTimeV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_TimeSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadDateTimeV('TimeSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsIntegerV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsDecimalV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsBooleanV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsDateV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsTimeV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtBlank_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadDateTimeV('DtBlank', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_AsInteger()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsIntegerV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_AsDecimal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsDecimalV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_AsBoolean()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsBooleanV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_AsDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsDateV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_AsTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsTimeV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DtSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadDateTimeV('DtSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dur0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dur0.Value());
        ReadV('Dur0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dur0_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dur0.Value());
        ReadTemporalV('Dur0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Dur0_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dur0.Value());
        ReadDateTimeV('Dur0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DurSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DurSet.Value());
        ReadV('DurSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DurSet_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DurSet.Value());
        ReadTemporalV('DurSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_DurSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DurSet.Value());
        ReadDateTimeV('DurSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt0.Value());
        ReadV('Opt0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt0_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt0.Value());
        ReadTemporalV('Opt0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt0_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt0.Value());
        ReadDateTimeV('Opt0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt1()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt1.Value());
        ReadV('Opt1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt1_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt1.Value());
        ReadTemporalV('Opt1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Opt1_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt1.Value());
        ReadDateTimeV('Opt1', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum0.Value());
        ReadV('Enum0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum0_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum0.Value());
        ReadTemporalV('Enum0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum0_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum0.Value());
        ReadDateTimeV('Enum0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum5.Value());
        ReadV('Enum5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum5_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum5.Value());
        ReadTemporalV('Enum5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_Enum5_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum5.Value());
        ReadDateTimeV('Enum5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidNull()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidNull.Value());
        ReadV('GuidNull', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidNull_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidNull.Value());
        ReadTemporalV('GuidNull', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidNull_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidNull.Value());
        ReadDateTimeV('GuidNull', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidSet.Value());
        ReadV('GuidSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidSet_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidSet.Value());
        ReadTemporalV('GuidSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_GuidSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidSet.Value());
        ReadDateTimeV('GuidSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaEmpty.Value());
        ReadV('FormulaEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaEmpty_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaEmpty.Value());
        ReadTemporalV('FormulaEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaEmpty_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaEmpty.Value());
        ReadDateTimeV('FormulaEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaSet.Value());
        ReadV('FormulaSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaSet_Temporal()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaSet.Value());
        ReadTemporalV('FormulaSet', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Var_FormulaSet_DateTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaSet.Value());
        ReadDateTimeV('FormulaSet', '');
        V.Close();
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "LT ASC Row";
    begin
        // A test that an uncatchable exception ended left its page open.
        if TryCloseV() then;
        Observer.Discard();
        Row.DeleteAll();
    end;

    [TryFunction]
    local procedure TryCloseV()
    begin
        V.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsInteger(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsInteger(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsInteger(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsInteger(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsInteger(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsInteger(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsInteger(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsInteger(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsInteger(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsInteger(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsInteger(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsInteger(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsInteger(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsInteger(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsInteger(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsInteger(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsInteger(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsInteger(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsInteger(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsInteger(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsInteger(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsInteger(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsInteger(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsInteger(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsInteger(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsInteger(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsInteger(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsInteger(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsInteger(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsInteger(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsInteger(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsInteger(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsInteger(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsInteger(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsInteger(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsInteger(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsInteger(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsInteger(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsInteger(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsInteger(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsInteger(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsInteger(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsInteger(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsInteger(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsInteger(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsInteger(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsInteger(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDecimal(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDecimal(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDecimal(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDecimal(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDecimal(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDecimal(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDecimal(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDecimal(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDecimal(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDecimal(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDecimal(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDecimal(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDecimal(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDecimal(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDecimal(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDecimal(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDecimal(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDecimal(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDecimal(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDecimal(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDecimal(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDecimal(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDecimal(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDecimal(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDecimal(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDecimal(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDecimal(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDecimal(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDecimal(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDecimal(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDecimal(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDecimal(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDecimal(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDecimal(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDecimal(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDecimal(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDecimal(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDecimal(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDecimal(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDecimal(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDecimal(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDecimal(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDecimal(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDecimal(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDecimal(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDecimal(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDecimal(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsBoolean(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsBoolean(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsBoolean(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsBoolean(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsBoolean(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsBoolean(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsBoolean(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsBoolean(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsBoolean(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsBoolean(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsBoolean(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsBoolean(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsBoolean(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsBoolean(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsBoolean(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsBoolean(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsBoolean(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsBoolean(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsBoolean(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsBoolean(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsBoolean(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsBoolean(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsBoolean(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsBoolean(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsBoolean(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsBoolean(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsBoolean(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsBoolean(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsBoolean(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsBoolean(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsBoolean(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsBoolean(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsBoolean(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsBoolean(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsBoolean(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsBoolean(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsBoolean(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsBoolean(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsBoolean(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsBoolean(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsBoolean(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsBoolean(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsBoolean(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsBoolean(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsBoolean(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsBoolean(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsBoolean(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDate(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDate(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDate(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDate(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDate(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDate(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDate(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDate(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDate(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDate(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDate(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDate(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDate(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDate(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDate(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDate(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDate(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDate(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDate(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDate(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDate(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDate(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDate(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDate(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDate(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDate(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDate(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDate(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDate(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDate(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDate(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDate(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDate(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDate(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDate(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDate(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDate(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDate(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDate(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDate(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDate(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDate(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDate(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDate(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDate(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDate(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDate(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDate(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDate(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsTime(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsTime(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsTime(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsTime(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsTime(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsTime(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsTime(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsTime(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsTime(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsTime(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsTime(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsTime(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsTime(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsTime(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsTime(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsTime(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsTime(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsTime(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsTime(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsTime(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsTime(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsTime(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsTime(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsTime(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsTime(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsTime(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsTime(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsTime(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsTime(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsTime(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsTime(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsTime(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsTime(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsTime(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsTime(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsTime(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsTime(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsTime(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsTime(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsTime(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsTime(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsTime(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDateTime(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDateTime(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDateTime(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDateTime(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDateTime(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDateTime(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDateTime(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDateTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDateTime(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDateTime(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDateTime(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDateTime(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDateTime(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDateTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDateTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDateTime(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDateTime(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDateTime(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDateTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDateTime(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDateTime(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDateTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDateTime(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDateTime(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDateTime(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDateTime(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDateTime(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDateTime(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDateTime(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDateTime(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDateTime(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDateTime(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDateTime(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDateTime(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDateTime(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDateTime(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDateTime(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDateTime(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDateTime(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDateTime(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDateTime(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDateTime(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDateTime(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDateTime(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDateTime(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDateTime(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDateTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDateTime(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerV(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
        if TryAsDecimalV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
        if TryAsBooleanV(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadTemporalV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
        if TryAsTimeV(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsIntegerV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerV(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanV(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeV(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadDateTimeV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
    end;
}
