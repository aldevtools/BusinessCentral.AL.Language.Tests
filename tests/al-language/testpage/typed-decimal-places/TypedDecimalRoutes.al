// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), the objects of TypedDecimalObjects.al
// Probe: the places check per page type and way of running a page, what a refused entry leaves behind (values, triggers,
//   validation errors, closing and moving), and what AssertEquals and filters do with more places.
// Result: asserted.
// Not measured: a request page extension control, FilterPageBuilder.
// Values observed on 28.5.

codeunit 63212 "TP Typed Decimal Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it

    [Test]
    procedure Route_List()
    var
        Pg: TestPage "TP Typed Places List";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GoToKey(1);
        asserterror begin Pg.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T02 text');
        Observer.Observe('T02 text shown', Pg.T02.Value());
        asserterror begin Pg.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T02 decimal');
        Observer.Observe('T02 decimal shown', Pg.T02.Value());
        asserterror begin Pg.T33.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T33 text');
        Observer.Observe('T33 text shown', Pg.T33.Value());
        asserterror begin Pg.T33.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T33 decimal');
        Observer.Observe('T33 decimal shown', Pg.T33.Value());
        asserterror begin Pg.TNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('TNone text');
        Observer.Observe('TNone text shown', Pg.TNone.Value());
        asserterror begin Pg.TNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('TNone decimal');
        Observer.Observe('TNone decimal shown', Pg.TNone.Value());
        Pg.Close();
        Observer.Expect('T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('T02 text|code', 'TestValidation');
        Observer.Expect('T02 text shown', '0');
        Observer.Expect('T02 decimal|text', 'taken');
        Observer.Expect('T02 decimal|code', 'Dialog');
        Observer.Expect('T02 decimal shown', '1.23');
        Observer.Expect('T33 text|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('T33 text|code', 'TestValidation');
        Observer.Expect('T33 text shown', '0.000');
        Observer.Expect('T33 decimal|text', 'taken');
        Observer.Expect('T33 decimal|code', 'Dialog');
        Observer.Expect('T33 decimal shown', '1.235');
        Observer.Expect('TNone text|text', 'Validation error for Field: TNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('TNone text|code', 'TestValidation');
        Observer.Expect('TNone text shown', '0.00');
        Observer.Expect('TNone decimal|text', 'taken');
        Observer.Expect('TNone decimal|code', 'Dialog');
        Observer.Expect('TNone decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_Worksheet()
    var
        Pg: TestPage "TP Typed Places Worksheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GoToKey(1);
        asserterror begin Pg.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T02 text');
        Observer.Observe('T02 text shown', Pg.T02.Value());
        asserterror begin Pg.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T02 decimal');
        Observer.Observe('T02 decimal shown', Pg.T02.Value());
        asserterror begin Pg.Head.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('Head text');
        Observer.Observe('Head text shown', Pg.Head.Value());
        asserterror begin Pg.Head.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('Head decimal');
        Observer.Observe('Head decimal shown', Pg.Head.Value());
        Pg.Close();
        Observer.Expect('T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('T02 text|code', 'TestValidation');
        Observer.Expect('T02 text shown', '0');
        Observer.Expect('T02 decimal|text', 'taken');
        Observer.Expect('T02 decimal|code', 'Dialog');
        Observer.Expect('T02 decimal shown', '1.23');
        Observer.Expect('Head text|text', 'Validation error for Field: Head,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''Head''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('Head text|code', 'TestValidation');
        Observer.Expect('Head text shown', '0');
        Observer.Expect('Head decimal|text', 'taken');
        Observer.Expect('Head decimal|code', 'Dialog');
        Observer.Expect('Head decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_Host()
    var
        Pg: TestPage "TP Typed Places Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GoToKey(1);
        asserterror begin Pg.T33.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T33 text');
        Observer.Observe('T33 text shown', Pg.T33.Value());
        asserterror begin Pg.T33.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T33 decimal');
        Observer.Observe('T33 decimal shown', Pg.T33.Value());
        asserterror begin Pg.Lines.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('Lines.T02 text');
        Observer.Observe('Lines.T02 text shown', Pg.Lines.T02.Value());
        asserterror begin Pg.Lines.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('Lines.T02 decimal');
        Observer.Observe('Lines.T02 decimal shown', Pg.Lines.T02.Value());
        asserterror begin Pg.Lines.TNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('Lines.TNone text');
        Observer.Observe('Lines.TNone text shown', Pg.Lines.TNone.Value());
        asserterror begin Pg.Lines.TNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('Lines.TNone decimal');
        Observer.Observe('Lines.TNone decimal shown', Pg.Lines.TNone.Value());
        asserterror begin Pg.Facts.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('Facts.T02 text');
        Observer.Observe('Facts.T02 text shown', Pg.Facts.T02.Value());
        asserterror begin Pg.Facts.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('Facts.T02 decimal');
        Observer.Observe('Facts.T02 decimal shown', Pg.Facts.T02.Value());
        asserterror begin Pg.Facts.VPart.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('Facts.VPart text');
        Observer.Observe('Facts.VPart text shown', Pg.Facts.VPart.Value());
        asserterror begin Pg.Facts.VPart.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('Facts.VPart decimal');
        Observer.Observe('Facts.VPart decimal shown', Pg.Facts.VPart.Value());
        Pg.Close();
        Observer.Expect('T33 text|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T33 text|code', 'TestValidation');
        Observer.Expect('T33 text shown', '0.000');
        Observer.Expect('T33 decimal|text', 'taken');
        Observer.Expect('T33 decimal|code', 'Dialog');
        Observer.Expect('T33 decimal shown', '1.235');
        Observer.Expect('Lines.T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('Lines.T02 text|code', 'TestValidation');
        Observer.Expect('Lines.T02 text shown', '0');
        Observer.Expect('Lines.T02 decimal|text', 'taken');
        Observer.Expect('Lines.T02 decimal|code', 'Dialog');
        Observer.Expect('Lines.T02 decimal shown', '1.23');
        Observer.Expect('Lines.TNone text|text', 'Validation error for Field: TNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('Lines.TNone text|code', 'TestValidation');
        Observer.Expect('Lines.TNone text shown', '0.00');
        Observer.Expect('Lines.TNone decimal|text', 'taken');
        Observer.Expect('Lines.TNone decimal|code', 'Dialog');
        Observer.Expect('Lines.TNone decimal shown', '1.23');
        Observer.Expect('Facts.T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('Facts.T02 text|code', 'TestValidation');
        Observer.Expect('Facts.T02 text shown', '1.23');
        Observer.Expect('Facts.T02 decimal|text', 'taken');
        Observer.Expect('Facts.T02 decimal|code', 'Dialog');
        Observer.Expect('Facts.T02 decimal shown', '1.23');
        Observer.Expect('Facts.VPart text|text', 'Validation error for Field: VPart,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VPart''. The field can have a maximum of 3 decimal places.''');
        Observer.Expect('Facts.VPart text|code', 'TestValidation');
        Observer.Expect('Facts.VPart text shown', '0');
        Observer.Expect('Facts.VPart decimal|text', 'taken');
        Observer.Expect('Facts.VPart decimal|code', 'Dialog');
        Observer.Expect('Facts.VPart decimal shown', '1.235');
        Observer.Verify();
    end;

    [Test]
    procedure Route_NoSource()
    var
        Pg: TestPage "TP Typed Places NoSource";
    begin
        Initialize();
        Pg.OpenEdit();
        asserterror begin Pg.VDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VDp text');
        Observer.Observe('VDp text shown', Pg.VDp.Value());
        asserterror begin Pg.VDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VDp decimal');
        Observer.Observe('VDp decimal shown', Pg.VDp.Value());
        asserterror begin Pg.VNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VNone text');
        Observer.Observe('VNone text shown', Pg.VNone.Value());
        asserterror begin Pg.VNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VNone decimal');
        Observer.Observe('VNone decimal shown', Pg.VNone.Value());
        asserterror begin Pg.GDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('GDp text');
        Observer.Observe('GDp text shown', Pg.GDp.Value());
        asserterror begin Pg.GDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('GDp decimal');
        Observer.Observe('GDp decimal shown', Pg.GDp.Value());
        asserterror begin Pg.GLine.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('GLine text');
        Observer.Observe('GLine text shown', Pg.GLine.Value());
        asserterror begin Pg.GLine.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('GLine decimal');
        Observer.Observe('GLine decimal shown', Pg.GLine.Value());
        asserterror begin Pg.GCtl.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('GCtl text');
        Observer.Observe('GCtl text shown', Pg.GCtl.Value());
        asserterror begin Pg.GCtl.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('GCtl decimal');
        Observer.Observe('GCtl decimal shown', Pg.GCtl.Value());
        asserterror begin Pg.GA10.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('GA10 text');
        Observer.Observe('GA10 text shown', Pg.GA10.Value());
        asserterror begin Pg.GA10.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('GA10 decimal');
        Observer.Observe('GA10 decimal shown', Pg.GA10.Value());
        Pg.Close();
        Observer.Expect('VDp text|text', 'Validation error for Field: VDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VDp text|code', 'TestValidation');
        Observer.Expect('VDp text shown', '0');
        Observer.Expect('VDp decimal|text', 'taken');
        Observer.Expect('VDp decimal|code', 'Dialog');
        Observer.Expect('VDp decimal shown', '1.23');
        Observer.Expect('VNone text|text', 'Validation error for Field: VNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VNone text|code', 'TestValidation');
        Observer.Expect('VNone text shown', '0.00');
        Observer.Expect('VNone decimal|text', 'taken');
        Observer.Expect('VNone decimal|code', 'Dialog');
        Observer.Expect('VNone decimal shown', '1.23');
        Observer.Expect('GDp text|text', 'Validation error for Field: GDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''GDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('GDp text|code', 'TestValidation');
        Observer.Expect('GDp text shown', '0.00');
        Observer.Expect('GDp decimal|text', 'taken');
        Observer.Expect('GDp decimal|code', 'Dialog');
        Observer.Expect('GDp decimal shown', '1.23');
        Observer.Expect('GLine text|text', 'Validation error for Field: GLine,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''GLine''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('GLine text|code', 'TestValidation');
        Observer.Expect('GLine text shown', '0.00');
        Observer.Expect('GLine decimal|text', 'taken');
        Observer.Expect('GLine decimal|code', 'Dialog');
        Observer.Expect('GLine decimal shown', '1.23');
        Observer.Expect('GCtl text|text', 'Validation error for Field: GCtl,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''GCtl''. The field can have a maximum of 4 decimal places.''');
        Observer.Expect('GCtl text|code', 'TestValidation');
        Observer.Expect('GCtl text shown', '0');
        Observer.Expect('GCtl decimal|text', 'taken');
        Observer.Expect('GCtl decimal|code', 'Dialog');
        Observer.Expect('GCtl decimal shown', '1.2346');
        Observer.Expect('GA10 text|text', 'Validation error for Field: GA10,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''GA10''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('GA10 text|code', 'TestValidation');
        Observer.Expect('GA10 text shown', '0.00');
        Observer.Expect('GA10 decimal|text', 'taken');
        Observer.Expect('GA10 decimal|code', 'Dialog');
        Observer.Expect('GA10 decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_Dialog()
    var
        Pg: TestPage "TP Typed Places Dialog";
    begin
        Initialize();
        Pg.OpenEdit();
        asserterror begin Pg.VDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VDp text');
        Observer.Observe('VDp text shown', Pg.VDp.Value());
        asserterror begin Pg.VDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VDp decimal');
        Observer.Observe('VDp decimal shown', Pg.VDp.Value());
        asserterror begin Pg.VNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VNone text');
        Observer.Observe('VNone text shown', Pg.VNone.Value());
        asserterror begin Pg.VNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VNone decimal');
        Observer.Observe('VNone decimal shown', Pg.VNone.Value());
        asserterror begin Pg.GDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('GDp text');
        Observer.Observe('GDp text shown', Pg.GDp.Value());
        asserterror begin Pg.GDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('GDp decimal');
        Observer.Observe('GDp decimal shown', Pg.GDp.Value());
        Pg.Close();
        Observer.Expect('VDp text|text', 'Validation error for Field: VDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VDp text|code', 'TestValidation');
        Observer.Expect('VDp text shown', '0');
        Observer.Expect('VDp decimal|text', 'taken');
        Observer.Expect('VDp decimal|code', 'Dialog');
        Observer.Expect('VDp decimal shown', '1.23');
        Observer.Expect('VNone text|text', 'Validation error for Field: VNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VNone text|code', 'TestValidation');
        Observer.Expect('VNone text shown', '0.00');
        Observer.Expect('VNone decimal|text', 'taken');
        Observer.Expect('VNone decimal|code', 'Dialog');
        Observer.Expect('VNone decimal shown', '1.23');
        Observer.Expect('GDp text|text', 'Validation error for Field: GDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''GDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('GDp text|code', 'TestValidation');
        Observer.Expect('GDp text shown', '0.00');
        Observer.Expect('GDp decimal|text', 'taken');
        Observer.Expect('GDp decimal|code', 'Dialog');
        Observer.Expect('GDp decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_Temp()
    var
        Pg: TestPage "TP Typed Places Temp";
    begin
        Initialize();
        Pg.OpenEdit();
        asserterror begin Pg.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T02 text');
        Observer.Observe('T02 text shown', Pg.T02.Value());
        asserterror begin Pg.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T02 decimal');
        Observer.Observe('T02 decimal shown', Pg.T02.Value());
        asserterror begin Pg.TNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('TNone text');
        Observer.Observe('TNone text shown', Pg.TNone.Value());
        asserterror begin Pg.TNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('TNone decimal');
        Observer.Observe('TNone decimal shown', Pg.TNone.Value());
        Pg.Close();
        Observer.Expect('T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 text|code', 'TestValidation');
        Observer.Expect('T02 text shown', '0');
        Observer.Expect('T02 decimal|text', 'taken');
        Observer.Expect('T02 decimal|code', 'Dialog');
        Observer.Expect('T02 decimal shown', '1.23');
        Observer.Expect('TNone text|text', 'Validation error for Field: TNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''TNone''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('TNone text|code', 'TestValidation');
        Observer.Expect('TNone text shown', '0.00');
        Observer.Expect('TNone decimal|text', 'taken');
        Observer.Expect('TNone decimal|code', 'Dialog');
        Observer.Expect('TNone decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_ValueAssigned()
    var
        Card: TestPage "TP Typed Places Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        asserterror Card.T02.Value := '1.23456';
        Observer.ObserveError('assign');
        asserterror Card.T02.Value('1.23456');
        Observer.ObserveError('call');
        Card.T02.Value := '1.23';
        Observer.Observe('shown', Card.T02.Value());
        Card.Close();
        Observer.Expect('assign|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('assign|code', 'TestValidation');
        Observer.Expect('call|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('call|code', 'TestValidation');
        Observer.Expect('shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_AssertEquals()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Row.Get(1);
        Row.T02 := 1.23456;
        Row.Modify();
        Commit();
        Card.OpenEdit();
        Card.GoToKey(1);
        asserterror begin Card.T02.AssertEquals('1.23456'); Error('equal'); end;
        Observer.ObserveError('''1.23456''');
        asserterror begin Card.T02.AssertEquals('1.23'); Error('equal'); end;
        Observer.ObserveError('''1.23''');
        asserterror begin Card.T02.AssertEquals('1.230'); Error('equal'); end;
        Observer.ObserveError('''1.230''');
        asserterror begin Card.T02.AssertEquals('1.234'); Error('equal'); end;
        Observer.ObserveError('''1.234''');
        asserterror begin Card.T02.AssertEquals(1.23456); Error('equal'); end;
        Observer.ObserveError('1.23456');
        asserterror begin Card.T02.AssertEquals(1.23); Error('equal'); end;
        Observer.ObserveError('1.23');
        asserterror begin Card.T02.AssertEquals(1.234); Error('equal'); end;
        Observer.ObserveError('1.234');
        Card.Close();
        Observer.Expect('''1.23456''|text', 'AssertEquals for Field: T02 Expected = ''1.23456'', Actual = ''1.23''');
        Observer.Expect('''1.23456''|code', 'TestAssertEquals');
        Observer.Expect('''1.23''|text', 'equal');
        Observer.Expect('''1.23''|code', 'Dialog');
        Observer.Expect('''1.230''|text', 'AssertEquals for Field: T02 Expected = ''1.230'', Actual = ''1.23''');
        Observer.Expect('''1.230''|code', 'TestAssertEquals');
        Observer.Expect('''1.234''|text', 'AssertEquals for Field: T02 Expected = ''1.234'', Actual = ''1.23''');
        Observer.Expect('''1.234''|code', 'TestAssertEquals');
        Observer.Expect('1.23456|text', 'equal');
        Observer.Expect('1.23456|code', 'Dialog');
        Observer.Expect('1.23|text', 'equal');
        Observer.Expect('1.23|code', 'Dialog');
        Observer.Expect('1.234|text', 'equal');
        Observer.Expect('1.234|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Route_Filter()
    var
        Pg: TestPage "TP Typed Places List";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Row.Get(1);
        Row.T02 := 1.23456;
        Row.Modify();
        Row.Id := 2;
        Row.T02 := 1.23;
        Row.Insert();
        Commit();
        Pg.OpenEdit();
        Pg.Filter.SetFilter(T02, '1.23456');
        Observer.Observe('1.23456', Pg.Filter.GetFilter(T02));
        Observer.Observe('1.23456 first', Format(Pg.First()) + ' ' + Pg.Id.Value());
        Pg.Filter.SetFilter(T02, '1.23');
        Observer.Observe('1.23', Pg.Filter.GetFilter(T02));
        Observer.Observe('1.23 first', Format(Pg.First()) + ' ' + Pg.Id.Value());
        Pg.Filter.SetFilter(T02, '>1.2345');
        Observer.Observe('>1.2345', Pg.Filter.GetFilter(T02));
        Observer.Observe('>1.2345 first', Format(Pg.First()) + ' ' + Pg.Id.Value());
        Pg.Filter.SetFilter(T02, '');
        Observer.Observe('find 1.23456', Format(Pg.FindFirstField(T02, 1.23456)) + ' ' + Pg.Id.Value());
        Observer.Observe('find 1.23456 text', Format(Pg.FindFirstField(T02, '1.23456')) + ' ' + Pg.Id.Value());
        Observer.Observe('find 1.23', Format(Pg.FindFirstField(T02, 1.23)) + ' ' + Pg.Id.Value());
        Pg.Close();
        Observer.Expect('1.23456', '1.23456');
        Observer.Expect('1.23456 first', 'Yes 1');
        Observer.Expect('1.23', '1.23');
        Observer.Expect('1.23 first', 'Yes 2');
        Observer.Expect('>1.2345', '>1.2345');
        Observer.Expect('>1.2345 first', 'Yes 1');
        Observer.Expect('find 1.23456', 'Yes 1');
        Observer.Expect('find 1.23456 text', 'No 1');
        Observer.Expect('find 1.23', 'Yes 2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure Route_RequestPage()
    var
        Rep: Report "TP Typed Places Report";
    begin
        Initialize();
        Commit();
        Rep.UseRequestPage(true);
        Rep.Run();
        Observer.Expect('ReqDp text|text', 'Validation error for Field: ReqDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''ReqDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('ReqDp text|code', 'TestValidation');
        Observer.Expect('ReqDp text shown', '0');
        Observer.Expect('ReqDp decimal|text', 'taken');
        Observer.Expect('ReqDp decimal|code', 'Dialog');
        Observer.Expect('ReqDp decimal shown', '1.23');
        Observer.Expect('ReqNone text|text', 'Validation error for Field: ReqNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''ReqNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('ReqNone text|code', 'TestValidation');
        Observer.Expect('ReqNone text shown', '0.00');
        Observer.Expect('ReqNone decimal|text', 'taken');
        Observer.Expect('ReqNone decimal|code', 'Dialog');
        Observer.Expect('ReqNone decimal shown', '1.23');
        Observer.Expect('ReqA10 text|text', 'Validation error for Field: ReqA10,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''ReqA10''. The field can have a maximum of 1 decimal places.''');
        Observer.Expect('ReqA10 text|code', 'TestValidation');
        Observer.Expect('ReqA10 text shown', '0.0');
        Observer.Expect('ReqA10 decimal|text', 'taken');
        Observer.Expect('ReqA10 decimal|code', 'Dialog');
        Observer.Expect('ReqA10 decimal shown', '1.2');
        Observer.Expect('filter', '1.23456');
        Observer.Verify();
    end;

    [Test]
    procedure Route_NewRow()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenNew();
        Card.Id.SetValue(9);
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('shown', Card.T33.Value());
        Card.T33.SetValue('1.234');
        Card.Close();
        Row.Get(9);
        Observer.Observe('stored', Format(Row.T33, 0, 9));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('shown', '0.000');
        Observer.Expect('stored', '1.234');
        Observer.Verify();
    end;

    [Test]
    procedure Route_FlowField()
    var
        Card: TestPage "TP Typed Places Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        asserterror begin Card.FlowCtl.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('refused');
        Observer.Observe('shown', Card.FlowCtl.Value());
        Card.Close();
        Observer.Expect('refused|text', 'Validation error for Field: FlowCtl,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''Flow''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('shown', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Route_RunModal()
    var
        Pg: Page "TP Typed Places Dialog";
    begin
        Initialize();
        Pg.RunModal();
        Observer.Expect('VDp text|text', 'Validation error for Field: VDp,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VDp''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VDp text|code', 'TestValidation');
        Observer.Expect('VDp text shown', '0');
        Observer.Expect('VDp decimal|text', 'taken');
        Observer.Expect('VDp decimal|code', 'Dialog');
        Observer.Expect('VDp decimal shown', '1.23');
        Observer.Expect('VNone text|text', 'Validation error for Field: VNone,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''VNone''. The field can have a maximum of 2 decimal places.''');
        Observer.Expect('VNone text|code', 'TestValidation');
        Observer.Expect('VNone text shown', '0.00');
        Observer.Expect('VNone decimal|text', 'taken');
        Observer.Expect('VNone decimal|code', 'Dialog');
        Observer.Expect('VNone decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_ViewMode()
    var
        Card: TestPage "TP Typed Places Card";
    begin
        Initialize();
        Card.OpenView();
        Card.GoToKey(1);
        asserterror begin Card.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T02 text');
        Observer.Observe('T02 text shown', Card.T02.Value());
        asserterror begin Card.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T02 decimal');
        Observer.Observe('T02 decimal shown', Card.T02.Value());
        Card.Close();
        Observer.Expect('T02 text|text', 'Validation error for Field: T02,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T02''. The field can have a maximum of 2 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('T02 text|code', 'TestValidation');
        Observer.Expect('T02 text shown', '0');
        Observer.Expect('T02 decimal|text', 'taken');
        Observer.Expect('T02 decimal|code', 'Dialog');
        Observer.Expect('T02 decimal shown', '1.23');
        Observer.Verify();
    end;

    [Test]
    procedure Route_NoRow()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Row.DeleteAll();
        Commit();
        Card.OpenEdit();
        asserterror begin Card.T02.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('T02 text');
        Observer.Observe('T02 text shown', Card.T02.Value());
        asserterror begin Card.T02.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('T02 decimal');
        Observer.Observe('T02 decimal shown', Card.T02.Value());
        Card.Close();
        Observer.Expect('T02 text|text', 'The row does not exist on the TestPage.');
        Observer.Expect('T02 text|code', 'TestRowNotFound');
        Observer.Expect('T02 text shown', '');
        Observer.Expect('T02 decimal|text', 'The row does not exist on the TestPage.');
        Observer.Expect('T02 decimal|code', 'TestRowNotFound');
        Observer.Expect('T02 decimal shown', '');
        Observer.Verify();
    end;

    [Test]
    procedure After_RefusedThenClose()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Observer.Observe('message', Card.T33.GetValidationError(1));
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('message', 'Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)');
        Observer.Expect('stored', 'T33 0.000, seen 0, table runs 0, page runs 0, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_RefusedThenValid()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Card.T33.SetValue('1.234');
        Observer.Observe('errors then', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Observer.Observe('shown', Card.T33.Value());
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('errors then', 'page 0, control 0');
        Observer.Expect('shown', '1.234');
        Observer.Expect('stored', 'T33 1.234, seen 1.234, table runs 1, page runs 1, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_ValidThenRefused()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.T33.SetValue('1.111');
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Observer.Observe('shown', Card.T33.Value());
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('shown', '1.111');
        Observer.Expect('stored', 'T33 0.000, seen 0, table runs 0, page runs 0, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_RefusedThenOtherControl()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Card.T02.SetValue('2.5');
        Observer.Observe('errors then', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('errors then', 'page 1, control 1');
        Observer.Expect('stored', 'T33 0.000, seen 0, table runs 0, page runs 0, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_RefusedThenAction()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.T33.SetValue('1.111');
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Card.Touch.Invoke();
        Observer.Observe('errors then', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('errors then', 'page 1, control 1');
        Observer.Expect('stored', 'T33 0.000, seen 0, table runs 0, page runs 0, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_RefusedThenMove()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Row.Get(1);
        Row.Id := 2;
        Row.Insert();
        Commit();
        Card.OpenEdit();
        Card.GoToKey(1);
        if not TryT33(Card, '1.23456') then
            Observer.ObserveError('refused');
        Observer.Observe('errors', StrSubstNo('page %1, control %2', Card.ValidationErrorCount(), Card.T33.ValidationErrorCount()));
        Observer.Observe('next', Format(Card.Next()));
        Card.GoToKey(1);
        Observer.Observe('shown', Card.T33.Value());
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('refused|text', 'Validation error for Field: T33,  Message = ''Your entry of ''1.23456'' is not an acceptable value for ''T33''. The field can have a maximum of 3 decimal places. (Select Refresh to discard errors)''');
        Observer.Expect('refused|code', 'TestValidation');
        Observer.Expect('errors', 'page 1, control 1');
        Observer.Expect('next', 'No');
        Observer.Expect('shown', '0.000');
        Observer.Expect('stored', 'T33 0.000, seen 0, table runs 0, page runs 0, T02 0, ');
        Observer.Verify();
    end;

    [Test]
    procedure After_DecimalRuns()
    var
        Card: TestPage "TP Typed Places Card";
        Row: Record "TP Typed Places Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.T33.SetValue(1.23456);
        Card.Close();
        Row.Get(1);
        Observer.Observe('stored', StrSubstNo('T33 %1, seen %2, table runs %3, page runs %4, T02 %5, %6', Format(Row.T33, 0, 9), Format(Row.Seen, 0, 9), Row.Runs, Row."Page Runs", Format(Row.T02, 0, 9), Row.Txt));
        Observer.Expect('stored', 'T33 1.235, seen 1.235, table runs 1, page runs 1, T02 0, ');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Pg: TestPage "TP Typed Places Dialog")
    begin
        asserterror begin Pg.VDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VDp text');
        Observer.Observe('VDp text shown', Pg.VDp.Value());
        asserterror begin Pg.VDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VDp decimal');
        Observer.Observe('VDp decimal shown', Pg.VDp.Value());
        asserterror begin Pg.VNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('VNone text');
        Observer.Observe('VNone text shown', Pg.VNone.Value());
        asserterror begin Pg.VNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('VNone decimal');
        Observer.Observe('VNone decimal shown', Pg.VNone.Value());
        Pg.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RequestHandler(var Req: TestRequestPage "TP Typed Places Report")
    begin
        asserterror begin Req.ReqDp.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('ReqDp text');
        Observer.Observe('ReqDp text shown', Req.ReqDp.Value());
        asserterror begin Req.ReqDp.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('ReqDp decimal');
        Observer.Observe('ReqDp decimal shown', Req.ReqDp.Value());
        asserterror begin Req.ReqNone.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('ReqNone text');
        Observer.Observe('ReqNone text shown', Req.ReqNone.Value());
        asserterror begin Req.ReqNone.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('ReqNone decimal');
        Observer.Observe('ReqNone decimal shown', Req.ReqNone.Value());
        asserterror begin Req.ReqA10.SetValue('1.23456'); Error('taken'); end;
        Observer.ObserveError('ReqA10 text');
        Observer.Observe('ReqA10 text shown', Req.ReqA10.Value());
        asserterror begin Req.ReqA10.SetValue(1.23456); Error('taken'); end;
        Observer.ObserveError('ReqA10 decimal');
        Observer.Observe('ReqA10 decimal shown', Req.ReqA10.Value());
        Req.Row.SetFilter(T02, '1.23456');
        Observer.Observe('filter', Req.Row.GetFilter(T02));
        Req.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryT33(var Card: TestPage "TP Typed Places Card"; Typed: Text)
    begin
        Card.T33.SetValue(Typed);
    end;

    local procedure Initialize()
    var
        Row: Record "TP Typed Places Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;
}
