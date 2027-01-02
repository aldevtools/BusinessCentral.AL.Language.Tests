// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-asinteger-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageOptionWithoutMemberPages.al; BC versions: 27.5+
//
// Area: what Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime and AssertEquals (the number, its text, 0, a blank
// text, the next number and the text One) of a control answer for an Option with the members Zero,One,Two,,Four and an Enum with the values 0, 1, 2, 5, 737 and 1000, at numbers with a
// member, at the blank member 3 and at numbers without one. Sources: a table field, one with OptionCaption, controls with a longer and a
// shorter OptionCaption, page variables, a procedure, an extensible and a fixed enum, an extension control, a list and a request page; at
// fewer numbers a FlowField, a cuegroup, an enum control with OptionCaption, HideValue, BlankZero and CaptionClass.
// Skipped: SetValue, and AsDateTime: BC raises an exception of its own there that no asserterror catches,
// an InvalidCastException for a number with a caption and a NullReferenceException for one without.
// Result: a number has a caption when its member has a name and its caption, where there is one, is not empty; blanks count as a caption.
// With a caption Value shows it, AsInteger, AsDecimal, AsDate and AsTime read the number, AsBoolean raises, and AssertEquals compares an
// Integer by its caption. Without one Value shows the number, AssertEquals accepts its text and every Integer
// without a caption, and the other reads answer 0,
// false or a blank, whatever the number is. Source, page kind and extension change nothing.
// BlankZero shows nothing for 0 and for a number without a caption. In a cuegroup Value and AssertEquals take the number, and every number
// answers as one with a caption does.
codeunit 87884 "TP Option Without Member"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Number: Integer;
        Answer: Text;

    local procedure Initialize()
    var
        Row: Record "TP Option Member Row";
    begin
        Row.DeleteAll();
        Answer := '';
    end;

    local procedure Store(NewNumber: Integer)
    var
        Row: Record "TP Option Member Row";
    begin
        Row."No." := 'R1';
        Row.Opt := NewNumber;
        Row.OptCap := NewNumber;
        Row.EnumGap := NewNumber;
        Row.EnumFixed := NewNumber;
        Row.OptSpace := NewNumber;
        Row.OptCapSpace := NewNumber;
        Row.EnumSpace := NewNumber;
        Row.Insert();
    end;

    local procedure RunRequest(NewNumber: Integer; Expected: Text)
    var
        Rep: Report "TP Option Member Report";
    begin
        Number := NewNumber;
        Rep.SetNumber(NewNumber);
        Commit(); // a request page does not open inside a write transaction
        Rep.RunModal();
        Assert.AreEqual(Expected, Answer, 'reads');
    end;

    [RequestPageHandler]
    procedure OptReqHandler(var Request: TestRequestPage "TP Option Member Report")
    begin
        Answer := ReadRequest(Request, 'OptReq', Number);
        Request.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure EnumReqHandler(var Request: TestRequestPage "TP Option Member Report")
    begin
        Answer := ReadRequest(Request, 'EnumReq', Number);
        Request.OK().Invoke();
    end;

    local procedure Failed(): Text
    begin
        // an error names the type behind "Destination"
        exit('!' + GetLastErrorCode() + CopyStr(GetLastErrorText(), StrPos(GetLastErrorText() + 'Destination', 'Destination')));
    end;

    local procedure DateText(Got: Date): Text
    begin
        if Got = 0D then
            exit('');
        if Got = ClosingDate(Got) then
            exit('C' + Format(NormalDate(Got), 0, 9));
        exit(Format(Got, 0, 9));
    end;

    local procedure ReadCard(var Pg: TestPage "TP Option Member Card"; Control: Text; N: Integer) Result: Text
    begin
        Result := CellCard(Pg, Control + '_Value', N);
        Result += '|I:' + CellCard(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellCard(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellCard(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellCard(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellCard(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellCard(Pg, Control + '_EqualsNumber', N);
        Result += CellCard(Pg, Control + '_EqualsNumberText', N);
        Result += CellCard(Pg, Control + '_EqualsZero', N);
        Result += CellCard(Pg, Control + '_EqualsBlank', N);
        Result += CellCard(Pg, Control + '_EqualsNext', N);
        Result += CellCard(Pg, Control + '_EqualsOne', N);
    end;

    local procedure CellCard(var Pg: TestPage "TP Option Member Card"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellCard(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellCard(var Pg: TestPage "TP Option Member Card"; Cell: Text; N: Integer; var Got: Text)
    begin
        Got := '=';
        case Cell of
            'OptField_Value':
                Got := Pg.OptField.Value();
            'OptField_AsInteger':
                Got := Format(Pg.OptField.AsInteger(), 0, 9);
            'OptField_AsDecimal':
                Got := Format(Pg.OptField.AsDecimal(), 0, 9);
            'OptField_AsBoolean':
                Got := Format(Pg.OptField.AsBoolean(), 0, 9);
            'OptField_AsDate':
                Got := DateText(Pg.OptField.AsDate());
            'OptField_AsTime':
                Got := Format(Pg.OptField.AsTime(), 0, 9);
            'OptField_EqualsNumber':
                Pg.OptField.AssertEquals(N);
            'OptField_EqualsNumberText':
                Pg.OptField.AssertEquals(Format(N, 0, 9));
            'OptField_EqualsZero':
                Pg.OptField.AssertEquals(0);
            'OptField_EqualsBlank':
                Pg.OptField.AssertEquals('');
            'OptField_EqualsNext':
                Pg.OptField.AssertEquals(N + 1);
            'OptField_EqualsOne':
                Pg.OptField.AssertEquals('One');
            'OptFieldCap_Value':
                Got := Pg.OptFieldCap.Value();
            'OptFieldCap_AsInteger':
                Got := Format(Pg.OptFieldCap.AsInteger(), 0, 9);
            'OptFieldCap_AsDecimal':
                Got := Format(Pg.OptFieldCap.AsDecimal(), 0, 9);
            'OptFieldCap_AsBoolean':
                Got := Format(Pg.OptFieldCap.AsBoolean(), 0, 9);
            'OptFieldCap_AsDate':
                Got := DateText(Pg.OptFieldCap.AsDate());
            'OptFieldCap_AsTime':
                Got := Format(Pg.OptFieldCap.AsTime(), 0, 9);
            'OptFieldCap_EqualsNumber':
                Pg.OptFieldCap.AssertEquals(N);
            'OptFieldCap_EqualsNumberText':
                Pg.OptFieldCap.AssertEquals(Format(N, 0, 9));
            'OptFieldCap_EqualsZero':
                Pg.OptFieldCap.AssertEquals(0);
            'OptFieldCap_EqualsBlank':
                Pg.OptFieldCap.AssertEquals('');
            'OptFieldCap_EqualsNext':
                Pg.OptFieldCap.AssertEquals(N + 1);
            'OptFieldCap_EqualsOne':
                Pg.OptFieldCap.AssertEquals('One');
            'OptCtlLong_Value':
                Got := Pg.OptCtlLong.Value();
            'OptCtlLong_AsInteger':
                Got := Format(Pg.OptCtlLong.AsInteger(), 0, 9);
            'OptCtlLong_AsDecimal':
                Got := Format(Pg.OptCtlLong.AsDecimal(), 0, 9);
            'OptCtlLong_AsBoolean':
                Got := Format(Pg.OptCtlLong.AsBoolean(), 0, 9);
            'OptCtlLong_AsDate':
                Got := DateText(Pg.OptCtlLong.AsDate());
            'OptCtlLong_AsTime':
                Got := Format(Pg.OptCtlLong.AsTime(), 0, 9);
            'OptCtlLong_EqualsNumber':
                Pg.OptCtlLong.AssertEquals(N);
            'OptCtlLong_EqualsNumberText':
                Pg.OptCtlLong.AssertEquals(Format(N, 0, 9));
            'OptCtlLong_EqualsZero':
                Pg.OptCtlLong.AssertEquals(0);
            'OptCtlLong_EqualsBlank':
                Pg.OptCtlLong.AssertEquals('');
            'OptCtlLong_EqualsNext':
                Pg.OptCtlLong.AssertEquals(N + 1);
            'OptCtlLong_EqualsOne':
                Pg.OptCtlLong.AssertEquals('One');
            'OptCtlShort_Value':
                Got := Pg.OptCtlShort.Value();
            'OptCtlShort_AsInteger':
                Got := Format(Pg.OptCtlShort.AsInteger(), 0, 9);
            'OptCtlShort_AsDecimal':
                Got := Format(Pg.OptCtlShort.AsDecimal(), 0, 9);
            'OptCtlShort_AsBoolean':
                Got := Format(Pg.OptCtlShort.AsBoolean(), 0, 9);
            'OptCtlShort_AsDate':
                Got := DateText(Pg.OptCtlShort.AsDate());
            'OptCtlShort_AsTime':
                Got := Format(Pg.OptCtlShort.AsTime(), 0, 9);
            'OptCtlShort_EqualsNumber':
                Pg.OptCtlShort.AssertEquals(N);
            'OptCtlShort_EqualsNumberText':
                Pg.OptCtlShort.AssertEquals(Format(N, 0, 9));
            'OptCtlShort_EqualsZero':
                Pg.OptCtlShort.AssertEquals(0);
            'OptCtlShort_EqualsBlank':
                Pg.OptCtlShort.AssertEquals('');
            'OptCtlShort_EqualsNext':
                Pg.OptCtlShort.AssertEquals(N + 1);
            'OptCtlShort_EqualsOne':
                Pg.OptCtlShort.AssertEquals('One');
            'OptVar_Value':
                Got := Pg.OptVar.Value();
            'OptVar_AsInteger':
                Got := Format(Pg.OptVar.AsInteger(), 0, 9);
            'OptVar_AsDecimal':
                Got := Format(Pg.OptVar.AsDecimal(), 0, 9);
            'OptVar_AsBoolean':
                Got := Format(Pg.OptVar.AsBoolean(), 0, 9);
            'OptVar_AsDate':
                Got := DateText(Pg.OptVar.AsDate());
            'OptVar_AsTime':
                Got := Format(Pg.OptVar.AsTime(), 0, 9);
            'OptVar_EqualsNumber':
                Pg.OptVar.AssertEquals(N);
            'OptVar_EqualsNumberText':
                Pg.OptVar.AssertEquals(Format(N, 0, 9));
            'OptVar_EqualsZero':
                Pg.OptVar.AssertEquals(0);
            'OptVar_EqualsBlank':
                Pg.OptVar.AssertEquals('');
            'OptVar_EqualsNext':
                Pg.OptVar.AssertEquals(N + 1);
            'OptVar_EqualsOne':
                Pg.OptVar.AssertEquals('One');
            'OptVarCap_Value':
                Got := Pg.OptVarCap.Value();
            'OptVarCap_AsInteger':
                Got := Format(Pg.OptVarCap.AsInteger(), 0, 9);
            'OptVarCap_AsDecimal':
                Got := Format(Pg.OptVarCap.AsDecimal(), 0, 9);
            'OptVarCap_AsBoolean':
                Got := Format(Pg.OptVarCap.AsBoolean(), 0, 9);
            'OptVarCap_AsDate':
                Got := DateText(Pg.OptVarCap.AsDate());
            'OptVarCap_AsTime':
                Got := Format(Pg.OptVarCap.AsTime(), 0, 9);
            'OptVarCap_EqualsNumber':
                Pg.OptVarCap.AssertEquals(N);
            'OptVarCap_EqualsNumberText':
                Pg.OptVarCap.AssertEquals(Format(N, 0, 9));
            'OptVarCap_EqualsZero':
                Pg.OptVarCap.AssertEquals(0);
            'OptVarCap_EqualsBlank':
                Pg.OptVarCap.AssertEquals('');
            'OptVarCap_EqualsNext':
                Pg.OptVarCap.AssertEquals(N + 1);
            'OptVarCap_EqualsOne':
                Pg.OptVarCap.AssertEquals('One');
            'OptCall_Value':
                Got := Pg.OptCall.Value();
            'OptCall_AsInteger':
                Got := Format(Pg.OptCall.AsInteger(), 0, 9);
            'OptCall_AsDecimal':
                Got := Format(Pg.OptCall.AsDecimal(), 0, 9);
            'OptCall_AsBoolean':
                Got := Format(Pg.OptCall.AsBoolean(), 0, 9);
            'OptCall_AsDate':
                Got := DateText(Pg.OptCall.AsDate());
            'OptCall_AsTime':
                Got := Format(Pg.OptCall.AsTime(), 0, 9);
            'OptCall_EqualsNumber':
                Pg.OptCall.AssertEquals(N);
            'OptCall_EqualsNumberText':
                Pg.OptCall.AssertEquals(Format(N, 0, 9));
            'OptCall_EqualsZero':
                Pg.OptCall.AssertEquals(0);
            'OptCall_EqualsBlank':
                Pg.OptCall.AssertEquals('');
            'OptCall_EqualsNext':
                Pg.OptCall.AssertEquals(N + 1);
            'OptCall_EqualsOne':
                Pg.OptCall.AssertEquals('One');
            'EnumField_Value':
                Got := Pg.EnumField.Value();
            'EnumField_AsInteger':
                Got := Format(Pg.EnumField.AsInteger(), 0, 9);
            'EnumField_AsDecimal':
                Got := Format(Pg.EnumField.AsDecimal(), 0, 9);
            'EnumField_AsBoolean':
                Got := Format(Pg.EnumField.AsBoolean(), 0, 9);
            'EnumField_AsDate':
                Got := DateText(Pg.EnumField.AsDate());
            'EnumField_AsTime':
                Got := Format(Pg.EnumField.AsTime(), 0, 9);
            'EnumField_EqualsNumber':
                Pg.EnumField.AssertEquals(N);
            'EnumField_EqualsNumberText':
                Pg.EnumField.AssertEquals(Format(N, 0, 9));
            'EnumField_EqualsZero':
                Pg.EnumField.AssertEquals(0);
            'EnumField_EqualsBlank':
                Pg.EnumField.AssertEquals('');
            'EnumField_EqualsNext':
                Pg.EnumField.AssertEquals(N + 1);
            'EnumField_EqualsOne':
                Pg.EnumField.AssertEquals('One');
            'EnumFixed_Value':
                Got := Pg.EnumFixed.Value();
            'EnumFixed_AsInteger':
                Got := Format(Pg.EnumFixed.AsInteger(), 0, 9);
            'EnumFixed_AsDecimal':
                Got := Format(Pg.EnumFixed.AsDecimal(), 0, 9);
            'EnumFixed_AsBoolean':
                Got := Format(Pg.EnumFixed.AsBoolean(), 0, 9);
            'EnumFixed_AsDate':
                Got := DateText(Pg.EnumFixed.AsDate());
            'EnumFixed_AsTime':
                Got := Format(Pg.EnumFixed.AsTime(), 0, 9);
            'EnumFixed_EqualsNumber':
                Pg.EnumFixed.AssertEquals(N);
            'EnumFixed_EqualsNumberText':
                Pg.EnumFixed.AssertEquals(Format(N, 0, 9));
            'EnumFixed_EqualsZero':
                Pg.EnumFixed.AssertEquals(0);
            'EnumFixed_EqualsBlank':
                Pg.EnumFixed.AssertEquals('');
            'EnumFixed_EqualsNext':
                Pg.EnumFixed.AssertEquals(N + 1);
            'EnumFixed_EqualsOne':
                Pg.EnumFixed.AssertEquals('One');
            'EnumVar_Value':
                Got := Pg.EnumVar.Value();
            'EnumVar_AsInteger':
                Got := Format(Pg.EnumVar.AsInteger(), 0, 9);
            'EnumVar_AsDecimal':
                Got := Format(Pg.EnumVar.AsDecimal(), 0, 9);
            'EnumVar_AsBoolean':
                Got := Format(Pg.EnumVar.AsBoolean(), 0, 9);
            'EnumVar_AsDate':
                Got := DateText(Pg.EnumVar.AsDate());
            'EnumVar_AsTime':
                Got := Format(Pg.EnumVar.AsTime(), 0, 9);
            'EnumVar_EqualsNumber':
                Pg.EnumVar.AssertEquals(N);
            'EnumVar_EqualsNumberText':
                Pg.EnumVar.AssertEquals(Format(N, 0, 9));
            'EnumVar_EqualsZero':
                Pg.EnumVar.AssertEquals(0);
            'EnumVar_EqualsBlank':
                Pg.EnumVar.AssertEquals('');
            'EnumVar_EqualsNext':
                Pg.EnumVar.AssertEquals(N + 1);
            'EnumVar_EqualsOne':
                Pg.EnumVar.AssertEquals('One');
            'OptExt_Value':
                Got := Pg.OptExt.Value();
            'OptExt_AsInteger':
                Got := Format(Pg.OptExt.AsInteger(), 0, 9);
            'OptExt_AsDecimal':
                Got := Format(Pg.OptExt.AsDecimal(), 0, 9);
            'OptExt_AsBoolean':
                Got := Format(Pg.OptExt.AsBoolean(), 0, 9);
            'OptExt_AsDate':
                Got := DateText(Pg.OptExt.AsDate());
            'OptExt_AsTime':
                Got := Format(Pg.OptExt.AsTime(), 0, 9);
            'OptExt_EqualsNumber':
                Pg.OptExt.AssertEquals(N);
            'OptExt_EqualsNumberText':
                Pg.OptExt.AssertEquals(Format(N, 0, 9));
            'OptExt_EqualsZero':
                Pg.OptExt.AssertEquals(0);
            'OptExt_EqualsBlank':
                Pg.OptExt.AssertEquals('');
            'OptExt_EqualsNext':
                Pg.OptExt.AssertEquals(N + 1);
            'OptExt_EqualsOne':
                Pg.OptExt.AssertEquals('One');
            'OptSpace_Value':
                Got := Pg.OptSpace.Value();
            'OptSpace_AsInteger':
                Got := Format(Pg.OptSpace.AsInteger(), 0, 9);
            'OptSpace_AsDecimal':
                Got := Format(Pg.OptSpace.AsDecimal(), 0, 9);
            'OptSpace_AsBoolean':
                Got := Format(Pg.OptSpace.AsBoolean(), 0, 9);
            'OptSpace_AsDate':
                Got := DateText(Pg.OptSpace.AsDate());
            'OptSpace_AsTime':
                Got := Format(Pg.OptSpace.AsTime(), 0, 9);
            'OptSpace_EqualsNumber':
                Pg.OptSpace.AssertEquals(N);
            'OptSpace_EqualsNumberText':
                Pg.OptSpace.AssertEquals(Format(N, 0, 9));
            'OptSpace_EqualsZero':
                Pg.OptSpace.AssertEquals(0);
            'OptSpace_EqualsBlank':
                Pg.OptSpace.AssertEquals('');
            'OptSpace_EqualsNext':
                Pg.OptSpace.AssertEquals(N + 1);
            'OptSpace_EqualsOne':
                Pg.OptSpace.AssertEquals('One');
            'OptCapSpace_Value':
                Got := Pg.OptCapSpace.Value();
            'OptCapSpace_AsInteger':
                Got := Format(Pg.OptCapSpace.AsInteger(), 0, 9);
            'OptCapSpace_AsDecimal':
                Got := Format(Pg.OptCapSpace.AsDecimal(), 0, 9);
            'OptCapSpace_AsBoolean':
                Got := Format(Pg.OptCapSpace.AsBoolean(), 0, 9);
            'OptCapSpace_AsDate':
                Got := DateText(Pg.OptCapSpace.AsDate());
            'OptCapSpace_AsTime':
                Got := Format(Pg.OptCapSpace.AsTime(), 0, 9);
            'OptCapSpace_EqualsNumber':
                Pg.OptCapSpace.AssertEquals(N);
            'OptCapSpace_EqualsNumberText':
                Pg.OptCapSpace.AssertEquals(Format(N, 0, 9));
            'OptCapSpace_EqualsZero':
                Pg.OptCapSpace.AssertEquals(0);
            'OptCapSpace_EqualsBlank':
                Pg.OptCapSpace.AssertEquals('');
            'OptCapSpace_EqualsNext':
                Pg.OptCapSpace.AssertEquals(N + 1);
            'OptCapSpace_EqualsOne':
                Pg.OptCapSpace.AssertEquals('One');
            'OptCtlSpace_Value':
                Got := Pg.OptCtlSpace.Value();
            'OptCtlSpace_AsInteger':
                Got := Format(Pg.OptCtlSpace.AsInteger(), 0, 9);
            'OptCtlSpace_AsDecimal':
                Got := Format(Pg.OptCtlSpace.AsDecimal(), 0, 9);
            'OptCtlSpace_AsBoolean':
                Got := Format(Pg.OptCtlSpace.AsBoolean(), 0, 9);
            'OptCtlSpace_AsDate':
                Got := DateText(Pg.OptCtlSpace.AsDate());
            'OptCtlSpace_AsTime':
                Got := Format(Pg.OptCtlSpace.AsTime(), 0, 9);
            'OptCtlSpace_EqualsNumber':
                Pg.OptCtlSpace.AssertEquals(N);
            'OptCtlSpace_EqualsNumberText':
                Pg.OptCtlSpace.AssertEquals(Format(N, 0, 9));
            'OptCtlSpace_EqualsZero':
                Pg.OptCtlSpace.AssertEquals(0);
            'OptCtlSpace_EqualsBlank':
                Pg.OptCtlSpace.AssertEquals('');
            'OptCtlSpace_EqualsNext':
                Pg.OptCtlSpace.AssertEquals(N + 1);
            'OptCtlSpace_EqualsOne':
                Pg.OptCtlSpace.AssertEquals('One');
            'EnumSpace_Value':
                Got := Pg.EnumSpace.Value();
            'EnumSpace_AsInteger':
                Got := Format(Pg.EnumSpace.AsInteger(), 0, 9);
            'EnumSpace_AsDecimal':
                Got := Format(Pg.EnumSpace.AsDecimal(), 0, 9);
            'EnumSpace_AsBoolean':
                Got := Format(Pg.EnumSpace.AsBoolean(), 0, 9);
            'EnumSpace_AsDate':
                Got := DateText(Pg.EnumSpace.AsDate());
            'EnumSpace_AsTime':
                Got := Format(Pg.EnumSpace.AsTime(), 0, 9);
            'EnumSpace_EqualsNumber':
                Pg.EnumSpace.AssertEquals(N);
            'EnumSpace_EqualsNumberText':
                Pg.EnumSpace.AssertEquals(Format(N, 0, 9));
            'EnumSpace_EqualsZero':
                Pg.EnumSpace.AssertEquals(0);
            'EnumSpace_EqualsBlank':
                Pg.EnumSpace.AssertEquals('');
            'EnumSpace_EqualsNext':
                Pg.EnumSpace.AssertEquals(N + 1);
            'EnumSpace_EqualsOne':
                Pg.EnumSpace.AssertEquals('One');
            'EnumCtlCap_Value':
                Got := Pg.EnumCtlCap.Value();
            'EnumCtlCap_AsInteger':
                Got := Format(Pg.EnumCtlCap.AsInteger(), 0, 9);
            'EnumCtlCap_AsDecimal':
                Got := Format(Pg.EnumCtlCap.AsDecimal(), 0, 9);
            'EnumCtlCap_AsBoolean':
                Got := Format(Pg.EnumCtlCap.AsBoolean(), 0, 9);
            'EnumCtlCap_AsDate':
                Got := DateText(Pg.EnumCtlCap.AsDate());
            'EnumCtlCap_AsTime':
                Got := Format(Pg.EnumCtlCap.AsTime(), 0, 9);
            'EnumCtlCap_EqualsNumber':
                Pg.EnumCtlCap.AssertEquals(N);
            'EnumCtlCap_EqualsNumberText':
                Pg.EnumCtlCap.AssertEquals(Format(N, 0, 9));
            'EnumCtlCap_EqualsZero':
                Pg.EnumCtlCap.AssertEquals(0);
            'EnumCtlCap_EqualsBlank':
                Pg.EnumCtlCap.AssertEquals('');
            'EnumCtlCap_EqualsNext':
                Pg.EnumCtlCap.AssertEquals(N + 1);
            'EnumCtlCap_EqualsOne':
                Pg.EnumCtlCap.AssertEquals('One');
            'OptHide_Value':
                Got := Pg.OptHide.Value();
            'OptHide_AsInteger':
                Got := Format(Pg.OptHide.AsInteger(), 0, 9);
            'OptHide_AsDecimal':
                Got := Format(Pg.OptHide.AsDecimal(), 0, 9);
            'OptHide_AsBoolean':
                Got := Format(Pg.OptHide.AsBoolean(), 0, 9);
            'OptHide_AsDate':
                Got := DateText(Pg.OptHide.AsDate());
            'OptHide_AsTime':
                Got := Format(Pg.OptHide.AsTime(), 0, 9);
            'OptHide_EqualsNumber':
                Pg.OptHide.AssertEquals(N);
            'OptHide_EqualsNumberText':
                Pg.OptHide.AssertEquals(Format(N, 0, 9));
            'OptHide_EqualsZero':
                Pg.OptHide.AssertEquals(0);
            'OptHide_EqualsBlank':
                Pg.OptHide.AssertEquals('');
            'OptHide_EqualsNext':
                Pg.OptHide.AssertEquals(N + 1);
            'OptHide_EqualsOne':
                Pg.OptHide.AssertEquals('One');
            'OptZero_Value':
                Got := Pg.OptZero.Value();
            'OptZero_AsInteger':
                Got := Format(Pg.OptZero.AsInteger(), 0, 9);
            'OptZero_AsDecimal':
                Got := Format(Pg.OptZero.AsDecimal(), 0, 9);
            'OptZero_AsBoolean':
                Got := Format(Pg.OptZero.AsBoolean(), 0, 9);
            'OptZero_AsDate':
                Got := DateText(Pg.OptZero.AsDate());
            'OptZero_AsTime':
                Got := Format(Pg.OptZero.AsTime(), 0, 9);
            'OptZero_EqualsNumber':
                Pg.OptZero.AssertEquals(N);
            'OptZero_EqualsNumberText':
                Pg.OptZero.AssertEquals(Format(N, 0, 9));
            'OptZero_EqualsZero':
                Pg.OptZero.AssertEquals(0);
            'OptZero_EqualsBlank':
                Pg.OptZero.AssertEquals('');
            'OptZero_EqualsNext':
                Pg.OptZero.AssertEquals(N + 1);
            'OptZero_EqualsOne':
                Pg.OptZero.AssertEquals('One');
            'OptZeroCap_Value':
                Got := Pg.OptZeroCap.Value();
            'OptZeroCap_AsInteger':
                Got := Format(Pg.OptZeroCap.AsInteger(), 0, 9);
            'OptZeroCap_AsDecimal':
                Got := Format(Pg.OptZeroCap.AsDecimal(), 0, 9);
            'OptZeroCap_AsBoolean':
                Got := Format(Pg.OptZeroCap.AsBoolean(), 0, 9);
            'OptZeroCap_AsDate':
                Got := DateText(Pg.OptZeroCap.AsDate());
            'OptZeroCap_AsTime':
                Got := Format(Pg.OptZeroCap.AsTime(), 0, 9);
            'OptZeroCap_EqualsNumber':
                Pg.OptZeroCap.AssertEquals(N);
            'OptZeroCap_EqualsNumberText':
                Pg.OptZeroCap.AssertEquals(Format(N, 0, 9));
            'OptZeroCap_EqualsZero':
                Pg.OptZeroCap.AssertEquals(0);
            'OptZeroCap_EqualsBlank':
                Pg.OptZeroCap.AssertEquals('');
            'OptZeroCap_EqualsNext':
                Pg.OptZeroCap.AssertEquals(N + 1);
            'OptZeroCap_EqualsOne':
                Pg.OptZeroCap.AssertEquals('One');
            'EnumZero_Value':
                Got := Pg.EnumZero.Value();
            'EnumZero_AsInteger':
                Got := Format(Pg.EnumZero.AsInteger(), 0, 9);
            'EnumZero_AsDecimal':
                Got := Format(Pg.EnumZero.AsDecimal(), 0, 9);
            'EnumZero_AsBoolean':
                Got := Format(Pg.EnumZero.AsBoolean(), 0, 9);
            'EnumZero_AsDate':
                Got := DateText(Pg.EnumZero.AsDate());
            'EnumZero_AsTime':
                Got := Format(Pg.EnumZero.AsTime(), 0, 9);
            'EnumZero_EqualsNumber':
                Pg.EnumZero.AssertEquals(N);
            'EnumZero_EqualsNumberText':
                Pg.EnumZero.AssertEquals(Format(N, 0, 9));
            'EnumZero_EqualsZero':
                Pg.EnumZero.AssertEquals(0);
            'EnumZero_EqualsBlank':
                Pg.EnumZero.AssertEquals('');
            'EnumZero_EqualsNext':
                Pg.EnumZero.AssertEquals(N + 1);
            'EnumZero_EqualsOne':
                Pg.EnumZero.AssertEquals('One');
            'OptFlow_Value':
                Got := Pg.OptFlow.Value();
            'OptFlow_AsInteger':
                Got := Format(Pg.OptFlow.AsInteger(), 0, 9);
            'OptFlow_AsDecimal':
                Got := Format(Pg.OptFlow.AsDecimal(), 0, 9);
            'OptFlow_AsBoolean':
                Got := Format(Pg.OptFlow.AsBoolean(), 0, 9);
            'OptFlow_AsDate':
                Got := DateText(Pg.OptFlow.AsDate());
            'OptFlow_AsTime':
                Got := Format(Pg.OptFlow.AsTime(), 0, 9);
            'OptFlow_EqualsNumber':
                Pg.OptFlow.AssertEquals(N);
            'OptFlow_EqualsNumberText':
                Pg.OptFlow.AssertEquals(Format(N, 0, 9));
            'OptFlow_EqualsZero':
                Pg.OptFlow.AssertEquals(0);
            'OptFlow_EqualsBlank':
                Pg.OptFlow.AssertEquals('');
            'OptFlow_EqualsNext':
                Pg.OptFlow.AssertEquals(N + 1);
            'OptFlow_EqualsOne':
                Pg.OptFlow.AssertEquals('One');
            'OptClass_Value':
                Got := Pg.OptClass.Value();
            'OptClass_AsInteger':
                Got := Format(Pg.OptClass.AsInteger(), 0, 9);
            'OptClass_AsDecimal':
                Got := Format(Pg.OptClass.AsDecimal(), 0, 9);
            'OptClass_AsBoolean':
                Got := Format(Pg.OptClass.AsBoolean(), 0, 9);
            'OptClass_AsDate':
                Got := DateText(Pg.OptClass.AsDate());
            'OptClass_AsTime':
                Got := Format(Pg.OptClass.AsTime(), 0, 9);
            'OptClass_EqualsNumber':
                Pg.OptClass.AssertEquals(N);
            'OptClass_EqualsNumberText':
                Pg.OptClass.AssertEquals(Format(N, 0, 9));
            'OptClass_EqualsZero':
                Pg.OptClass.AssertEquals(0);
            'OptClass_EqualsBlank':
                Pg.OptClass.AssertEquals('');
            'OptClass_EqualsNext':
                Pg.OptClass.AssertEquals(N + 1);
            'OptClass_EqualsOne':
                Pg.OptClass.AssertEquals('One');
            'OptCtlNone_Value':
                Got := Pg.OptCtlNone.Value();
            'OptCtlNone_AsInteger':
                Got := Format(Pg.OptCtlNone.AsInteger(), 0, 9);
            'OptCtlNone_AsDecimal':
                Got := Format(Pg.OptCtlNone.AsDecimal(), 0, 9);
            'OptCtlNone_AsBoolean':
                Got := Format(Pg.OptCtlNone.AsBoolean(), 0, 9);
            'OptCtlNone_AsDate':
                Got := DateText(Pg.OptCtlNone.AsDate());
            'OptCtlNone_AsTime':
                Got := Format(Pg.OptCtlNone.AsTime(), 0, 9);
            'OptCtlNone_EqualsNumber':
                Pg.OptCtlNone.AssertEquals(N);
            'OptCtlNone_EqualsNumberText':
                Pg.OptCtlNone.AssertEquals(Format(N, 0, 9));
            'OptCtlNone_EqualsZero':
                Pg.OptCtlNone.AssertEquals(0);
            'OptCtlNone_EqualsBlank':
                Pg.OptCtlNone.AssertEquals('');
            'OptCtlNone_EqualsNext':
                Pg.OptCtlNone.AssertEquals(N + 1);
            'OptCtlNone_EqualsOne':
                Pg.OptCtlNone.AssertEquals('One');
            'OptCue_Value':
                Got := Pg.OptCue.Value();
            'OptCue_AsInteger':
                Got := Format(Pg.OptCue.AsInteger(), 0, 9);
            'OptCue_AsDecimal':
                Got := Format(Pg.OptCue.AsDecimal(), 0, 9);
            'OptCue_AsBoolean':
                Got := Format(Pg.OptCue.AsBoolean(), 0, 9);
            'OptCue_AsDate':
                Got := DateText(Pg.OptCue.AsDate());
            'OptCue_AsTime':
                Got := Format(Pg.OptCue.AsTime(), 0, 9);
            'OptCue_EqualsNumber':
                Pg.OptCue.AssertEquals(N);
            'OptCue_EqualsNumberText':
                Pg.OptCue.AssertEquals(Format(N, 0, 9));
            'OptCue_EqualsZero':
                Pg.OptCue.AssertEquals(0);
            'OptCue_EqualsBlank':
                Pg.OptCue.AssertEquals('');
            'OptCue_EqualsNext':
                Pg.OptCue.AssertEquals(N + 1);
            'OptCue_EqualsOne':
                Pg.OptCue.AssertEquals('One');
            'EnumCue_Value':
                Got := Pg.EnumCue.Value();
            'EnumCue_AsInteger':
                Got := Format(Pg.EnumCue.AsInteger(), 0, 9);
            'EnumCue_AsDecimal':
                Got := Format(Pg.EnumCue.AsDecimal(), 0, 9);
            'EnumCue_AsBoolean':
                Got := Format(Pg.EnumCue.AsBoolean(), 0, 9);
            'EnumCue_AsDate':
                Got := DateText(Pg.EnumCue.AsDate());
            'EnumCue_AsTime':
                Got := Format(Pg.EnumCue.AsTime(), 0, 9);
            'EnumCue_EqualsNumber':
                Pg.EnumCue.AssertEquals(N);
            'EnumCue_EqualsNumberText':
                Pg.EnumCue.AssertEquals(Format(N, 0, 9));
            'EnumCue_EqualsZero':
                Pg.EnumCue.AssertEquals(0);
            'EnumCue_EqualsBlank':
                Pg.EnumCue.AssertEquals('');
            'EnumCue_EqualsNext':
                Pg.EnumCue.AssertEquals(N + 1);
            'EnumCue_EqualsOne':
                Pg.EnumCue.AssertEquals('One');
        end;
    end;

    local procedure ReadList(var Pg: TestPage "TP Option Member List"; Control: Text; N: Integer) Result: Text
    begin
        Result := CellList(Pg, Control + '_Value', N);
        Result += '|I:' + CellList(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellList(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellList(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellList(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellList(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellList(Pg, Control + '_EqualsNumber', N);
        Result += CellList(Pg, Control + '_EqualsNumberText', N);
        Result += CellList(Pg, Control + '_EqualsZero', N);
        Result += CellList(Pg, Control + '_EqualsBlank', N);
        Result += CellList(Pg, Control + '_EqualsNext', N);
        Result += CellList(Pg, Control + '_EqualsOne', N);
    end;

    local procedure CellList(var Pg: TestPage "TP Option Member List"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellList(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellList(var Pg: TestPage "TP Option Member List"; Cell: Text; N: Integer; var Got: Text)
    begin
        Got := '=';
        case Cell of
            'OptField_Value':
                Got := Pg.OptField.Value();
            'OptField_AsInteger':
                Got := Format(Pg.OptField.AsInteger(), 0, 9);
            'OptField_AsDecimal':
                Got := Format(Pg.OptField.AsDecimal(), 0, 9);
            'OptField_AsBoolean':
                Got := Format(Pg.OptField.AsBoolean(), 0, 9);
            'OptField_AsDate':
                Got := DateText(Pg.OptField.AsDate());
            'OptField_AsTime':
                Got := Format(Pg.OptField.AsTime(), 0, 9);
            'OptField_EqualsNumber':
                Pg.OptField.AssertEquals(N);
            'OptField_EqualsNumberText':
                Pg.OptField.AssertEquals(Format(N, 0, 9));
            'OptField_EqualsZero':
                Pg.OptField.AssertEquals(0);
            'OptField_EqualsBlank':
                Pg.OptField.AssertEquals('');
            'OptField_EqualsNext':
                Pg.OptField.AssertEquals(N + 1);
            'OptField_EqualsOne':
                Pg.OptField.AssertEquals('One');
            'EnumField_Value':
                Got := Pg.EnumField.Value();
            'EnumField_AsInteger':
                Got := Format(Pg.EnumField.AsInteger(), 0, 9);
            'EnumField_AsDecimal':
                Got := Format(Pg.EnumField.AsDecimal(), 0, 9);
            'EnumField_AsBoolean':
                Got := Format(Pg.EnumField.AsBoolean(), 0, 9);
            'EnumField_AsDate':
                Got := DateText(Pg.EnumField.AsDate());
            'EnumField_AsTime':
                Got := Format(Pg.EnumField.AsTime(), 0, 9);
            'EnumField_EqualsNumber':
                Pg.EnumField.AssertEquals(N);
            'EnumField_EqualsNumberText':
                Pg.EnumField.AssertEquals(Format(N, 0, 9));
            'EnumField_EqualsZero':
                Pg.EnumField.AssertEquals(0);
            'EnumField_EqualsBlank':
                Pg.EnumField.AssertEquals('');
            'EnumField_EqualsNext':
                Pg.EnumField.AssertEquals(N + 1);
            'EnumField_EqualsOne':
                Pg.EnumField.AssertEquals('One');
        end;
    end;

    local procedure ReadRequest(var Pg: TestRequestPage "TP Option Member Report"; Control: Text; N: Integer) Result: Text
    begin
        Result := CellRequest(Pg, Control + '_Value', N);
        Result += '|I:' + CellRequest(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellRequest(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellRequest(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellRequest(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellRequest(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellRequest(Pg, Control + '_EqualsNumber', N);
        Result += CellRequest(Pg, Control + '_EqualsNumberText', N);
        Result += CellRequest(Pg, Control + '_EqualsZero', N);
        Result += CellRequest(Pg, Control + '_EqualsBlank', N);
        Result += CellRequest(Pg, Control + '_EqualsNext', N);
        Result += CellRequest(Pg, Control + '_EqualsOne', N);
    end;

    local procedure CellRequest(var Pg: TestRequestPage "TP Option Member Report"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellRequest(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellRequest(var Pg: TestRequestPage "TP Option Member Report"; Cell: Text; N: Integer; var Got: Text)
    begin
        Got := '=';
        case Cell of
            'OptReq_Value':
                Got := Pg.OptReq.Value();
            'OptReq_AsInteger':
                Got := Format(Pg.OptReq.AsInteger(), 0, 9);
            'OptReq_AsDecimal':
                Got := Format(Pg.OptReq.AsDecimal(), 0, 9);
            'OptReq_AsBoolean':
                Got := Format(Pg.OptReq.AsBoolean(), 0, 9);
            'OptReq_AsDate':
                Got := DateText(Pg.OptReq.AsDate());
            'OptReq_AsTime':
                Got := Format(Pg.OptReq.AsTime(), 0, 9);
            'OptReq_EqualsNumber':
                Pg.OptReq.AssertEquals(N);
            'OptReq_EqualsNumberText':
                Pg.OptReq.AssertEquals(Format(N, 0, 9));
            'OptReq_EqualsZero':
                Pg.OptReq.AssertEquals(0);
            'OptReq_EqualsBlank':
                Pg.OptReq.AssertEquals('');
            'OptReq_EqualsNext':
                Pg.OptReq.AssertEquals(N + 1);
            'OptReq_EqualsOne':
                Pg.OptReq.AssertEquals('One');
            'EnumReq_Value':
                Got := Pg.EnumReq.Value();
            'EnumReq_AsInteger':
                Got := Format(Pg.EnumReq.AsInteger(), 0, 9);
            'EnumReq_AsDecimal':
                Got := Format(Pg.EnumReq.AsDecimal(), 0, 9);
            'EnumReq_AsBoolean':
                Got := Format(Pg.EnumReq.AsBoolean(), 0, 9);
            'EnumReq_AsDate':
                Got := DateText(Pg.EnumReq.AsDate());
            'EnumReq_AsTime':
                Got := Format(Pg.EnumReq.AsTime(), 0, 9);
            'EnumReq_EqualsNumber':
                Pg.EnumReq.AssertEquals(N);
            'EnumReq_EqualsNumberText':
                Pg.EnumReq.AssertEquals(Format(N, 0, 9));
            'EnumReq_EqualsZero':
                Pg.EnumReq.AssertEquals(0);
            'EnumReq_EqualsBlank':
                Pg.EnumReq.AssertEquals('');
            'EnumReq_EqualsNext':
                Pg.EnumReq.AssertEquals(N + 1);
            'EnumReq_EqualsOne':
                Pg.EnumReq.AssertEquals('One');
        end;
    end;

    [Test]
    procedure Card_OptField_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', -100), 'reads');
    end;

    [Test]
    procedure Card_OptField_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptField', -1), 'reads');
    end;

    [Test]
    procedure Card_OptField_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptField', 0), 'reads');
    end;

    [Test]
    procedure Card_OptField_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptField', 1), 'reads');
    end;

    [Test]
    procedure Card_OptField_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptField', 2), 'reads');
    end;

    [Test]
    procedure Card_OptField_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptField', 3), 'reads');
    end;

    [Test]
    procedure Card_OptField_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptField', 4), 'reads');
    end;

    [Test]
    procedure Card_OptField_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 5), 'reads');
    end;

    [Test]
    procedure Card_OptField_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 6), 'reads');
    end;

    [Test]
    procedure Card_OptField_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 7), 'reads');
    end;

    [Test]
    procedure Card_OptField_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 737), 'reads');
    end;

    [Test]
    procedure Card_OptField_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 999), 'reads');
    end;

    [Test]
    procedure Card_OptField_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptField_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptField', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', -100), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptFieldCap', -1), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Nil|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptFieldCap', 0), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('Uno|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptFieldCap', 1), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Due|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptFieldCap', 2), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptFieldCap', 3), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Quattro|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptFieldCap', 4), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 5), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 6), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 7), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 737), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 999), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptFieldCap_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFieldCap', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', -100), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCtlLong', -1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptCtlLong', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('B|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptCtlLong', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('C|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptCtlLong', 2), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCtlLong', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('E|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptCtlLong', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 6), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 7), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 737), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 999), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptCtlLong_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlLong', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', -100), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCtlShort', -1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptCtlShort', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('B|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptCtlShort', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 2), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 6), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 7), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 737), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 999), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptCtlShort_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlShort', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptVar_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', -100), 'reads');
    end;

    [Test]
    procedure Card_OptVar_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptVar', -1), 'reads');
    end;

    [Test]
    procedure Card_OptVar_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptVar', 0), 'reads');
    end;

    [Test]
    procedure Card_OptVar_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptVar', 1), 'reads');
    end;

    [Test]
    procedure Card_OptVar_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptVar', 2), 'reads');
    end;

    [Test]
    procedure Card_OptVar_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptVar', 3), 'reads');
    end;

    [Test]
    procedure Card_OptVar_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptVar', 4), 'reads');
    end;

    [Test]
    procedure Card_OptVar_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 5), 'reads');
    end;

    [Test]
    procedure Card_OptVar_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 6), 'reads');
    end;

    [Test]
    procedure Card_OptVar_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 7), 'reads');
    end;

    [Test]
    procedure Card_OptVar_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 737), 'reads');
    end;

    [Test]
    procedure Card_OptVar_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 999), 'reads');
    end;

    [Test]
    procedure Card_OptVar_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptVar_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVar', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', -100), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptVarCap', -1), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptVarCap', 0), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('B|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptVarCap', 1), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('C|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptVarCap', 2), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptVarCap', 3), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('E|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptVarCap', 4), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 5), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 6), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 7), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 737), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 999), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptVarCap_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptVarCap', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptCall_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', -100), 'reads');
    end;

    [Test]
    procedure Card_OptCall_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCall', -1), 'reads');
    end;

    [Test]
    procedure Card_OptCall_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptCall', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCall_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptCall', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCall_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptCall', 2), 'reads');
    end;

    [Test]
    procedure Card_OptCall_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCall', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCall_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptCall', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCall_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCall_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 6), 'reads');
    end;

    [Test]
    procedure Card_OptCall_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 7), 'reads');
    end;

    [Test]
    procedure Card_OptCall_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 737), 'reads');
    end;

    [Test]
    procedure Card_OptCall_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 999), 'reads');
    end;

    [Test]
    procedure Card_OptCall_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptCall_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCall', 7304851), 'reads');
    end;

    [Test]
    procedure Card_EnumField_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumField', -100), 'reads');
    end;

    [Test]
    procedure Card_EnumField_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumField', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumField_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'EnumField', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumField_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'EnumField', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumField_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'EnumField', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumField_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumField', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumField_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumField', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumField_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####', ReadCard(Pg, 'EnumField', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumField_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumField', 6), 'reads');
    end;

    [Test]
    procedure Card_EnumField_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumField', 7), 'reads');
    end;

    [Test]
    procedure Card_EnumField_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('Many|I:737|N:737|B:!ArgumentDestination: NavBoolean.|D:0001-01-03|T:00:00:00.736|=#####', ReadCard(Pg, 'EnumField', 737), 'reads');
    end;

    [Test]
    procedure Card_EnumField_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumField', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumField_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('Thousand|I:1000|N:1000|B:!ArgumentDestination: NavBoolean.|D:C0001-05-14|T:00:00:00.999|=#####', ReadCard(Pg, 'EnumField', 1000), 'reads');
    end;

    [Test]
    procedure Card_EnumField_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumField', 7304851), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumFixed', -100), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumFixed', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'EnumFixed', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'EnumFixed', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'EnumFixed', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumFixed', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumFixed', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####', ReadCard(Pg, 'EnumFixed', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumFixed', 6), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumFixed', 7), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('Many|I:737|N:737|B:!ArgumentDestination: NavBoolean.|D:0001-01-03|T:00:00:00.736|=#####', ReadCard(Pg, 'EnumFixed', 737), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumFixed', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('Thousand|I:1000|N:1000|B:!ArgumentDestination: NavBoolean.|D:C0001-05-14|T:00:00:00.999|=#####', ReadCard(Pg, 'EnumFixed', 1000), 'reads');
    end;

    [Test]
    procedure Card_EnumFixed_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumFixed', 7304851), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumVar', -100), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumVar', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'EnumVar', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'EnumVar', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'EnumVar', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumVar', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumVar', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####', ReadCard(Pg, 'EnumVar', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumVar', 6), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumVar', 7), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('Many|I:737|N:737|B:!ArgumentDestination: NavBoolean.|D:0001-01-03|T:00:00:00.736|=#####', ReadCard(Pg, 'EnumVar', 737), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumVar', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('Thousand|I:1000|N:1000|B:!ArgumentDestination: NavBoolean.|D:C0001-05-14|T:00:00:00.999|=#####', ReadCard(Pg, 'EnumVar', 1000), 'reads');
    end;

    [Test]
    procedure Card_EnumVar_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumVar', 7304851), 'reads');
    end;

    [Test]
    procedure Card_OptExt_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', -100), 'reads');
    end;

    [Test]
    procedure Card_OptExt_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptExt', -1), 'reads');
    end;

    [Test]
    procedure Card_OptExt_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptExt', 0), 'reads');
    end;

    [Test]
    procedure Card_OptExt_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptExt', 1), 'reads');
    end;

    [Test]
    procedure Card_OptExt_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptExt', 2), 'reads');
    end;

    [Test]
    procedure Card_OptExt_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptExt', 3), 'reads');
    end;

    [Test]
    procedure Card_OptExt_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptExt', 4), 'reads');
    end;

    [Test]
    procedure Card_OptExt_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 5), 'reads');
    end;

    [Test]
    procedure Card_OptExt_6_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 6), 'reads');
    end;

    [Test]
    procedure Card_OptExt_7_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 7), 'reads');
    end;

    [Test]
    procedure Card_OptExt_737_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 737), 'reads');
    end;

    [Test]
    procedure Card_OptExt_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 999), 'reads');
    end;

    [Test]
    procedure Card_OptExt_1000_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 1000), 'reads');
    end;

    [Test]
    procedure Card_OptExt_7304851_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptExt', 7304851), 'reads');
    end;

    [Test]
    procedure List_OptField_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', -100), 'reads');
    end;

    [Test]
    procedure List_OptField_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadList(Pg, 'OptField', -1), 'reads');
    end;

    [Test]
    procedure List_OptField_0_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadList(Pg, 'OptField', 0), 'reads');
    end;

    [Test]
    procedure List_OptField_1_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadList(Pg, 'OptField', 1), 'reads');
    end;

    [Test]
    procedure List_OptField_2_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadList(Pg, 'OptField', 2), 'reads');
    end;

    [Test]
    procedure List_OptField_3_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadList(Pg, 'OptField', 3), 'reads');
    end;

    [Test]
    procedure List_OptField_4_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadList(Pg, 'OptField', 4), 'reads');
    end;

    [Test]
    procedure List_OptField_5_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 5), 'reads');
    end;

    [Test]
    procedure List_OptField_6_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 6), 'reads');
    end;

    [Test]
    procedure List_OptField_7_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 7), 'reads');
    end;

    [Test]
    procedure List_OptField_737_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('737|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 737), 'reads');
    end;

    [Test]
    procedure List_OptField_999_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 999), 'reads');
    end;

    [Test]
    procedure List_OptField_1000_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('1000|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 1000), 'reads');
    end;

    [Test]
    procedure List_OptField_7304851_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'OptField', 7304851), 'reads');
    end;

    [Test]
    procedure List_EnumField_Minus100_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(-100);
        Pg.OpenView();
        Assert.AreEqual('-100|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'EnumField', -100), 'reads');
    end;

    [Test]
    procedure List_EnumField_Minus1_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####', ReadList(Pg, 'EnumField', -1), 'reads');
    end;

    [Test]
    procedure List_EnumField_0_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadList(Pg, 'EnumField', 0), 'reads');
    end;

    [Test]
    procedure List_EnumField_1_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadList(Pg, 'EnumField', 1), 'reads');
    end;

    [Test]
    procedure List_EnumField_2_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadList(Pg, 'EnumField', 2), 'reads');
    end;

    [Test]
    procedure List_EnumField_3_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'EnumField', 3), 'reads');
    end;

    [Test]
    procedure List_EnumField_4_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==####', ReadList(Pg, 'EnumField', 4), 'reads');
    end;

    [Test]
    procedure List_EnumField_5_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####', ReadList(Pg, 'EnumField', 5), 'reads');
    end;

    [Test]
    procedure List_EnumField_6_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(6);
        Pg.OpenView();
        Assert.AreEqual('6|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'EnumField', 6), 'reads');
    end;

    [Test]
    procedure List_EnumField_7_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(7);
        Pg.OpenView();
        Assert.AreEqual('7|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'EnumField', 7), 'reads');
    end;

    [Test]
    procedure List_EnumField_737_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(737);
        Pg.OpenView();
        Assert.AreEqual('Many|I:737|N:737|B:!ArgumentDestination: NavBoolean.|D:0001-01-03|T:00:00:00.736|=#####', ReadList(Pg, 'EnumField', 737), 'reads');
    end;

    [Test]
    procedure List_EnumField_999_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####', ReadList(Pg, 'EnumField', 999), 'reads');
    end;

    [Test]
    procedure List_EnumField_1000_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Assert.AreEqual('Thousand|I:1000|N:1000|B:!ArgumentDestination: NavBoolean.|D:C0001-05-14|T:00:00:00.999|=#####', ReadList(Pg, 'EnumField', 1000), 'reads');
    end;

    [Test]
    procedure List_EnumField_7304851_Reads()
    var
        Pg: TestPage "TP Option Member List";
    begin
        Initialize();
        Store(7304851);
        Pg.OpenView();
        Assert.AreEqual('7304851|I:0|N:0|B:false|D:|T:|==##=#', ReadList(Pg, 'EnumField', 7304851), 'reads');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_Minus100_Reads()
    begin
        Initialize();
        RunRequest(-100, '-100|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_Minus1_Reads()
    begin
        Initialize();
        RunRequest(-1, '-1|I:0|N:0|B:false|D:|T:|==####');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_0_Reads()
    begin
        Initialize();
        RunRequest(0, 'Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_1_Reads()
    begin
        Initialize();
        RunRequest(1, 'One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_2_Reads()
    begin
        Initialize();
        RunRequest(2, 'Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_3_Reads()
    begin
        Initialize();
        RunRequest(3, '3|I:0|N:0|B:false|D:|T:|==####');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_4_Reads()
    begin
        Initialize();
        RunRequest(4, 'Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_5_Reads()
    begin
        Initialize();
        RunRequest(5, '5|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_6_Reads()
    begin
        Initialize();
        RunRequest(6, '6|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_7_Reads()
    begin
        Initialize();
        RunRequest(7, '7|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_737_Reads()
    begin
        Initialize();
        RunRequest(737, '737|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_999_Reads()
    begin
        Initialize();
        RunRequest(999, '999|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_1000_Reads()
    begin
        Initialize();
        RunRequest(1000, '1000|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('OptReqHandler')]
    procedure Request_OptReq_7304851_Reads()
    begin
        Initialize();
        RunRequest(7304851, '7304851|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_Minus100_Reads()
    begin
        Initialize();
        RunRequest(-100, '-100|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_Minus1_Reads()
    begin
        Initialize();
        RunRequest(-1, '-1|I:0|N:0|B:false|D:|T:|==####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_0_Reads()
    begin
        Initialize();
        RunRequest(0, 'Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_1_Reads()
    begin
        Initialize();
        RunRequest(1, 'One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_2_Reads()
    begin
        Initialize();
        RunRequest(2, 'Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_3_Reads()
    begin
        Initialize();
        RunRequest(3, '3|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_4_Reads()
    begin
        Initialize();
        RunRequest(4, '4|I:0|N:0|B:false|D:|T:|==####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_5_Reads()
    begin
        Initialize();
        RunRequest(5, 'Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_6_Reads()
    begin
        Initialize();
        RunRequest(6, '6|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_7_Reads()
    begin
        Initialize();
        RunRequest(7, '7|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_737_Reads()
    begin
        Initialize();
        RunRequest(737, 'Many|I:737|N:737|B:!ArgumentDestination: NavBoolean.|D:0001-01-03|T:00:00:00.736|=#####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_999_Reads()
    begin
        Initialize();
        RunRequest(999, '999|I:0|N:0|B:false|D:|T:|==####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_1000_Reads()
    begin
        Initialize();
        RunRequest(1000, 'Thousand|I:1000|N:1000|B:!ArgumentDestination: NavBoolean.|D:C0001-05-14|T:00:00:00.999|=#####');
    end;

    [Test]
    [HandlerFunctions('EnumReqHandler')]
    procedure Request_EnumReq_7304851_Reads()
    begin
        Initialize();
        RunRequest(7304851, '7304851|I:0|N:0|B:false|D:|T:|==##=#');
    end;

    [Test]
    procedure Card_OptSpace_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual(' |I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_OptSpace_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_OptSpace_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####', ReadCard(Pg, 'OptSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_OptSpace_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('  |I:3|N:3|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.002|=#####', ReadCard(Pg, 'OptSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_OptSpace_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptSpace', 4), 'reads');
    end;

    [Test]
    procedure Card_OptSpace_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual(' |I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptCapSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('Uno|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptCapSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCapSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('  |I:3|N:3|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.002|=#####', ReadCard(Pg, 'OptCapSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Quattro|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptCapSpace', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCapSpace_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCapSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptCtlSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual(' |I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptCtlSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptCtlSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('E|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptCtlSpace', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCtlSpace_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptCtlSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual(' |I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=#=#', ReadCard(Pg, 'EnumSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual(' |I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#=###', ReadCard(Pg, 'EnumSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_2_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'EnumSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('Drei|I:3|N:3|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.002|=#####', ReadCard(Pg, 'EnumSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Quattro|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'EnumSpace', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumSpace_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'EnumCtlCap', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('B|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'EnumCtlCap', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumCtlCap', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumCtlCap', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumCtlCap', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumCtlCap_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'EnumCtlCap', 999), 'reads');
    end;

    [Test]
    procedure Card_OptHide_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#===#', ReadCard(Pg, 'OptHide', 0), 'reads');
    end;

    [Test]
    procedure Card_OptHide_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#===#', ReadCard(Pg, 'OptHide', 1), 'reads');
    end;

    [Test]
    procedure Card_OptHide_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#', ReadCard(Pg, 'OptHide', 3), 'reads');
    end;

    [Test]
    procedure Card_OptHide_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#===#', ReadCard(Pg, 'OptHide', 4), 'reads');
    end;

    [Test]
    procedure Card_OptHide_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#', ReadCard(Pg, 'OptHide', 5), 'reads');
    end;

    [Test]
    procedure Card_OptHide_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#', ReadCard(Pg, 'OptHide', 999), 'reads');
    end;

    [Test]
    procedure Card_OptZero_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#==##', ReadCard(Pg, 'OptZero', 0), 'reads');
    end;

    [Test]
    procedure Card_OptZero_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptZero', 1), 'reads');
    end;

    [Test]
    procedure Card_OptZero_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZero', 3), 'reads');
    end;

    [Test]
    procedure Card_OptZero_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptZero', 4), 'reads');
    end;

    [Test]
    procedure Card_OptZero_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZero', 5), 'reads');
    end;

    [Test]
    procedure Card_OptZero_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZero', 999), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#==##', ReadCard(Pg, 'OptZeroCap', 0), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('B|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####', ReadCard(Pg, 'OptZeroCap', 1), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZeroCap', 3), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZeroCap', 4), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZeroCap', 5), 'reads');
    end;

    [Test]
    procedure Card_OptZeroCap_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'OptZeroCap', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#==##', ReadCard(Pg, 'EnumZero', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'EnumZero', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'EnumZero', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'EnumZero', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####', ReadCard(Pg, 'EnumZero', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumZero_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==##', ReadCard(Pg, 'EnumZero', 999), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptFlow', 0), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptFlow', 1), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptFlow', 3), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptFlow', 4), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFlow', 5), 'reads');
    end;

    [Test]
    procedure Card_OptFlow_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptFlow', 999), 'reads');
    end;

    [Test]
    procedure Card_OptClass_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###', ReadCard(Pg, 'OptClass', 0), 'reads');
    end;

    [Test]
    procedure Card_OptClass_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####=', ReadCard(Pg, 'OptClass', 1), 'reads');
    end;

    [Test]
    procedure Card_OptClass_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==####', ReadCard(Pg, 'OptClass', 3), 'reads');
    end;

    [Test]
    procedure Card_OptClass_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('Four|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|=#####', ReadCard(Pg, 'OptClass', 4), 'reads');
    end;

    [Test]
    procedure Card_OptClass_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptClass', 5), 'reads');
    end;

    [Test]
    procedure Card_OptClass_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#', ReadCard(Pg, 'OptClass', 999), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('1|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCtlNone_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#', ReadCard(Pg, 'OptCtlNone', 999), 'reads');
    end;

    [Test]
    procedure Card_OptCue_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|===###', ReadCard(Pg, 'OptCue', 0), 'reads');
    end;

    [Test]
    procedure Card_OptCue_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('1|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|==####', ReadCard(Pg, 'OptCue', 1), 'reads');
    end;

    [Test]
    procedure Card_OptCue_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:3|N:3|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.002|==####', ReadCard(Pg, 'OptCue', 3), 'reads');
    end;

    [Test]
    procedure Card_OptCue_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|==####', ReadCard(Pg, 'OptCue', 4), 'reads');
    end;

    [Test]
    procedure Card_OptCue_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|==####', ReadCard(Pg, 'OptCue', 5), 'reads');
    end;

    [Test]
    procedure Card_OptCue_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:999|N:999|B:!ArgumentDestination: NavBoolean.|D:0001-05-14|T:00:00:00.998|==####', ReadCard(Pg, 'OptCue', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_0_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|===###', ReadCard(Pg, 'EnumCue', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_1_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('1|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|==####', ReadCard(Pg, 'EnumCue', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_3_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:3|N:3|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.002|==####', ReadCard(Pg, 'EnumCue', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_4_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(4);
        Pg.OpenView();
        Assert.AreEqual('4|I:4|N:4|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.003|==####', ReadCard(Pg, 'EnumCue', 4), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_5_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|==####', ReadCard(Pg, 'EnumCue', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumCue_999_Reads()
    var
        Pg: TestPage "TP Option Member Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:999|N:999|B:!ArgumentDestination: NavBoolean.|D:0001-05-14|T:00:00:00.998|==####', ReadCard(Pg, 'EnumCue', 999), 'reads');
    end;
}
