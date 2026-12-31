// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testfield-setvalue-method
// Scope: in-scope
// Probe: measured as a standalone app on a local BC 28.5 service tier; every expected string below is what that tier produced.
// Facts: TestPage SetValue, right after New, on a control bound to a field of a page record variable (not to Rec): whether BC
// inserts the new row before the control's OnValidate, on Card, List, ListPart, with DelayedInsert on and off, with the key
// typed first or not; and what a SetValue that raises leaves behind (error text, error code, rows).
// Not measured: BC 27.5 and 29.0 (the corpus CI checks them); a typed field that is not the key; a second SetValue; a
// temporary source table or another kind of key; a page without OnNewRecord and OnInsertRecord; Text, Boolean and Option on
// pages other than the Card are measured but not repeated here. The measurement also read the control after SetValue; these
// tests do not assert that read.
// BC versions: 28 (27 and 29 by CI)

codeunit 76441 "TPG SetValueExprNew Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "SVN Log";

    local procedure Init()
    var
        Line: Record "SVN Line";
    begin
        Line.DeleteAll();
        Line."No." := 1;
        Line.Name := 'one';
        Line.Insert();
        Commit();
        Log.Reset();
    end;

    local procedure Verify(Expected: Text)
    begin
        Log.Rows();
        Assert.AreEqual(Expected, Log.Get(), 'trigger order, record state and rows');
    end;

    local procedure Card(Kind: Text; Typed: Boolean)
    var
        P: TestPage "SVN Card";
    begin
        Init();
        P.OpenEdit();
        P.New();
        if Typed then
            P."No.".SetValue(2);
        Log.Add('set');
        case Kind of
            'T':
                P.TxtC.SetValue('abc');
            'D':
                P.DecC.SetValue(5);
            'B':
                P.BoolC.SetValue(true);
            'O':
                P.OptC.SetValue('Second');
        end;
        Log.Add('close');
        P.Close();
    end;

    local procedure CardDelayed(Typed: Boolean)
    var
        P: TestPage "SVN Card Delayed";
    begin
        Init();
        P.OpenEdit();
        P.New();
        if Typed then
            P."No.".SetValue(2);
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Add('close');
        P.Close();
    end;

    local procedure List(Typed: Boolean)
    var
        P: TestPage "SVN List";
    begin
        Init();
        P.OpenEdit();
        P.New();
        if Typed then
            P."No.".SetValue(2);
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Add('close');
        P.Close();
    end;

    local procedure ListDelayed(Typed: Boolean)
    var
        P: TestPage "SVN List Delayed";
    begin
        Init();
        P.OpenEdit();
        P.New();
        if Typed then
            P."No.".SetValue(2);
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Add('close');
        P.Close();
    end;

    local procedure Part(Typed: Boolean)
    var
        P: TestPage "SVN Host";
    begin
        Init();
        P.OpenEdit();
        P.Lines.New();
        if Typed then
            P.Lines."No.".SetValue(2);
        Log.Add('set');
        P.Lines.DecC.SetValue(5);
        Log.Add('close');
        P.Close();
    end;

    local procedure PartDelayed(Typed: Boolean)
    var
        P: TestPage "SVN Host Delayed";
    begin
        Init();
        P.OpenEdit();
        P.Lines.New();
        if Typed then
            P.Lines."No.".SetValue(2);
        Log.Add('set');
        P.Lines.DecC.SetValue(5);
        Log.Add('close');
        P.Close();
    end;

    local procedure Raises(Kind: Text; Typed: Boolean; Convert: Boolean)
    var
        P: TestPage "SVN Card";
    begin
        Init();
        P.OpenEdit();
        P.New();
        if Typed then
            P."No.".SetValue(2);
        if not Convert then
            Log.SetRaise();
        Log.Add('set');
        case Kind of
            'T':
                if Convert then
                    asserterror P.TxtC.SetValue('abcdefghijk')
                else
                    asserterror P.TxtC.SetValue('abc');
            'D':
                if Convert then
                    asserterror P.DecC.SetValue('abc')
                else
                    asserterror P.DecC.SetValue(5);
            'B':
                if Convert then
                    asserterror P.BoolC.SetValue('abc')
                else
                    asserterror P.BoolC.SetValue(true);
            'O':
                if Convert then
                    asserterror P.OptC.SetValue('abc')
                else
                    asserterror P.OptC.SetValue('Second');
        end;
        Err();
        Log.Add(StrSubstNo('no=%1', P."No.".Value()));
        Log.Rows();
        Log.Add('close');
        P.Close();
    end;

    local procedure RaisesList()
    var
        P: TestPage "SVN List";
    begin
        Init();
        P.OpenEdit();
        P.New();
        P."No.".SetValue(2);
        Log.SetRaise();
        Log.Add('set');
        asserterror P.DecC.SetValue(5);
        Err();
        Log.Rows();
        Log.Add('close');
        P.Close();
    end;

    local procedure RaisesPart()
    var
        P: TestPage "SVN Host";
    begin
        Init();
        P.OpenEdit();
        P.Lines.New();
        P.Lines."No.".SetValue(2);
        Log.SetRaise();
        Log.Add('set');
        asserterror P.Lines.DecC.SetValue(5);
        Err();
        Log.Rows();
        Log.Add('close');
        P.Close();
    end;

    local procedure RaisesDelayed()
    var
        P: TestPage "SVN Card Delayed";
    begin
        Init();
        P.OpenEdit();
        P.New();
        P."No.".SetValue(2);
        Log.SetRaise();
        Log.Add('set');
        asserterror P.DecC.SetValue(5);
        Err();
        Log.Rows();
        Log.Add('close');
        P.Close();
    end;

    local procedure Err()
    begin
        Log.Add(StrSubstNo('err=%1 code=%2', GetLastErrorText(), GetLastErrorCode()));
    end;

    [Test]
    procedure Card_TextAfterTypedKey_InsertsBeforeOnValidate()
    begin
        Card('T', true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Txt) stored=Yes count=2 var=[abc] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Card_TextWithoutKey_InsertsBeforeOnValidate()
    begin
        Card('T', false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Txt) stored=Yes count=2 var=[abc] rec=0/ xrec=0/; close; OnModify(0); rows:; 0/; 1/one; ');
    end;

    [Test]
    procedure Card_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        Card('D', true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Card_DecimalWithoutKey_InsertsBeforeOnValidate()
    begin
        Card('D', false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Dec) stored=Yes count=2 var=[5] rec=0/ xrec=0/; close; OnModify(0); rows:; 0/; 1/one; ');
    end;

    [Test]
    procedure Card_BooleanAfterTypedKey_InsertsBeforeOnValidate()
    begin
        Card('B', true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Bool) stored=Yes count=2 var=[Yes] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Card_BooleanWithoutKey_InsertsBeforeOnValidate()
    begin
        Card('B', false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Bool) stored=Yes count=2 var=[Yes] rec=0/ xrec=0/; close; OnModify(0); rows:; 0/; 1/one; ');
    end;

    [Test]
    procedure Card_OptionAfterTypedKey_InsertsBeforeOnValidate()
    begin
        Card('O', true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Opt) stored=Yes count=2 var=[Second] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure Card_OptionWithoutKey_InsertsBeforeOnValidate()
    begin
        Card('O', false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Opt) stored=Yes count=2 var=[Second] rec=0/ xrec=0/; close; OnModify(0); rows:; 0/; 1/one; ');
    end;

    [Test]
    procedure DelayedCard_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        CardDelayed(true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure DelayedCard_DecimalWithoutKey_StoresNothing()
    begin
        CardDelayed(false);
        Verify('OnNewRecord; set; val(Dec) stored=No count=1 var=[5] rec=0/ xrec=0/; close; rows:; 1/one; ');
    end;

    [Test]
    procedure List_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        List(true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure List_DecimalWithoutKey_StoresNothing()
    begin
        List(false);
        Verify('OnNewRecord; set; val(Dec) stored=No count=1 var=[5] rec=0/ xrec=0/; close; rows:; 1/one; ');
    end;

    [Test]
    procedure DelayedList_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        ListDelayed(true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure DelayedList_DecimalWithoutKey_StoresNothing()
    begin
        ListDelayed(false);
        Verify('OnNewRecord; set; val(Dec) stored=No count=1 var=[5] rec=0/ xrec=0/; close; rows:; 1/one; ');
    end;

    [Test]
    procedure ListPart_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        Part(true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure ListPart_DecimalWithoutKey_StoresNothing()
    begin
        Part(false);
        Verify('OnNewRecord; set; val(Dec) stored=No count=1 var=[5] rec=0/ xrec=0/; close; rows:; 1/one; ');
    end;

    [Test]
    procedure DelayedListPart_DecimalAfterTypedKey_InsertsBeforeOnValidate()
    begin
        PartDelayed(true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; close; OnModify(2); rows:; 1/one; 2/; ');
    end;

    [Test]
    procedure DelayedListPart_DecimalWithoutKey_StoresNothing()
    begin
        PartDelayed(false);
        Verify('OnNewRecord; set; val(Dec) stored=No count=1 var=[5] rec=0/ xrec=0/; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_TextOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        Raises('T', true, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Txt) stored=Yes count=2 var=[abc] rec=2/ xrec=2/; err=Validation error for Field: TxtC,  Message = ''svn validate refused'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_TextOnValidateError_WithoutKey_RollsBackInsertedRow()
    begin
        Raises('T', false, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Txt) stored=Yes count=2 var=[abc] rec=0/ xrec=0/; err=Validation error for Field: TxtC,  Message = ''svn validate refused'' code=TestValidation; no=0; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_DecimalOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        Raises('D', true, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; err=Validation error for Field: DecC,  Message = ''svn validate refused'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_DecimalOnValidateError_WithoutKey_RollsBackInsertedRow()
    begin
        Raises('D', false, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); val(Dec) stored=Yes count=2 var=[5] rec=0/ xrec=0/; err=Validation error for Field: DecC,  Message = ''svn validate refused'' code=TestValidation; no=0; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_BooleanOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        Raises('B', true, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Bool) stored=Yes count=2 var=[Yes] rec=2/ xrec=2/; err=Validation error for Field: BoolC,  Message = ''svn validate refused'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_OptionOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        Raises('O', true, false);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Opt) stored=Yes count=2 var=[Second] rec=2/ xrec=2/; err=Validation error for Field: OptC,  Message = ''svn validate refused'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_TextTooLong_AfterTypedKey_InsertsThenRollsBack()
    begin
        Raises('T', true, true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); err=Validation error for Field: TxtC,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: abcdefghijk'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_DecimalNotConvertible_AfterTypedKey_InsertsThenRollsBack()
    begin
        Raises('D', true, true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); err=Validation error for Field: DecC,  Message = ''Your entry of ''abc'' is not an acceptable value for ''DecC''. ''abc'' is not a part of a valid decimal expression.'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_DecimalNotConvertible_WithoutKey_InsertsThenRollsBack()
    begin
        Raises('D', false, true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(0); err=Validation error for Field: DecC,  Message = ''Your entry of ''abc'' is not an acceptable value for ''DecC''. ''abc'' is not a part of a valid decimal expression.'' code=TestValidation; no=0; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_BooleanNotConvertible_AfterTypedKey_InsertsThenRollsBack()
    begin
        Raises('B', true, true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); err=Validation error for Field: BoolC,  Message = ''Your entry of ''abc'' is not an acceptable value for ''BoolC''.'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure Card_OptionNotConvertible_AfterTypedKey_InsertsThenRollsBack()
    begin
        Raises('O', true, true);
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); err=Validation error for Field: OptC,  Message = ''Your entry of ''abc'' is not an acceptable value for ''OptC''.'' code=TestValidation; no=2; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure List_DecimalOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        RaisesList();
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; err=Validation error for Field: DecC,  Message = ''svn validate refused'' code=TestValidation; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure ListPart_DecimalOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        RaisesPart();
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; err=Validation error for Field: DecC,  Message = ''svn validate refused'' code=TestValidation; rows:; 1/one; close; rows:; 1/one; ');
    end;

    [Test]
    procedure DelayedCard_DecimalOnValidateError_AfterTypedKey_RollsBackInsertedRow()
    begin
        RaisesDelayed();
        Verify('OnNewRecord; set; OnInsertRecord; OnInsert(2); val(Dec) stored=Yes count=2 var=[5] rec=2/ xrec=2/; err=Validation error for Field: DecC,  Message = ''svn validate refused'' code=TestValidation; rows:; 1/one; close; rows:; 1/one; ');
    end;
}
