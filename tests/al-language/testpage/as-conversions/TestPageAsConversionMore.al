// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: TestPage field As*() for controls with DecimalPlaces, AutoFormatType and OptionCaption, for AsTime() at the end of a
//   day, through Page.RunModal and Trap, and AsDateTime() on a list with no row (al-runner 10736, runner PR 11307).
// Result: observing.
// BC versions: 27-29

codeunit 84442 "LT ASC More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Wanted: Text;
        WantedMethods: Text;

    [Test]
    procedure TestField_As_PropPlaces2_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.Places2.Value());
        ReadProp(P, 'Places2', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropPlaces0_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.Places0.Value());
        ReadProp(P, 'Places0', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropAutoAmount_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.AutoAmount.Value());
        ReadProp(P, 'AutoAmount', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropCaptionFirst_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.CaptionFirst.Value());
        ReadProp(P, 'CaptionFirst', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropCaptionSecond_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.CaptionSecond.Value());
        ReadProp(P, 'CaptionSecond', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropBelowDay_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.BelowDay.Value());
        ReadProp(P, 'BelowDay', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropWholeDay_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.WholeDay.Value());
        ReadProp(P, 'WholeDay', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_PropPastDay_ResultPerMethod()
    var
        P: TestPage "LT ASC Prop";
    begin
        Initialize();
        P.OpenView();
        Observer.Observe('value', P.PastDay.Value());
        ReadProp(P, 'PastDay', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapTextNum_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'TextNum', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalTextNum_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'TextNum';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapTextWord_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'TextWord', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalTextWord_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'TextWord';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapInt5_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'Int5', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalInt5_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'Int5';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapDec25_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'Dec25', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalDec25_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'Dec25';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapBoolTrue_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'BoolTrue', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalBoolTrue_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'BoolTrue';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapOpt1_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'Opt1', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalOpt1_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'Opt1';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapDurSet_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'DurSet', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalDurSet_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'DurSet';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapGuidSet_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'GuidSet', 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalGuidSet_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'GuidSet';
        WantedMethods := 'AsInteger,AsDecimal,AsBoolean,AsDate,AsTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapDateSet_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'DateSet', 'AsBoolean,AsDate,AsTime,AsDateTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalDateSet_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'DateSet';
        WantedMethods := 'AsBoolean,AsDate,AsTime,AsDateTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapTimeSet_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'TimeSet', 'AsBoolean,AsDate,AsTime,AsDateTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalTimeSet_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'TimeSet';
        WantedMethods := 'AsBoolean,AsDate,AsTime,AsDateTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_TrapDtSet_ResultPerMethod()
    var
        P: TestPage "LT ASC Vars";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"LT ASC Vars");
        ReadVars(P, 'DtSet', 'AsBoolean,AsDate,AsTime,AsDateTime');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('VarsModal')]
    procedure TestField_As_ModalDtSet_ResultPerMethod()
    begin
        Initialize();
        Wanted := 'DtSet';
        WantedMethods := 'AsBoolean,AsDate,AsTime,AsDateTime';
        Page.RunModal(Page::"LT ASC Vars");
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowCodeEmpty_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.CodeEmpty.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowDec0_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.Dec0.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowBoolFalse_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.BoolFalse.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowOpt0_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.Opt0.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowEnum0_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.Enum0.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowBigInt5_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.BigInt5.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowDateBlank_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.DateBlank.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowTimeBlank_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.TimeBlank.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowDur0_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.Dur0.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowGuidNull_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.GuidNull.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    [Test]
    procedure TestField_As_NoRowFormulaEmpty_AsDateTime()
    var
        P: TestPage "LT ASC Empty";
        Answer: Text;
    begin
        Initialize();
        P.OpenView();
        Answer := Format(P.FormulaEmpty.AsDateTime(), 0, 9);
        Observer.Observe('AsDateTime', 'ok ' + Answer);
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "LT ASC Row";
    begin
        Observer.Discard();
        Row.DeleteAll();
    end;

    [ModalPageHandler]
    procedure VarsModal(var P: TestPage "LT ASC Vars")
    begin
        ReadVars(P, Wanted, WantedMethods);
    end;

    [TryFunction]
    local procedure TryProp(var P: TestPage "LT ASC Prop"; Which: Text; Method: Text; var Answer: Text)
    begin
        case Which + '.' + Method of
            'Places2.AsInteger':
                Answer := Format(P.Places2.AsInteger(), 0, 9);
            'Places2.AsDecimal':
                Answer := Format(P.Places2.AsDecimal(), 0, 9);
            'Places2.AsBoolean':
                Answer := Format(P.Places2.AsBoolean(), 0, 9);
            'Places2.AsDate':
                Answer := Format(P.Places2.AsDate(), 0, 9);
            'Places2.AsTime':
                Answer := Format(P.Places2.AsTime(), 0, 9);
            'Places0.AsInteger':
                Answer := Format(P.Places0.AsInteger(), 0, 9);
            'Places0.AsDecimal':
                Answer := Format(P.Places0.AsDecimal(), 0, 9);
            'Places0.AsBoolean':
                Answer := Format(P.Places0.AsBoolean(), 0, 9);
            'Places0.AsDate':
                Answer := Format(P.Places0.AsDate(), 0, 9);
            'Places0.AsTime':
                Answer := Format(P.Places0.AsTime(), 0, 9);
            'AutoAmount.AsInteger':
                Answer := Format(P.AutoAmount.AsInteger(), 0, 9);
            'AutoAmount.AsDecimal':
                Answer := Format(P.AutoAmount.AsDecimal(), 0, 9);
            'AutoAmount.AsBoolean':
                Answer := Format(P.AutoAmount.AsBoolean(), 0, 9);
            'AutoAmount.AsDate':
                Answer := Format(P.AutoAmount.AsDate(), 0, 9);
            'AutoAmount.AsTime':
                Answer := Format(P.AutoAmount.AsTime(), 0, 9);
            'CaptionFirst.AsInteger':
                Answer := Format(P.CaptionFirst.AsInteger(), 0, 9);
            'CaptionFirst.AsDecimal':
                Answer := Format(P.CaptionFirst.AsDecimal(), 0, 9);
            'CaptionFirst.AsBoolean':
                Answer := Format(P.CaptionFirst.AsBoolean(), 0, 9);
            'CaptionFirst.AsDate':
                Answer := Format(P.CaptionFirst.AsDate(), 0, 9);
            'CaptionFirst.AsTime':
                Answer := Format(P.CaptionFirst.AsTime(), 0, 9);
            'CaptionSecond.AsInteger':
                Answer := Format(P.CaptionSecond.AsInteger(), 0, 9);
            'CaptionSecond.AsDecimal':
                Answer := Format(P.CaptionSecond.AsDecimal(), 0, 9);
            'CaptionSecond.AsBoolean':
                Answer := Format(P.CaptionSecond.AsBoolean(), 0, 9);
            'CaptionSecond.AsDate':
                Answer := Format(P.CaptionSecond.AsDate(), 0, 9);
            'CaptionSecond.AsTime':
                Answer := Format(P.CaptionSecond.AsTime(), 0, 9);
            'BelowDay.AsInteger':
                Answer := Format(P.BelowDay.AsInteger(), 0, 9);
            'BelowDay.AsDecimal':
                Answer := Format(P.BelowDay.AsDecimal(), 0, 9);
            'BelowDay.AsBoolean':
                Answer := Format(P.BelowDay.AsBoolean(), 0, 9);
            'BelowDay.AsDate':
                Answer := Format(P.BelowDay.AsDate(), 0, 9);
            'BelowDay.AsTime':
                Answer := Format(P.BelowDay.AsTime(), 0, 9);
            'WholeDay.AsInteger':
                Answer := Format(P.WholeDay.AsInteger(), 0, 9);
            'WholeDay.AsDecimal':
                Answer := Format(P.WholeDay.AsDecimal(), 0, 9);
            'WholeDay.AsBoolean':
                Answer := Format(P.WholeDay.AsBoolean(), 0, 9);
            'WholeDay.AsDate':
                Answer := Format(P.WholeDay.AsDate(), 0, 9);
            'WholeDay.AsTime':
                Answer := Format(P.WholeDay.AsTime(), 0, 9);
            'PastDay.AsInteger':
                Answer := Format(P.PastDay.AsInteger(), 0, 9);
            'PastDay.AsDecimal':
                Answer := Format(P.PastDay.AsDecimal(), 0, 9);
            'PastDay.AsBoolean':
                Answer := Format(P.PastDay.AsBoolean(), 0, 9);
            'PastDay.AsDate':
                Answer := Format(P.PastDay.AsDate(), 0, 9);
            'PastDay.AsTime':
                Answer := Format(P.PastDay.AsTime(), 0, 9);
        end;
    end;

    local procedure ReadProp(var P: TestPage "LT ASC Prop"; Which: Text; Methods: Text)
    var
        Method: Text;
        Answer: Text;
    begin
        foreach Method in Methods.Split(',') do
            if TryProp(P, Which, Method, Answer) then
                Observer.Observe(Method, 'ok ' + Answer)
            else
                Observer.ObserveError(Method);
    end;

    [TryFunction]
    local procedure TryVars(var P: TestPage "LT ASC Vars"; Which: Text; Method: Text; var Answer: Text)
    begin
        case Which + '.' + Method of
            'TextNum.AsInteger':
                Answer := Format(P.TextNum.AsInteger(), 0, 9);
            'TextNum.AsDecimal':
                Answer := Format(P.TextNum.AsDecimal(), 0, 9);
            'TextNum.AsBoolean':
                Answer := Format(P.TextNum.AsBoolean(), 0, 9);
            'TextNum.AsDate':
                Answer := Format(P.TextNum.AsDate(), 0, 9);
            'TextNum.AsTime':
                Answer := Format(P.TextNum.AsTime(), 0, 9);
            'TextWord.AsInteger':
                Answer := Format(P.TextWord.AsInteger(), 0, 9);
            'TextWord.AsDecimal':
                Answer := Format(P.TextWord.AsDecimal(), 0, 9);
            'TextWord.AsBoolean':
                Answer := Format(P.TextWord.AsBoolean(), 0, 9);
            'TextWord.AsDate':
                Answer := Format(P.TextWord.AsDate(), 0, 9);
            'TextWord.AsTime':
                Answer := Format(P.TextWord.AsTime(), 0, 9);
            'Int5.AsInteger':
                Answer := Format(P.Int5.AsInteger(), 0, 9);
            'Int5.AsDecimal':
                Answer := Format(P.Int5.AsDecimal(), 0, 9);
            'Int5.AsBoolean':
                Answer := Format(P.Int5.AsBoolean(), 0, 9);
            'Int5.AsDate':
                Answer := Format(P.Int5.AsDate(), 0, 9);
            'Int5.AsTime':
                Answer := Format(P.Int5.AsTime(), 0, 9);
            'Dec25.AsInteger':
                Answer := Format(P.Dec25.AsInteger(), 0, 9);
            'Dec25.AsDecimal':
                Answer := Format(P.Dec25.AsDecimal(), 0, 9);
            'Dec25.AsBoolean':
                Answer := Format(P.Dec25.AsBoolean(), 0, 9);
            'Dec25.AsDate':
                Answer := Format(P.Dec25.AsDate(), 0, 9);
            'Dec25.AsTime':
                Answer := Format(P.Dec25.AsTime(), 0, 9);
            'BoolTrue.AsInteger':
                Answer := Format(P.BoolTrue.AsInteger(), 0, 9);
            'BoolTrue.AsDecimal':
                Answer := Format(P.BoolTrue.AsDecimal(), 0, 9);
            'BoolTrue.AsBoolean':
                Answer := Format(P.BoolTrue.AsBoolean(), 0, 9);
            'BoolTrue.AsDate':
                Answer := Format(P.BoolTrue.AsDate(), 0, 9);
            'BoolTrue.AsTime':
                Answer := Format(P.BoolTrue.AsTime(), 0, 9);
            'Opt1.AsInteger':
                Answer := Format(P.Opt1.AsInteger(), 0, 9);
            'Opt1.AsDecimal':
                Answer := Format(P.Opt1.AsDecimal(), 0, 9);
            'Opt1.AsBoolean':
                Answer := Format(P.Opt1.AsBoolean(), 0, 9);
            'Opt1.AsDate':
                Answer := Format(P.Opt1.AsDate(), 0, 9);
            'Opt1.AsTime':
                Answer := Format(P.Opt1.AsTime(), 0, 9);
            'DurSet.AsInteger':
                Answer := Format(P.DurSet.AsInteger(), 0, 9);
            'DurSet.AsDecimal':
                Answer := Format(P.DurSet.AsDecimal(), 0, 9);
            'DurSet.AsBoolean':
                Answer := Format(P.DurSet.AsBoolean(), 0, 9);
            'DurSet.AsDate':
                Answer := Format(P.DurSet.AsDate(), 0, 9);
            'DurSet.AsTime':
                Answer := Format(P.DurSet.AsTime(), 0, 9);
            'GuidSet.AsInteger':
                Answer := Format(P.GuidSet.AsInteger(), 0, 9);
            'GuidSet.AsDecimal':
                Answer := Format(P.GuidSet.AsDecimal(), 0, 9);
            'GuidSet.AsBoolean':
                Answer := Format(P.GuidSet.AsBoolean(), 0, 9);
            'GuidSet.AsDate':
                Answer := Format(P.GuidSet.AsDate(), 0, 9);
            'GuidSet.AsTime':
                Answer := Format(P.GuidSet.AsTime(), 0, 9);
            'DateSet.AsBoolean':
                Answer := Format(P.DateSet.AsBoolean(), 0, 9);
            'DateSet.AsDate':
                Answer := Format(P.DateSet.AsDate(), 0, 9);
            'DateSet.AsTime':
                Answer := Format(P.DateSet.AsTime(), 0, 9);
            'DateSet.AsDateTime':
                Answer := Format(P.DateSet.AsDateTime(), 0, 9);
            'TimeSet.AsBoolean':
                Answer := Format(P.TimeSet.AsBoolean(), 0, 9);
            'TimeSet.AsDate':
                Answer := Format(P.TimeSet.AsDate(), 0, 9);
            'TimeSet.AsTime':
                Answer := Format(P.TimeSet.AsTime(), 0, 9);
            'TimeSet.AsDateTime':
                Answer := Format(P.TimeSet.AsDateTime(), 0, 9);
            'DtSet.AsBoolean':
                Answer := Format(P.DtSet.AsBoolean(), 0, 9);
            'DtSet.AsDate':
                Answer := Format(P.DtSet.AsDate(), 0, 9);
            'DtSet.AsTime':
                Answer := Format(P.DtSet.AsTime(), 0, 9);
            'DtSet.AsDateTime':
                Answer := Format(P.DtSet.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadVars(var P: TestPage "LT ASC Vars"; Which: Text; Methods: Text)
    var
        Method: Text;
        Answer: Text;
    begin
        foreach Method in Methods.Split(',') do
            if TryVars(P, Which, Method, Answer) then
                Observer.Observe(Method, 'ok ' + Answer)
            else
                Observer.ObserveError(Method);
    end;
}
