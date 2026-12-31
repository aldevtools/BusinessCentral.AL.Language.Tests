// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testfield-setvalue-method
// Scope: in-scope
// Probe: measured as a standalone app on a local BC 28.5 service tier; every expected string below is what that tier produced.
// Facts: TestPage SetValue on a control bound to a page variable (field of a record variable, array element): the errors the
// insert after New raises from SetValue (duplicate key, OnInsert error, a row OnOpenPage inserted) on Card and Document, and
// which row and variable OnValidate sees after First, Last, Next, Previous, GoToRecord, an action and Page.Run with Trap.
// Not measured: BC 27.5 and 29.0 (the corpus CI checks them); List or ListPart insert errors; a typed field that is not the
// key; a second SetValue; a temporary source table or another kind of key. The measurement also read the control after the
// SetValue that follows New; those tests do not assert that read.
// BC versions: 28 (27 and 29 by CI)

codeunit 76443 "TPG SetValueExprRows Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "SVB Log";

    local procedure Init()
    var
        Line: Record "SVB Line";
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to 3 do begin
            Line."No." := I;
            Line.Name := 'n' + Format(I);
            Line.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Verify(Expected: Text)
    begin
        Log.Rows();
        Assert.AreEqual(Expected, Log.Get(), 'trigger order, record state and rows');
    end;

    local procedure ListAfter(Step: Text)
    var
        P: TestPage "SVB List";
        Line: Record "SVB Line";
    begin
        Init();
        P.OpenEdit();
        case Step of
            'First':
                P.First();
            'Last':
                P.Last();
            'Next':
                P.Next();
            'Previous':
                begin
                    P.Next();
                    P.Previous();
                end;
            'GoToRecord':
                begin
                    Line.Get(2);
                    P.GoToRecord(Line);
                end;
            'Plain':
                P.Plain.Invoke();
            'UpdFalse':
                P.UpdFalse.Invoke();
            'UpdTrue':
                P.UpdTrue.Invoke();
        end;
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Add('ctl=' + P.DecC.Value());
        P.Close();
    end;

    local procedure Trapped(Update: Boolean)
    var
        P: TestPage "SVB List";
    begin
        Init();
        if Update then
            Log.SetFlag('UPDATE');
        P.Trap();
        Page.Run(Page::"SVB List");
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Add('ctl=' + P.DecC.Value());
        P.Close();
    end;

    local procedure Index(Flag: Text; Step: Text)
    var
        P: TestPage "SVB Index";
    begin
        Init();
        Log.SetFlag(Flag);
        P.OpenEdit();
        case Step of
            'Last':
                P.Last();
            'Next2':
                begin
                    P.Next();
                    P.Next();
                end;
        end;
        Log.Add('set');
        P.Elem.SetValue(5);
        Log.Add('ctl=' + P.Elem.Value());
        P.Close();
    end;

    local procedure RowArray(Step: Text)
    var
        P: TestPage "SVB Row Array";
        Line: Record "SVB Line";
    begin
        Init();
        P.OpenEdit();
        case Step of
            'First':
                P.First();
            'Second':
                begin
                    P.First();
                    P.Next();
                end;
            'FirstAgain':
                begin
                    P.First();
                    P.Next();
                    P.Previous();
                end;
            'GoTo2':
                begin
                    Line.Get(2);
                    P.GoToRecord(Line);
                end;
            'Last':
                P.Last();
        end;
        Log.Add('set');
        P.Elem.SetValue(5);
        Log.Add('ctl=' + P.Elem.Value());
        P.Close();
    end;

    local procedure DocInsertRaises(No: Integer; Flag: Text)
    var
        P: TestPage "SVB Document";
    begin
        Init();
        Log.SetFlag(Flag);
        P.OpenEdit();
        P.New();
        P."No.".SetValue(No);
        Log.Add('set');
        asserterror P.DecC.SetValue(5);
    end;

    local procedure CardInsertRaises(No: Integer; Flag: Text)
    var
        P: TestPage "SVB Card";
    begin
        Init();
        Log.SetFlag(Flag);
        P.OpenEdit();
        P.New();
        P."No.".SetValue(No);
        Log.Add('set');
        asserterror P.DecC.SetValue(5);
    end;

    local procedure DocAfterError(No: Integer)
    var
        P: TestPage "SVB Document";
    begin
        Init();
        P.OpenEdit();
        P.New();
        P."No.".SetValue(No);
        Log.Add('set');
        asserterror P.DecC.SetValue(5);
        Err();
        Log.Rows();
        Log.Add('close');
        P.Close();
    end;

    local procedure CardAfterError(No: Integer)
    var
        P: TestPage "SVB Card";
    begin
        Init();
        P.OpenEdit();
        P.New();
        P."No.".SetValue(No);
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
    procedure List_NoStep_ValidatesOnFirstRow()
    begin
        ListAfter('none');
        Verify('set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterFirst_ValidatesOnFirstRow()
    begin
        ListAfter('First');
        Verify('set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterLast_ValidatesOnLastRow()
    begin
        ListAfter('Last');
        Verify('set; val stored=Yes count=3 var=[5] rec=3/n3 xrec=3/n3; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterNext_ValidatesOnSecondRow()
    begin
        ListAfter('Next');
        Verify('set; val stored=Yes count=3 var=[5] rec=2/n2 xrec=2/n2; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterPrevious_ValidatesOnFirstRow()
    begin
        ListAfter('Previous');
        Verify('set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterGoToRecord_ValidatesOnThatRow()
    begin
        ListAfter('GoToRecord');
        Verify('set; val stored=Yes count=3 var=[5] rec=2/n2 xrec=2/n2; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterAction_TakesTheSetValue()
    begin
        ListAfter('Plain');
        Verify('Plain; set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterActionUpdateFalse_TakesTheSetValue()
    begin
        ListAfter('UpdFalse');
        Verify('UpdFalse; set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure List_AfterActionUpdateTrue_TakesTheSetValue()
    begin
        ListAfter('UpdTrue');
        Verify('UpdTrue; set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure TrappedList_ValidatesOnFirstRow()
    begin
        Trapped(false);
        Verify('set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure TrappedList_UpdateInOnOpenPage_ValidatesOnFirstRow()
    begin
        Trapped(true);
        Verify('OpenUpdate; set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure ArrayElementByVariableIndex_WritesFirstElement()
    begin
        Index('', '');
        Verify('set; val stored=Yes count=3 var=[5,22 idx=1] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure ArrayElementByIndexChangedOnLast_WritesSecondElement()
    begin
        Index('MOVE', 'Last');
        Verify('set; val stored=Yes count=3 var=[11,5 idx=2] rec=3/n3 xrec=3/n3; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure ArrayElementByIndexChangedOnNext_WritesSecondElement()
    begin
        Index('MOVE', 'Next2');
        Verify('set; val stored=Yes count=3 var=[11,5 idx=2] rec=3/n3 xrec=3/n3; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_Open_ReadsBackTheSetValue()
    begin
        RowArray('');
        Verify('agr(1); agr(2); agr(3); agr(1); set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_First_ReadsBackTheSetValue()
    begin
        RowArray('First');
        Verify('agr(1); agr(2); agr(3); agr(1); set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_SecondRow_ReadsTheRowAgainThenKeepsTheSetValue()
    begin
        RowArray('Second');
        Verify('agr(1); agr(2); agr(3); agr(1); set; agr(2); val stored=Yes count=3 var=[5] rec=2/n2 xrec=2/n2; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_BackOnFirstRow_ReadsBackTheSetValue()
    begin
        RowArray('FirstAgain');
        Verify('agr(1); agr(2); agr(3); agr(1); set; val stored=Yes count=3 var=[5] rec=1/n1 xrec=1/n1; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_GoToRecord_ReadsTheRowAgainThenKeepsTheSetValue()
    begin
        RowArray('GoTo2');
        Verify('agr(1); agr(2); agr(3); agr(1); set; agr(2); val stored=Yes count=3 var=[5] rec=2/n2 xrec=2/n2; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure RowArray_LastRow_ReadsTheRowAgainThenKeepsTheSetValue()
    begin
        RowArray('Last');
        Verify('agr(1); agr(2); agr(3); agr(1); set; agr(3); val stored=Yes count=3 var=[5] rec=3/n3 xrec=3/n3; ctl=5.00; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure Document_NewKey_InsertsBeforeOnValidate()
    var
        P: TestPage "SVB Document";
    begin
        Init();
        P.OpenEdit();
        P.New();
        P."No.".SetValue(7);
        Log.Add('set');
        P.DecC.SetValue(5);
        Log.Rows();
        Log.Add('close');
        P.Close();
        Verify('set; OnInsert(7); val stored=Yes count=4 var=[5] rec=7/ xrec=7/; rows:; 1/n1; 2/n2; 3/n3; 7/; close; rows:; 1/n1; 2/n2; 3/n3; 7/; ');
    end;

    [Test]
    procedure Document_DuplicateKey_RaisesFromSetValue()
    begin
        DocAfterError(1);
        Verify('set; OnInsert(1); val stored=Yes count=3 var=[5] rec=1/ xrec=1/; OnInsert(1); err=Validation error for Field: ,  Message = ''The record in table SVB Line already exists. Identification fields and values: No.=''1'''' code=TestValidation; rows:; 1/n1; 2/n2; 3/n3; close; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure Card_DuplicateKey_RaisesFromSetValue()
    begin
        CardAfterError(1);
        Verify('set; OnInsert(1); val stored=Yes count=3 var=[5] rec=1/ xrec=1/; OnInsert(1); err=Validation error for Field: ,  Message = ''The record in table SVB Line already exists. Identification fields and values: No.=''1'''' code=TestValidation; rows:; 1/n1; 2/n2; 3/n3; close; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure Document_OnInsertError_RaisesFromSetValue()
    begin
        DocAfterError(99);
        Verify('set; OnInsert(99); val stored=No count=3 var=[5] rec=99/ xrec=99/; OnInsert(99); err=Validation error for Field: ,  Message = ''svb insert refused'' code=TestValidation; rows:; 1/n1; 2/n2; 3/n3; close; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure Card_OnInsertError_RaisesFromSetValue()
    begin
        CardAfterError(99);
        Verify('set; OnInsert(99); val stored=No count=3 var=[5] rec=99/ xrec=99/; OnInsert(99); err=Validation error for Field: ,  Message = ''svb insert refused'' code=TestValidation; rows:; 1/n1; 2/n2; 3/n3; close; rows:; 1/n1; 2/n2; 3/n3; ');
    end;

    [Test]
    procedure Document_RowInsertedOnOpenPage_RaisesDuplicateFromSetValue()
    begin
        DocInsertRaises(5, 'OPENINSERT');
        Assert.AreEqual('Validation error for Field: ,  Message = ''The record in table SVB Line already exists. Identification fields and values: No.=''5''''', GetLastErrorText(), 'error of SetValue');
    end;

    [Test]
    procedure Card_RowInsertedOnOpenPage_RaisesDuplicateFromSetValue()
    begin
        CardInsertRaises(5, 'OPENINSERT');
        Assert.AreEqual('Validation error for Field: ,  Message = ''The record in table SVB Line already exists. Identification fields and values: No.=''5''''', GetLastErrorText(), 'error of SetValue');
    end;
}
