// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), the objects of TypedDecimalObjects.al
// Probe: how many decimal places a test page control takes, per DecimalPlaces and AutoFormat on the table field, the page
//   control, a page extension and a page variable.
// Result: asserted. Text with one place more than the control takes is refused. A Decimal handed to the same control is
//   rounded to that number of places, without an error.
// Values observed on 28.5.

codeunit 63210 "TP Typed Decimal Limit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it

    [Test]
    procedure Table_0To2()
    begin
        Limit('T02', '');
        Observer.Expect('refused|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure Table_3To3()
    begin
        Limit('T33', '');
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure Table_2To5()
    begin
        Limit('T25', '');
        Observer.Expect('refused|text', 'Validation error for Field: T25,  Message = ''Your entry of ''1.123456'' is not an acceptable value for ''T25''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12345');
        Observer.Expect('shown', '1.12345');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12346');
        Observer.Expect('decimal stored', '1.12346');
        Observer.Expect('stored 1.1234567 shows', '1.12346');
        Observer.Verify();
    end;

    [Test]
    procedure Table_0To0()
    begin
        Limit('T00', '');
        Observer.Expect('refused|text', 'Validation error for Field: T00,  Message = ''Your entry of ''1.1'' is not an acceptable value for ''T00''. The field can have a maximum of 0 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '');
        Observer.Expect('shown', '0');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1');
        Observer.Expect('decimal stored', '1');
        Observer.Expect('stored 1.1234567 shows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Table_0To5()
    begin
        Limit('T05', '');
        Observer.Expect('refused|text', 'Validation error for Field: T05,  Message = ''Your entry of ''1.123456'' is not an acceptable value for ''T05''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12345');
        Observer.Expect('shown', '1.12345');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12346');
        Observer.Expect('decimal stored', '1.12346');
        Observer.Expect('stored 1.1234567 shows', '1.12346');
        Observer.Verify();
    end;

    [Test]
    procedure Table_SingleNumber()
    begin
        Limit('TOne', '');
        Observer.Expect('refused|text', 'Validation error for Field: TOne,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TOne''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure Table_MinimumOnly()
    begin
        Limit('TMinOnly', '');
        Observer.Expect('refused|text', 'Validation error for Field: TMinOnly,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TMinOnly''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure Table_0To18()
    begin
        Limit('T018', '');
        Observer.Expect('accepted', '1.1234567');
        Observer.Expect('shown', '1.1234567');
        Observer.Expect('stored', '1.1234567');
        Observer.Expect('decimal shown', '1.1234567');
        Observer.Expect('decimal stored', '1.1234567');
        Observer.Expect('stored 1.1234567 shows', '1.1234567');
        Observer.Verify();
    end;

    [Test]
    procedure Table_NoProperty()
    begin
        Limit('TNone', '');
        Observer.Expect('refused|text', 'Validation error for Field: TNone,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure A1()
    begin
        Limit('A1', '');
        Observer.Expect('refused|text', 'Validation error for Field: A1,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''A1''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure A1Cur_ThreePlacesCurrency()
    begin
        Limit('A1Cur', 'TPDPTHREE');
        Observer.Expect('refused|text', 'Validation error for Field: A1Cur,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''A1Cur''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure A1Cur_NoPlacesCurrency()
    begin
        Limit('A1Cur', 'TPDPZERO');
        Observer.Expect('refused|text', 'Validation error for Field: A1Cur,  Message = ''Your entry of ''1.1'' is not an acceptable value for ''A1Cur''. The field can have a maximum of 0 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '');
        Observer.Expect('shown', '0');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1');
        Observer.Expect('decimal stored', '1');
        Observer.Expect('stored 1.1234567 shows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure A2()
    begin
        Limit('A2', '');
        Observer.Expect('refused|text', 'Validation error for Field: A2,  Message = ''Your entry of ''1.123456'' is not an acceptable value for ''A2''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12345');
        Observer.Expect('shown', '1.12345');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12346');
        Observer.Expect('decimal stored', '1.12346');
        Observer.Expect('stored 1.1234567 shows', '1.12346');
        Observer.Verify();
    end;

    [Test]
    procedure A2Cur_ThreePlacesCurrency()
    begin
        Limit('A2Cur', 'TPDPTHREE');
        Observer.Expect('refused|text', 'Validation error for Field: A2Cur,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''A2Cur''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.1235');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure A2Cur_NoPlacesCurrency()
    begin
        Limit('A2Cur', 'TPDPZERO');
        Observer.Expect('refused|text', 'Validation error for Field: A2Cur,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''A2Cur''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0.0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure A10()
    begin
        Limit('A10', '');
        Observer.Expect('refused|text', 'Validation error for Field: A10,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''A10''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0.0000');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.1235');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure A11()
    begin
        Limit('A11', '');
        Observer.Expect('refused|text', 'Validation error for Field: A11,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''A11''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure A1Dp()
    begin
        Limit('A1Dp', '');
        Observer.Expect('refused|text', 'Validation error for Field: A1Dp,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''A1Dp''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure A10Dp()
    begin
        Limit('A10Dp', '');
        Observer.Expect('refused|text', 'Validation error for Field: A10Dp,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''A10Dp''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0.0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PTight()
    begin
        Limit('PTight', '');
        Observer.Expect('refused|text', 'Validation error for Field: PTight,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''T05''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PWide()
    begin
        Limit('PWide', '');
        Observer.Expect('refused|text', 'Validation error for Field: PWide,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PDp()
    begin
        Limit('PDp', '');
        Observer.Expect('refused|text', 'Validation error for Field: PDp,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TNone''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure PMinOnly()
    begin
        Limit('PMinOnly', '');
        Observer.Expect('refused|text', 'Validation error for Field: PMinOnly,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TNone''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure PMinOverMax()
    begin
        Limit('PMinOverMax', '');
        Observer.Expect('refused|text', 'Validation error for Field: PMinOverMax,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA1()
    begin
        Limit('PA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA1,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA1Cur_ThreePlacesCurrency()
    begin
        Limit('PA1Cur', 'TPDPTHREE');
        Observer.Expect('refused|text', 'Validation error for Field: PA1Cur,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TNone''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure PA1Cur_NoPlacesCurrency()
    begin
        Limit('PA1Cur', 'TPDPZERO');
        Observer.Expect('refused|text', 'Validation error for Field: PA1Cur,  Message = ''Your entry of ''1.1'' is not an acceptable value for ''TNone''. The field can have a maximum of 0 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '');
        Observer.Expect('shown', '0');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1');
        Observer.Expect('decimal stored', '1');
        Observer.Expect('stored 1.1234567 shows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure PA2()
    begin
        Limit('PA2', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA2,  Message = ''Your entry of ''1.123456'' is not an acceptable value for ''TNone''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12345');
        Observer.Expect('shown', '1.12345');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12346');
        Observer.Expect('decimal stored', '1.12346');
        Observer.Expect('stored 1.1234567 shows', '1.12346');
        Observer.Verify();
    end;

    [Test]
    procedure PA2Cur_ThreePlacesCurrency()
    begin
        Limit('PA2Cur', 'TPDPTHREE');
        Observer.Expect('refused|text', 'Validation error for Field: PA2Cur,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''TNone''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.1235');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure PA2Cur_NoPlacesCurrency()
    begin
        Limit('PA2Cur', 'TPDPZERO');
        Observer.Expect('refused|text', 'Validation error for Field: PA2Cur,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''TNone''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PA10()
    begin
        Limit('PA10', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''TNone''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PA10Var()
    begin
        Limit('PA10Var', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10Var,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''TNone''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '1.123');
        Observer.Expect('stored 1.1234567 shows', '1.123');
        Observer.Verify();
    end;

    [Test]
    procedure PA10Plain()
    begin
        Limit('PA10Plain', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10Plain,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA10Digits()
    begin
        Limit('PA10Digits', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10Digits,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA1OverDp()
    begin
        Limit('PA1OverDp', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA1OverDp,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''T33''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.120');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA10OverDp()
    begin
        Limit('PA10OverDp', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10OverDp,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''T33''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0.000');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.100');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PDpOverA1()
    begin
        Limit('PDpOverA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PDpOverA1,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''A1''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PDpOverA10()
    begin
        Limit('PDpOverA10', '');
        Observer.Expect('refused|text', 'Validation error for Field: PDpOverA10,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''A10''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0.0000');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.1235');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure PDpAndA1()
    begin
        Limit('PDpAndA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PDpAndA1,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PBlankZero()
    begin
        Limit('PBlankZero', '');
        Observer.Expect('refused|text', 'Validation error for Field: PBlankZero,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA10OverA1()
    begin
        Limit('PA10OverA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10OverA1,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''A1''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.10');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure PA10WideOverA1()
    begin
        Limit('PA10WideOverA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10WideOverA1,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''A1''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure PA10WideOverDp()
    begin
        Limit('PA10WideOverDp', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA10WideOverDp,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''T02''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure PA1OverA10()
    begin
        Limit('PA1OverA10', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA1OverA10,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''A10''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0.0000');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.1200');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure PA2OverA1()
    begin
        Limit('PA2OverA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: PA2OverA1,  Message = ''Your entry of ''1.123456'' is not an acceptable value for ''A1''. The field can have a maximum of 5 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12345');
        Observer.Expect('shown', '1.12345');
        Observer.Expect('stored', '0.00');
        Observer.Expect('decimal shown', '1.12346');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12346');
        Observer.Verify();
    end;

    [Test]
    procedure VNone()
    begin
        Limit('VNone', '');
        Observer.Expect('refused|text', 'Validation error for Field: VNone,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''VNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0.00');
        Observer.Verify();
    end;

    [Test]
    procedure V03()
    begin
        Limit('V03', '');
        Observer.Expect('refused|text', 'Validation error for Field: V03,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''V03''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure VA1()
    begin
        Limit('VA1', '');
        Observer.Expect('refused|text', 'Validation error for Field: VA1,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''VA1''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0.00');
        Observer.Verify();
    end;

    [Test]
    procedure VA1Cur_ThreePlacesCurrency()
    begin
        Limit('VA1Cur', 'TPDPTHREE');
        Observer.Expect('refused|text', 'Validation error for Field: VA1Cur,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''VA1Cur''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0.000');
        Observer.Verify();
    end;

    [Test]
    procedure VA1Cur_NoPlacesCurrency()
    begin
        Limit('VA1Cur', 'TPDPZERO');
        Observer.Expect('refused|text', 'Validation error for Field: VA1Cur,  Message = ''Your entry of ''1.1'' is not an acceptable value for ''VA1Cur''. The field can have a maximum of 0 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '');
        Observer.Expect('shown', '0');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure VA10()
    begin
        Limit('VA10', '');
        Observer.Expect('refused|text', 'Validation error for Field: VA10,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''VA10''. The field can have a maximum of 1 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0.0');
        Observer.Verify();
    end;

    [Test]
    procedure VOther()
    begin
        Limit('VOther', '');
        Observer.Expect('refused|text', 'Validation error for Field: VOther,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''VOther''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0.000');
        Observer.Verify();
    end;

    [Test]
    procedure VOtherDp()
    begin
        Limit('VOtherDp', '');
        Observer.Expect('refused|text', 'Validation error for Field: VOtherDp,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''VOtherDp''. The field can have a maximum of 1 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure VLine()
    begin
        Limit('VLine', '');
        Observer.Expect('refused|text', 'Validation error for Field: VLine,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''VLine''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure VSum()
    begin
        Limit('VSum', '');
        Observer.Expect('refused|text', 'Validation error for Field: VSum,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''VSum''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '0.00');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '0.00');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure VProc()
    begin
        Limit('VProc', '');
        Observer.Expect('refused|text', 'Validation error for Field: VProc,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''VProc''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '0.00');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '0.00');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure NamedCtl()
    begin
        Limit('NamedCtl', '');
        Observer.Expect('refused|text', 'Validation error for Field: NamedCtl,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''Unit Price''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure X04Ctl()
    begin
        Limit('X04Ctl', '');
        Observer.Expect('refused|text', 'Validation error for Field: X04Ctl,  Message = ''Your entry of ''1.12345'' is not an acceptable value for ''X04''. The field can have a maximum of 4 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1234');
        Observer.Expect('shown', '1.1234');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1235');
        Observer.Expect('decimal stored', '1.1235');
        Observer.Expect('stored 1.1234567 shows', '1.1235');
        Observer.Verify();
    end;

    [Test]
    procedure XNoneCtl()
    begin
        Limit('XNoneCtl', '');
        Observer.Expect('refused|text', 'Validation error for Field: XNoneCtl,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''XNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure XTight()
    begin
        Limit('XTight', '');
        Observer.Expect('refused|text', 'Validation error for Field: XTight,  Message = ''Your entry of ''1.12'' is not an acceptable value for ''X04''. The field can have a maximum of 1 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.1');
        Observer.Expect('shown', '1.1');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.1');
        Observer.Expect('decimal stored', '1.1');
        Observer.Expect('stored 1.1234567 shows', '1.1');
        Observer.Verify();
    end;

    [Test]
    procedure XBase()
    begin
        Limit('XBase', '');
        Observer.Expect('refused|text', 'Validation error for Field: XBase,  Message = ''Your entry of ''1.123'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.12');
        Observer.Expect('shown', '1.12');
        Observer.Expect('stored', '0');
        Observer.Expect('decimal shown', '1.12');
        Observer.Expect('decimal stored', '1.12');
        Observer.Expect('stored 1.1234567 shows', '1.12');
        Observer.Verify();
    end;

    [Test]
    procedure XVar()
    begin
        Limit('XVar', '');
        Observer.Expect('refused|text', 'Validation error for Field: XVar,  Message = ''Your entry of ''1.1234'' is not an acceptable value for ''XVar''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('accepted', '1.123');
        Observer.Expect('shown', '1.123');
        Observer.Expect('stored', '');
        Observer.Expect('decimal shown', '1.123');
        Observer.Expect('decimal stored', '');
        Observer.Expect('stored 1.1234567 shows', '0');
        Observer.Verify();
    end;

    // Types 1.1, 1.12, 1.123, ... until one is refused; then the Decimal 1.1234567 into the same
    // control of a fresh page; then what the control shows for a stored 1.1234567.
    local procedure Limit(Ctl: Text; CurrencyCode: Code[10])
    var
        Card: TestPage "TP Typed Places Card";
        Accepted: Text;
        Digits: Integer;
        Refused: Boolean;
    begin
        Initialize(CurrencyCode);
        Card.OpenEdit();
        Card.GoToKey(1);
        for Digits := 1 to 7 do
            if not Refused then
                if Put(Card, Ctl, CopyStr('1.1234567', 1, 2 + Digits)) then
                    Accepted := CopyStr('1.1234567', 1, 2 + Digits)
                else begin
                    Refused := true;
                    Observer.ObserveError('refused');
                end;
        Observer.Observe('accepted', Accepted);
        Observer.Observe('shown', Shown(Card, Ctl));
        Card.Close();
        Observer.Observe('stored', Stored(Ctl));

        Initialize(CurrencyCode);
        Card.OpenEdit();
        Card.GoToKey(1);
        if not PutDecimal(Card, Ctl, 1.1234567) then
            Observer.ObserveError('decimal');
        Observer.Observe('decimal shown', Shown(Card, Ctl));
        Card.Close();
        Observer.Observe('decimal stored', Stored(Ctl));

        Initialize(CurrencyCode);
        StoreEverywhere(1.1234567);
        Card.OpenEdit();
        Card.GoToKey(1);
        Observer.Observe('stored 1.1234567 shows', Shown(Card, Ctl));
        Card.Close();
    end;

    [TryFunction]
    local procedure Put(var Card: TestPage "TP Typed Places Card"; Ctl: Text; Entry: Text)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'T33':
                Card.T33.SetValue(Entry);
            'T25':
                Card.T25.SetValue(Entry);
            'T00':
                Card.T00.SetValue(Entry);
            'T05':
                Card.T05.SetValue(Entry);
            'TOne':
                Card.TOne.SetValue(Entry);
            'TMinOnly':
                Card.TMinOnly.SetValue(Entry);
            'T018':
                Card.T018.SetValue(Entry);
            'TNone':
                Card.TNone.SetValue(Entry);
            'A1':
                Card.A1.SetValue(Entry);
            'A1Cur':
                Card.A1Cur.SetValue(Entry);
            'A2':
                Card.A2.SetValue(Entry);
            'A2Cur':
                Card.A2Cur.SetValue(Entry);
            'A10':
                Card.A10.SetValue(Entry);
            'A11':
                Card.A11.SetValue(Entry);
            'A1Dp':
                Card.A1Dp.SetValue(Entry);
            'A10Dp':
                Card.A10Dp.SetValue(Entry);
            'PTight':
                Card.PTight.SetValue(Entry);
            'PWide':
                Card.PWide.SetValue(Entry);
            'PDp':
                Card.PDp.SetValue(Entry);
            'PMinOnly':
                Card.PMinOnly.SetValue(Entry);
            'PMinOverMax':
                Card.PMinOverMax.SetValue(Entry);
            'PA1':
                Card.PA1.SetValue(Entry);
            'PA1Cur':
                Card.PA1Cur.SetValue(Entry);
            'PA2':
                Card.PA2.SetValue(Entry);
            'PA2Cur':
                Card.PA2Cur.SetValue(Entry);
            'PA10':
                Card.PA10.SetValue(Entry);
            'PA10Var':
                Card.PA10Var.SetValue(Entry);
            'PA10Plain':
                Card.PA10Plain.SetValue(Entry);
            'PA10Digits':
                Card.PA10Digits.SetValue(Entry);
            'PA1OverDp':
                Card.PA1OverDp.SetValue(Entry);
            'PA10OverDp':
                Card.PA10OverDp.SetValue(Entry);
            'PDpOverA1':
                Card.PDpOverA1.SetValue(Entry);
            'PDpOverA10':
                Card.PDpOverA10.SetValue(Entry);
            'PDpAndA1':
                Card.PDpAndA1.SetValue(Entry);
            'PBlankZero':
                Card.PBlankZero.SetValue(Entry);
            'PA10OverA1':
                Card.PA10OverA1.SetValue(Entry);
            'PA10WideOverA1':
                Card.PA10WideOverA1.SetValue(Entry);
            'PA10WideOverDp':
                Card.PA10WideOverDp.SetValue(Entry);
            'PA1OverA10':
                Card.PA1OverA10.SetValue(Entry);
            'PA2OverA1':
                Card.PA2OverA1.SetValue(Entry);
            'VNone':
                Card.VNone.SetValue(Entry);
            'V03':
                Card.V03.SetValue(Entry);
            'VA1':
                Card.VA1.SetValue(Entry);
            'VA1Cur':
                Card.VA1Cur.SetValue(Entry);
            'VA10':
                Card.VA10.SetValue(Entry);
            'VOther':
                Card.VOther.SetValue(Entry);
            'VOtherDp':
                Card.VOtherDp.SetValue(Entry);
            'VLine':
                Card.VLine.SetValue(Entry);
            'VSum':
                Card.VSum.SetValue(Entry);
            'VProc':
                Card.VProc.SetValue(Entry);
            'NamedCtl':
                Card.NamedCtl.SetValue(Entry);
            'X04Ctl':
                Card.X04Ctl.SetValue(Entry);
            'XNoneCtl':
                Card.XNoneCtl.SetValue(Entry);
            'XTight':
                Card.XTight.SetValue(Entry);
            'XBase':
                Card.XBase.SetValue(Entry);
            'XVar':
                Card.XVar.SetValue(Entry);
        end;
    end;

    [TryFunction]
    local procedure PutDecimal(var Card: TestPage "TP Typed Places Card"; Ctl: Text; Entry: Decimal)
    begin
        case Ctl of
            'T02':
                Card.T02.SetValue(Entry);
            'T33':
                Card.T33.SetValue(Entry);
            'T25':
                Card.T25.SetValue(Entry);
            'T00':
                Card.T00.SetValue(Entry);
            'T05':
                Card.T05.SetValue(Entry);
            'TOne':
                Card.TOne.SetValue(Entry);
            'TMinOnly':
                Card.TMinOnly.SetValue(Entry);
            'T018':
                Card.T018.SetValue(Entry);
            'TNone':
                Card.TNone.SetValue(Entry);
            'A1':
                Card.A1.SetValue(Entry);
            'A1Cur':
                Card.A1Cur.SetValue(Entry);
            'A2':
                Card.A2.SetValue(Entry);
            'A2Cur':
                Card.A2Cur.SetValue(Entry);
            'A10':
                Card.A10.SetValue(Entry);
            'A11':
                Card.A11.SetValue(Entry);
            'A1Dp':
                Card.A1Dp.SetValue(Entry);
            'A10Dp':
                Card.A10Dp.SetValue(Entry);
            'PTight':
                Card.PTight.SetValue(Entry);
            'PWide':
                Card.PWide.SetValue(Entry);
            'PDp':
                Card.PDp.SetValue(Entry);
            'PMinOnly':
                Card.PMinOnly.SetValue(Entry);
            'PMinOverMax':
                Card.PMinOverMax.SetValue(Entry);
            'PA1':
                Card.PA1.SetValue(Entry);
            'PA1Cur':
                Card.PA1Cur.SetValue(Entry);
            'PA2':
                Card.PA2.SetValue(Entry);
            'PA2Cur':
                Card.PA2Cur.SetValue(Entry);
            'PA10':
                Card.PA10.SetValue(Entry);
            'PA10Var':
                Card.PA10Var.SetValue(Entry);
            'PA10Plain':
                Card.PA10Plain.SetValue(Entry);
            'PA10Digits':
                Card.PA10Digits.SetValue(Entry);
            'PA1OverDp':
                Card.PA1OverDp.SetValue(Entry);
            'PA10OverDp':
                Card.PA10OverDp.SetValue(Entry);
            'PDpOverA1':
                Card.PDpOverA1.SetValue(Entry);
            'PDpOverA10':
                Card.PDpOverA10.SetValue(Entry);
            'PDpAndA1':
                Card.PDpAndA1.SetValue(Entry);
            'PBlankZero':
                Card.PBlankZero.SetValue(Entry);
            'PA10OverA1':
                Card.PA10OverA1.SetValue(Entry);
            'PA10WideOverA1':
                Card.PA10WideOverA1.SetValue(Entry);
            'PA10WideOverDp':
                Card.PA10WideOverDp.SetValue(Entry);
            'PA1OverA10':
                Card.PA1OverA10.SetValue(Entry);
            'PA2OverA1':
                Card.PA2OverA1.SetValue(Entry);
            'VNone':
                Card.VNone.SetValue(Entry);
            'V03':
                Card.V03.SetValue(Entry);
            'VA1':
                Card.VA1.SetValue(Entry);
            'VA1Cur':
                Card.VA1Cur.SetValue(Entry);
            'VA10':
                Card.VA10.SetValue(Entry);
            'VOther':
                Card.VOther.SetValue(Entry);
            'VOtherDp':
                Card.VOtherDp.SetValue(Entry);
            'VLine':
                Card.VLine.SetValue(Entry);
            'VSum':
                Card.VSum.SetValue(Entry);
            'VProc':
                Card.VProc.SetValue(Entry);
            'NamedCtl':
                Card.NamedCtl.SetValue(Entry);
            'X04Ctl':
                Card.X04Ctl.SetValue(Entry);
            'XNoneCtl':
                Card.XNoneCtl.SetValue(Entry);
            'XTight':
                Card.XTight.SetValue(Entry);
            'XBase':
                Card.XBase.SetValue(Entry);
            'XVar':
                Card.XVar.SetValue(Entry);
        end;
    end;

    local procedure Shown(var Card: TestPage "TP Typed Places Card"; Ctl: Text): Text
    begin
        case Ctl of
            'T02':
                exit(Card.T02.Value());
            'T33':
                exit(Card.T33.Value());
            'T25':
                exit(Card.T25.Value());
            'T00':
                exit(Card.T00.Value());
            'T05':
                exit(Card.T05.Value());
            'TOne':
                exit(Card.TOne.Value());
            'TMinOnly':
                exit(Card.TMinOnly.Value());
            'T018':
                exit(Card.T018.Value());
            'TNone':
                exit(Card.TNone.Value());
            'A1':
                exit(Card.A1.Value());
            'A1Cur':
                exit(Card.A1Cur.Value());
            'A2':
                exit(Card.A2.Value());
            'A2Cur':
                exit(Card.A2Cur.Value());
            'A10':
                exit(Card.A10.Value());
            'A11':
                exit(Card.A11.Value());
            'A1Dp':
                exit(Card.A1Dp.Value());
            'A10Dp':
                exit(Card.A10Dp.Value());
            'PTight':
                exit(Card.PTight.Value());
            'PWide':
                exit(Card.PWide.Value());
            'PDp':
                exit(Card.PDp.Value());
            'PMinOnly':
                exit(Card.PMinOnly.Value());
            'PMinOverMax':
                exit(Card.PMinOverMax.Value());
            'PA1':
                exit(Card.PA1.Value());
            'PA1Cur':
                exit(Card.PA1Cur.Value());
            'PA2':
                exit(Card.PA2.Value());
            'PA2Cur':
                exit(Card.PA2Cur.Value());
            'PA10':
                exit(Card.PA10.Value());
            'PA10Var':
                exit(Card.PA10Var.Value());
            'PA10Plain':
                exit(Card.PA10Plain.Value());
            'PA10Digits':
                exit(Card.PA10Digits.Value());
            'PA1OverDp':
                exit(Card.PA1OverDp.Value());
            'PA10OverDp':
                exit(Card.PA10OverDp.Value());
            'PDpOverA1':
                exit(Card.PDpOverA1.Value());
            'PDpOverA10':
                exit(Card.PDpOverA10.Value());
            'PDpAndA1':
                exit(Card.PDpAndA1.Value());
            'PBlankZero':
                exit(Card.PBlankZero.Value());
            'PA10OverA1':
                exit(Card.PA10OverA1.Value());
            'PA10WideOverA1':
                exit(Card.PA10WideOverA1.Value());
            'PA10WideOverDp':
                exit(Card.PA10WideOverDp.Value());
            'PA1OverA10':
                exit(Card.PA1OverA10.Value());
            'PA2OverA1':
                exit(Card.PA2OverA1.Value());
            'VNone':
                exit(Card.VNone.Value());
            'V03':
                exit(Card.V03.Value());
            'VA1':
                exit(Card.VA1.Value());
            'VA1Cur':
                exit(Card.VA1Cur.Value());
            'VA10':
                exit(Card.VA10.Value());
            'VOther':
                exit(Card.VOther.Value());
            'VOtherDp':
                exit(Card.VOtherDp.Value());
            'VLine':
                exit(Card.VLine.Value());
            'VSum':
                exit(Card.VSum.Value());
            'VProc':
                exit(Card.VProc.Value());
            'NamedCtl':
                exit(Card.NamedCtl.Value());
            'X04Ctl':
                exit(Card.X04Ctl.Value());
            'XNoneCtl':
                exit(Card.XNoneCtl.Value());
            'XTight':
                exit(Card.XTight.Value());
            'XBase':
                exit(Card.XBase.Value());
            'XVar':
                exit(Card.XVar.Value());
        end;
    end;

    local procedure Stored(Ctl: Text): Text
    var
        Row: Record "TP Typed Places Row";
    begin
        Row.Get(1);
        case Ctl of
            'T02', 'PWide', 'PMinOverMax', 'PA10WideOverDp', 'XBase':
                exit(Format(Row.T02, 0, 9));
            'T33', 'PA1OverDp', 'PA10OverDp':
                exit(Format(Row.T33, 0, 9));
            'T25':
                exit(Format(Row.T25, 0, 9));
            'T00':
                exit(Format(Row.T00, 0, 9));
            'T05', 'PTight':
                exit(Format(Row.T05, 0, 9));
            'TOne':
                exit(Format(Row.TOne, 0, 9));
            'TMinOnly':
                exit(Format(Row.TMinOnly, 0, 9));
            'T018':
                exit(Format(Row.T018, 0, 9));
            'TNone', 'PDp', 'PMinOnly', 'PA1', 'PA1Cur', 'PA2', 'PA2Cur', 'PA10', 'PA10Var', 'PA10Plain', 'PA10Digits', 'PDpAndA1', 'PBlankZero':
                exit(Format(Row.TNone, 0, 9));
            'A1', 'PDpOverA1', 'PA10OverA1', 'PA10WideOverA1', 'PA2OverA1':
                exit(Format(Row.A1, 0, 9));
            'A1Cur':
                exit(Format(Row.A1Cur, 0, 9));
            'A2':
                exit(Format(Row.A2, 0, 9));
            'A2Cur':
                exit(Format(Row.A2Cur, 0, 9));
            'A10', 'PDpOverA10', 'PA1OverA10':
                exit(Format(Row.A10, 0, 9));
            'A11':
                exit(Format(Row.A11, 0, 9));
            'A1Dp':
                exit(Format(Row.A1Dp, 0, 9));
            'A10Dp':
                exit(Format(Row.A10Dp, 0, 9));
            'NamedCtl':
                exit(Format(Row.Named, 0, 9));
            'X04Ctl', 'XTight':
                exit(Format(Row.X04, 0, 9));
            'XNoneCtl':
                exit(Format(Row.XNone, 0, 9));
        end;
        exit('');
    end;

    local procedure Initialize(CurrencyCode: Code[10])
    var
        Row: Record "TP Typed Places Row";
        Line: Record "TP Typed Places Line";
    begin
        SeedCurrency('TPDPTHREE', '3:3', '0:4');
        SeedCurrency('TPDPZERO', '0:0', '1:1');
        Line.DeleteAll();
        Row.DeleteAll();
        Row.Id := 1;
        Row."Currency Code" := CurrencyCode;
        Row.Insert();
        Commit();
    end;

    local procedure StoreEverywhere(Value: Decimal)
    var
        RowRef: RecordRef;
        FldRef: FieldRef;
        FieldIndex: Integer;
    begin
        RowRef.Open(Database::"TP Typed Places Row");
        RowRef.FindFirst();
        for FieldIndex := 1 to RowRef.FieldCount() do begin
            FldRef := RowRef.FieldIndex(FieldIndex);
            if (FldRef.Type() = FieldType::Decimal) and (FldRef.Class() = FieldClass::Normal) then
                FldRef.Value := Value;
        end;
        RowRef.Modify();
        Commit();
    end;

    local procedure SeedCurrency(CurrencyCode: Code[10]; AmountPlaces: Text[5]; UnitPlaces: Text[5])
    var
        Currency: Record Currency;
    begin
        if Currency.Get(CurrencyCode) then
            Currency.Delete();
        Currency.Init();
        Currency.Code := CurrencyCode;
        Currency."Amount Decimal Places" := AmountPlaces;
        Currency."Unit-Amount Decimal Places" := UnitPlaces;
        Currency.Insert();
    end;
}
