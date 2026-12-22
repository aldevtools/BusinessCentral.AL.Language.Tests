// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: the table-field cells, on a stored row.
// Result: observing.
// BC versions: 27-29

codeunit 84390 "LT ASC Field Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        F: TestPage "LT ASC Fields";

    [Test]
    procedure Field_TextEmpty()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadTemporalF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadDateTimeF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBlank()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBlank.Value());
        ReadF('TextBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBlank_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBlank.Value());
        ReadTemporalF('TextBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBlank_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBlank.Value());
        ReadDateTimeF('TextBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextWord()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextWord.Value());
        ReadF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextWord.Value());
        ReadTemporalF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextWord.Value());
        ReadDateTimeF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNum()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNum.Value());
        ReadF('TextNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNum_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNum.Value());
        ReadTemporalF('TextNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNum_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNum.Value());
        ReadDateTimeF('TextNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDec()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDec.Value());
        ReadF('TextDec', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDec_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDec.Value());
        ReadTemporalF('TextDec', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDec_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDec.Value());
        ReadDateTimeF('TextDec', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextYes()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextYes.Value());
        ReadF('TextYes', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextYes_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextYes.Value());
        ReadTemporalF('TextYes', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextYes_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextYes.Value());
        ReadDateTimeF('TextYes', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrue()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrue.Value());
        ReadF('TextTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrue_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrue.Value());
        ReadTemporalF('TextTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrue_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrue.Value());
        ReadDateTimeF('TextTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDate.Value());
        ReadF('TextDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDate_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDate.Value());
        ReadTemporalF('TextDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextDate_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDate.Value());
        ReadDateTimeF('TextDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTime.Value());
        ReadF('TextTime', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTime_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTime.Value());
        ReadTemporalF('TextTime', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTime_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTime.Value());
        ReadDateTimeF('TextTime', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextLocalDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextLocalDate.Value());
        ReadF('TextLocalDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextLocalDate_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextLocalDate.Value());
        ReadTemporalF('TextLocalDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextLocalDate_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextLocalDate.Value());
        ReadDateTimeF('TextLocalDate', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextThousand()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextThousand.Value());
        ReadF('TextThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextThousand_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextThousand.Value());
        ReadTemporalF('TextThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextThousand_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextThousand.Value());
        ReadDateTimeF('TextThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNegative()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNegative.Value());
        ReadF('TextNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNegative_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNegative.Value());
        ReadTemporalF('TextNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNegative_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNegative.Value());
        ReadDateTimeF('TextNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNo()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNo.Value());
        ReadF('TextNo', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNo_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNo.Value());
        ReadTemporalF('TextNo', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextNo_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNo.Value());
        ReadDateTimeF('TextNo', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextZero()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextZero.Value());
        ReadF('TextZero', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextZero_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextZero.Value());
        ReadTemporalF('TextZero', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextZero_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextZero.Value());
        ReadDateTimeF('TextZero', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextFalse()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextFalse.Value());
        ReadF('TextFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextFalse_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextFalse.Value());
        ReadTemporalF('TextFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextFalse_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextFalse.Value());
        ReadDateTimeF('TextFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrueSpaced()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrueSpaced.Value());
        ReadF('TextTrueSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrueSpaced_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrueSpaced.Value());
        ReadTemporalF('TextTrueSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextTrueSpaced_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrueSpaced.Value());
        ReadDateTimeF('TextTrueSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextIntSpaced()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextIntSpaced.Value());
        ReadF('TextIntSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextIntSpaced_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextIntSpaced.Value());
        ReadTemporalF('TextIntSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextIntSpaced_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextIntSpaced.Value());
        ReadDateTimeF('TextIntSpaced', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextPlus()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextPlus.Value());
        ReadF('TextPlus', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextPlus_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextPlus.Value());
        ReadTemporalF('TextPlus', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextPlus_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextPlus.Value());
        ReadDateTimeF('TextPlus', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBig()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBig.Value());
        ReadF('TextBig', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBig_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBig.Value());
        ReadTemporalF('TextBig', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextBig_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBig.Value());
        ReadDateTimeF('TextBig', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextExp()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextExp.Value());
        ReadF('TextExp', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextExp_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextExp.Value());
        ReadTemporalF('TextExp', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TextExp_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextExp.Value());
        ReadDateTimeF('TextExp', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeEmpty()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeEmpty.Value());
        ReadF('CodeEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeEmpty.Value());
        ReadTemporalF('CodeEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeEmpty.Value());
        ReadDateTimeF('CodeEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeWord()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeWord.Value());
        ReadF('CodeWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeWord_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeWord.Value());
        ReadTemporalF('CodeWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeWord_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeWord.Value());
        ReadDateTimeF('CodeWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeNum()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeNum.Value());
        ReadF('CodeNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeNum_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeNum.Value());
        ReadTemporalF('CodeNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_CodeNum_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeNum.Value());
        ReadDateTimeF('CodeNum', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int0()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int0.Value());
        ReadF('Int0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int0_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int0.Value());
        ReadTemporalF('Int0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int0_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int0.Value());
        ReadDateTimeF('Int0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1.Value());
        ReadF('Int1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1.Value());
        ReadTemporalF('Int1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1.Value());
        ReadDateTimeF('Int1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int5()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int5.Value());
        ReadF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int5_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int5.Value());
        ReadTemporalF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int5_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int5.Value());
        ReadDateTimeF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BigInt5()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BigInt5.Value());
        ReadF('BigInt5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BigInt5_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BigInt5.Value());
        ReadTemporalF('BigInt5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BigInt5_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BigInt5.Value());
        ReadDateTimeF('BigInt5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec0()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec0.Value());
        ReadF('Dec0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec0_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec0.Value());
        ReadTemporalF('Dec0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec0_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec0.Value());
        ReadDateTimeF('Dec0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec2()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec2.Value());
        ReadF('Dec2', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec2_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec2.Value());
        ReadTemporalF('Dec2', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec2_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec2.Value());
        ReadDateTimeF('Dec2', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec25()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec25.Value());
        ReadF('Dec25', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec25_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec25.Value());
        ReadTemporalF('Dec25', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dec25_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec25.Value());
        ReadDateTimeF('Dec25', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1000()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1000.Value());
        ReadF('Int1000', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1000_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1000.Value());
        ReadTemporalF('Int1000', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Int1000_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1000.Value());
        ReadDateTimeF('Int1000', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_IntNegative()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.IntNegative.Value());
        ReadF('IntNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_IntNegative_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.IntNegative.Value());
        ReadTemporalF('IntNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_IntNegative_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.IntNegative.Value());
        ReadDateTimeF('IntNegative', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DecThousand()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DecThousand.Value());
        ReadF('DecThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DecThousand_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DecThousand.Value());
        ReadTemporalF('DecThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DecThousand_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DecThousand.Value());
        ReadDateTimeF('DecThousand', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolFalse()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolFalse.Value());
        ReadF('BoolFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolFalse_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolFalse.Value());
        ReadTemporalF('BoolFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolFalse_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolFalse.Value());
        ReadDateTimeF('BoolFalse', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolTrue()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolTrue.Value());
        ReadF('BoolTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolTrue_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolTrue.Value());
        ReadTemporalF('BoolTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_BoolTrue_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolTrue.Value());
        ReadDateTimeF('BoolTrue', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsIntegerF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsDecimalF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsBooleanF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsDateF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsTimeF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateBlank_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadDateTimeF('DateBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsIntegerF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsDecimalF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsBooleanF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsDateF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsTimeF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DateSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadDateTimeF('DateSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsIntegerF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsDecimalF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsBooleanF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsDateF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsTimeF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeBlank_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadDateTimeF('TimeBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsIntegerF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsDecimalF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsBooleanF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsDateF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsTimeF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_TimeSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadDateTimeF('TimeSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsIntegerF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsDecimalF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsBooleanF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsDateF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsTimeF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtBlank_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadDateTimeF('DtBlank', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_AsInteger()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsIntegerF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_AsDecimal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsDecimalF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_AsBoolean()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsBooleanF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_AsDate()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsDateF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_AsTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsTimeF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DtSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadDateTimeF('DtSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dur0()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dur0.Value());
        ReadF('Dur0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dur0_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dur0.Value());
        ReadTemporalF('Dur0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Dur0_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dur0.Value());
        ReadDateTimeF('Dur0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DurSet()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DurSet.Value());
        ReadF('DurSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DurSet_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DurSet.Value());
        ReadTemporalF('DurSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_DurSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DurSet.Value());
        ReadDateTimeF('DurSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt0()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt0.Value());
        ReadF('Opt0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt0_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt0.Value());
        ReadTemporalF('Opt0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt0_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt0.Value());
        ReadDateTimeF('Opt0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt1()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt1.Value());
        ReadF('Opt1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt1_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt1.Value());
        ReadTemporalF('Opt1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Opt1_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt1.Value());
        ReadDateTimeF('Opt1', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum0()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum0.Value());
        ReadF('Enum0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum0_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum0.Value());
        ReadTemporalF('Enum0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum0_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum0.Value());
        ReadDateTimeF('Enum0', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum5()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum5.Value());
        ReadF('Enum5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum5_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum5.Value());
        ReadTemporalF('Enum5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_Enum5_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum5.Value());
        ReadDateTimeF('Enum5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidNull()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidNull.Value());
        ReadF('GuidNull', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidNull_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidNull.Value());
        ReadTemporalF('GuidNull', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidNull_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidNull.Value());
        ReadDateTimeF('GuidNull', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidSet()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidSet.Value());
        ReadF('GuidSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidSet_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidSet.Value());
        ReadTemporalF('GuidSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_GuidSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidSet.Value());
        ReadDateTimeF('GuidSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaEmpty()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaEmpty.Value());
        ReadF('FormulaEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaEmpty.Value());
        ReadTemporalF('FormulaEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaEmpty.Value());
        ReadDateTimeF('FormulaEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaSet()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaSet.Value());
        ReadF('FormulaSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaSet_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaSet.Value());
        ReadTemporalF('FormulaSet', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Field_FormulaSet_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaSet.Value());
        ReadDateTimeF('FormulaSet', '');
        F.Close();
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "LT ASC Row";
    begin
        // A test that an uncatchable exception ended left its page open.
        if TryCloseF() then;
        Observer.Discard();
        Row.DeleteAll();
    end;

    local procedure InsertRow()
    var
        Row: Record "LT ASC Row";
    begin
        Row.Init();
        Row."No." := 'R1';
        Row.TextBlank := ' ';
        Row.TextWord := 'abc';
        Row.TextNum := '12';
        Row.TextDec := '12.5';
        Row.TextYes := 'Yes';
        Row.TextTrue := 'true';
        Row.TextDate := '2024-02-01';
        Row.TextTime := '10:20:30';
        Row.TextLocalDate := Format(DMY2Date(1, 2, 2024));
        Row.TextThousand := '1,000';
        Row.TextNegative := '-5';
        Row.TextNo := 'No';
        Row.TextZero := '0';
        Row.TextFalse := 'false';
        Row.TextTrueSpaced := ' True ';
        Row.TextIntSpaced := ' 12 ';
        Row.TextPlus := '+12';
        Row.TextBig := '2147483648';
        Row.TextExp := '1e3';
        Row.CodeWord := 'ABC';
        Row.CodeNum := '12';
        Row.Int1 := 1;
        Row.Int5 := 5;
        Row.BigInt5 := 5;
        Row.Dec2 := 2;
        Row.Dec25 := 2.5;
        Row.Int1000 := 1000;
        Row.IntNegative := -5;
        Row.DecThousand := 1234.5;
        Row.BoolTrue := true;
        Row.DateSet := DMY2Date(1, 2, 2024);
        Row.TimeSet := 102030T;
        Row.DtSet := CreateDateTime(DMY2Date(1, 2, 2024), 102030T);
        Row.DurSet := 3000;
        Row.Opt1 := 1;
        Row.Enum5 := "LT ASC Kind"::Five;
        Row.GuidSet := '{11111111-2222-3333-4444-555555555555}';
        Evaluate(Row.FormulaSet, '<1D>');
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryCloseF()
    begin
        F.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsInteger(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsInteger(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsInteger(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsInteger(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsInteger(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsInteger(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsInteger(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsInteger(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsInteger(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsInteger(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsInteger(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsInteger(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsInteger(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsInteger(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsInteger(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsInteger(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsInteger(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsInteger(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsInteger(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsInteger(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsInteger(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsInteger(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsInteger(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsInteger(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsInteger(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsInteger(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsInteger(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsInteger(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsInteger(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsInteger(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsInteger(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsInteger(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsInteger(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsInteger(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsInteger(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsInteger(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsInteger(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsInteger(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsInteger(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsInteger(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsInteger(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsInteger(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsInteger(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsInteger(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsInteger(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsInteger(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsInteger(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDecimal(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDecimal(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsDecimal(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsDecimal(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsDecimal(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsDecimal(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsDecimal(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsDecimal(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsDecimal(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsDecimal(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsDecimal(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsDecimal(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsDecimal(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsDecimal(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsDecimal(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsDecimal(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsDecimal(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsDecimal(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsDecimal(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsDecimal(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsDecimal(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsDecimal(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDecimal(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsDecimal(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsDecimal(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsDecimal(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsDecimal(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsDecimal(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsDecimal(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsDecimal(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsDecimal(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsDecimal(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsDecimal(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsDecimal(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsDecimal(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsDecimal(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsDecimal(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsDecimal(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsDecimal(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsDecimal(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsDecimal(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsDecimal(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsDecimal(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsDecimal(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsDecimal(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsDecimal(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsDecimal(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsBoolean(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsBoolean(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsBoolean(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsBoolean(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsBoolean(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsBoolean(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsBoolean(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsBoolean(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsBoolean(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsBoolean(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsBoolean(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsBoolean(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsBoolean(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsBoolean(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsBoolean(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsBoolean(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsBoolean(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsBoolean(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsBoolean(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsBoolean(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsBoolean(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsBoolean(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsBoolean(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsBoolean(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsBoolean(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsBoolean(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsBoolean(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsBoolean(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsBoolean(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsBoolean(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsBoolean(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsBoolean(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsBoolean(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsBoolean(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsBoolean(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsBoolean(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsBoolean(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsBoolean(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsBoolean(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsBoolean(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsBoolean(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsBoolean(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsBoolean(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsBoolean(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsBoolean(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsBoolean(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsBoolean(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDate(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDate(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsDate(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsDate(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsDate(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsDate(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsDate(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsDate(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsDate(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsDate(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsDate(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsDate(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsDate(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsDate(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsDate(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsDate(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsDate(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsDate(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsDate(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsDate(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsDate(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsDate(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsDate(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsDate(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDate(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsDate(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsDate(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsDate(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsDate(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsDate(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsDate(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsDate(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsDate(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsDate(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsDate(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsDate(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsDate(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsDate(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsDate(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsDate(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsDate(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsDate(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsDate(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsDate(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsDate(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsDate(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsDate(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsDate(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsDate(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsTime(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsTime(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsTime(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsTime(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsTime(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsTime(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsTime(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsTime(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsTime(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsTime(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsTime(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsTime(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsTime(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsTime(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsTime(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsTime(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsTime(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsTime(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsTime(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsTime(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsTime(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsTime(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsTime(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsTime(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsTime(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsTime(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsTime(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsTime(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsTime(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsTime(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsTime(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsTime(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsTime(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsTime(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsTime(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsTime(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsTime(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsTime(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsTime(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsTime(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsTime(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsTime(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsTime(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDateTime(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDateTime(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsDateTime(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsDateTime(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsDateTime(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsDateTime(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsDateTime(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsDateTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsDateTime(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsDateTime(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsDateTime(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsDateTime(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsDateTime(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsDateTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsDateTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsDateTime(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsDateTime(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsDateTime(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsDateTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsDateTime(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsDateTime(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsDateTime(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsDateTime(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDateTime(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsDateTime(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsDateTime(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsDateTime(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsDateTime(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsDateTime(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsDateTime(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsDateTime(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsDateTime(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsDateTime(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsDateTime(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsDateTime(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsDateTime(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsDateTime(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsDateTime(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsDateTime(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsDateTime(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsDateTime(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsDateTime(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsDateTime(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsDateTime(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsDateTime(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsDateTime(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsDateTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsDateTime(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerF(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
        if TryAsDecimalF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
        if TryAsBooleanF(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadTemporalF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
        if TryAsTimeF(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsIntegerF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerF(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanF(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeF(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadDateTimeF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
    end;
}
