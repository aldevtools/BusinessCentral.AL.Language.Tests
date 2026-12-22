// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: read-only, BlankZero and expression controls; OpenEdit, OpenNew and after SetValue; a page variable and a table
//   field on a part and on a host page; a list repeater with a row and without one.
// Result: observing.
// BC versions: 27-29

codeunit 84391 "LT ASC Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        O: TestPage "LT ASC Other";
        V: TestPage "LT ASC Vars";
        H: TestPage "LT ASC Host";
        L: TestPage "LT ASC List";
        F: TestPage "LT ASC Fields";

    [Test]
    procedure AssertError_TextEmpty_DateTime()
    var
        Answer: Text;
    begin
        Initialize();
        V.OpenView();
        asserterror Answer := Format(V.TextEmpty.AsDateTime());
        Observer.ObserveError('asserterror');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure AssertError_DateSet_Integer()
    var
        Answer: Text;
    begin
        Initialize();
        V.OpenView();
        asserterror Answer := Format(V.DateSet.AsInteger());
        Observer.ObserveError('asserterror');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoTextEmpty()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoTextEmpty.Value());
        ReadO('RoTextEmpty', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoTextEmpty_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoTextEmpty.Value());
        ReadTemporalO('RoTextEmpty', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoTextEmpty_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoTextEmpty.Value());
        ReadDateTimeO('RoTextEmpty', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoInt5()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoInt5.Value());
        ReadO('RoInt5', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoInt5_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoInt5.Value());
        ReadTemporalO('RoInt5', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_RoInt5_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoInt5.Value());
        ReadDateTimeO('RoInt5', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzInt0()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzInt0.Value());
        ReadO('BzInt0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzInt0_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzInt0.Value());
        ReadTemporalO('BzInt0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzInt0_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzInt0.Value());
        ReadDateTimeO('BzInt0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzDec0()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzDec0.Value());
        ReadO('BzDec0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzDec0_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzDec0.Value());
        ReadTemporalO('BzDec0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_BzDec0_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzDec0.Value());
        ReadDateTimeO('BzDec0', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprText()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprText.Value());
        ReadO('ExprText', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprText_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprText.Value());
        ReadTemporalO('ExprText', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprText_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprText.Value());
        ReadDateTimeO('ExprText', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprInt()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprInt.Value());
        ReadO('ExprInt', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprInt_Temporal()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprInt.Value());
        ReadTemporalO('ExprInt', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Other_ExprInt_DateTime()
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprInt.Value());
        ReadDateTimeO('ExprInt', '');
        O.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextEmpty()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextEmpty_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadTemporalV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextEmpty_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadDateTimeV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextEmpty()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextEmpty_Temporal()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadTemporalH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextEmpty_DateTime()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadDateTimeH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextEmpty()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadTemporalF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadDateTimeF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextEmpty()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextEmpty_Temporal()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadTemporalF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextEmpty_DateTime()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadDateTimeF('TextEmpty', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextWord()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextWord.Value());
        ReadV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextWord_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextWord.Value());
        ReadTemporalV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_TextWord_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.TextWord.Value());
        ReadDateTimeV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextWord()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextWord.Value());
        ReadH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextWord_Temporal()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextWord.Value());
        ReadTemporalH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_TextWord_DateTime()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextWord.Value());
        ReadDateTimeH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextWord()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextWord.Value());
        ReadF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextWord.Value());
        ReadTemporalF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_TextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.TextWord.Value());
        ReadDateTimeF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextWord()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextWord.Value());
        ReadF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextWord_Temporal()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextWord.Value());
        ReadTemporalF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_TextWord_DateTime()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextWord.Value());
        ReadDateTimeF('TextWord', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Int5()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.Int5.Value());
        ReadV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Int5_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.Int5.Value());
        ReadTemporalV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Int5_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        Observer.Observe('value', V.Int5.Value());
        ReadDateTimeV('Int5', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_Int5()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.Int5.Value());
        ReadH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_Int5_Temporal()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.Int5.Value());
        ReadTemporalH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_Int5_DateTime()
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.Int5.Value());
        ReadDateTimeH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_Int5()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.Int5.Value());
        ReadF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_Int5_Temporal()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.Int5.Value());
        ReadTemporalF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEditField_Int5_DateTime()
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
        Observer.Observe('value', F.Int5.Value());
        ReadDateTimeF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_Int5()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.Int5.Value());
        ReadF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_Int5_Temporal()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.Int5.Value());
        ReadTemporalF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure OpenNewField_Int5_DateTime()
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.Int5.Value());
        ReadDateTimeF('Int5', '');
        F.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('abc');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('abc');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadTemporalV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('abc');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadDateTimeV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextWord()
    begin
        Initialize();
        V.OpenEdit();
        V.TextWord.SetValue('');
        Observer.Observe('value', V.TextWord.Value());
        ReadV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextWord_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        V.TextWord.SetValue('');
        Observer.Observe('value', V.TextWord.Value());
        ReadTemporalV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextWord_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        V.TextWord.SetValue('');
        Observer.Observe('value', V.TextWord.Value());
        ReadDateTimeV('TextWord', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_Int0()
    begin
        Initialize();
        V.OpenEdit();
        V.Int0.SetValue(7);
        Observer.Observe('value', V.Int0.Value());
        ReadV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_Int0_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        V.Int0.SetValue(7);
        Observer.Observe('value', V.Int0.Value());
        ReadTemporalV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_Int0_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        V.Int0.SetValue(7);
        Observer.Observe('value', V.Int0.Value());
        ReadDateTimeV('Int0', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty_Num()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('12');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty_Num_Temporal()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('12');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadTemporalV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SetValue_TextEmpty_Num_DateTime()
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('12');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadDateTimeV('TextEmpty', '');
        V.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextEmpty()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadTemporalH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadDateTimeH('TextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextWord()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextWord.Value());
        ReadH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextWord.Value());
        ReadTemporalH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_TextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextWord.Value());
        ReadDateTimeH('TextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_Int5()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.Int5.Value());
        ReadH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_Int5_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.Int5.Value());
        ReadTemporalH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_Int5_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.Int5.Value());
        ReadDateTimeH('Int5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextEmpty()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextEmpty.Value());
        ReadH('PartTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextEmpty.Value());
        ReadTemporalH('PartTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextEmpty.Value());
        ReadDateTimeH('PartTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextWord()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextWord.Value());
        ReadH('PartTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextWord.Value());
        ReadTemporalH('PartTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartTextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextWord.Value());
        ReadDateTimeH('PartTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartInt5()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.Int5.Value());
        ReadH('PartInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartInt5_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.Int5.Value());
        ReadTemporalH('PartInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_PartInt5_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.Int5.Value());
        ReadDateTimeH('PartInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextEmpty()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextEmpty.Value());
        ReadH('LinkTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextEmpty.Value());
        ReadTemporalH('LinkTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextEmpty.Value());
        ReadDateTimeH('LinkTextEmpty', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextWord()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextWord.Value());
        ReadH('LinkTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextWord.Value());
        ReadTemporalH('LinkTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkTextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextWord.Value());
        ReadDateTimeH('LinkTextWord', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkInt5()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.Int5.Value());
        ReadH('LinkInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkInt5_Temporal()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.Int5.Value());
        ReadTemporalH('LinkInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Host_LinkInt5_DateTime()
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.Int5.Value());
        ReadDateTimeH('LinkInt5', '');
        H.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextEmpty()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextEmpty_Temporal()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadTemporalL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextEmpty_DateTime()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadDateTimeL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextWord()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextWord_Temporal()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadTemporalL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_TextWord_DateTime()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadDateTimeL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_Int5()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_Int5_Temporal()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadTemporalL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure List_Int5_DateTime()
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadDateTimeL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextEmpty()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextEmpty_Temporal()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadTemporalL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextEmpty_DateTime()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadDateTimeL('TextEmpty', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextWord()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextWord_Temporal()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadTemporalL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_TextWord_DateTime()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadDateTimeL('TextWord', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_Int5()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_Int5_Temporal()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadTemporalL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    [Test]
    procedure EmptyList_Int5_DateTime()
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadDateTimeL('Int5', '');
        L.Close();
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "LT ASC Row";
    begin
        // A test that an uncatchable exception ended left its page open.
        if TryCloseO() then;
        if TryCloseV() then;
        if TryCloseH() then;
        if TryCloseL() then;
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
    local procedure TryCloseO()
    begin
        O.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsInteger(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsInteger(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsInteger(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsInteger(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsInteger(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsDecimal(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsDecimal(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsDecimal(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsDecimal(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsDecimal(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsBoolean(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsBoolean(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsBoolean(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsBoolean(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsBoolean(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsDate(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsDate(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsDate(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsDate(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsDate(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsTime(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsTime(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsTime(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsTime(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsTime(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsDateTime(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsDateTime(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsDateTime(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsDateTime(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsDateTime(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerO(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
        if TryAsDecimalO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
        if TryAsBooleanO(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadTemporalO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
        if TryAsTimeO(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsIntegerO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerO(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanO(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeO(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadDateTimeO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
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
            'TextWord':
                Answer := Format(V.TextWord.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDate(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDate(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDateTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDateTime(), 0, 9);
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

    [TryFunction]
    local procedure TryCloseH()
    begin
        H.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsInteger(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsInteger(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsInteger(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsInteger(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsInteger(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsInteger(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsDecimal(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsDecimal(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsDecimal(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsDecimal(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsDecimal(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsDecimal(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsBoolean(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsBoolean(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsBoolean(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsBoolean(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsBoolean(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsBoolean(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsDate(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsDate(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsDate(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsDate(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsDate(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsDate(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsTime(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsTime(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsTime(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsTime(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsTime(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsTime(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsDateTime(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsDateTime(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsDateTime(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsDateTime(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsDateTime(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsDateTime(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerH(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
        if TryAsDecimalH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
        if TryAsBooleanH(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadTemporalH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
        if TryAsTimeH(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsIntegerH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerH(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanH(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeH(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadDateTimeH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
    end;

    [TryFunction]
    local procedure TryCloseL()
    begin
        L.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerL(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
        if TryAsDecimalL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
        if TryAsBooleanL(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadTemporalL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
        if TryAsTimeL(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsIntegerL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerL(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanL(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeL(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadDateTimeL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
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
            'TextWord':
                Answer := Format(F.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDateTime(), 0, 9);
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
