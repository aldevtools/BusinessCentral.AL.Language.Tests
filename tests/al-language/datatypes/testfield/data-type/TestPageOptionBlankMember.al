// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-assertequals-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageOptionBlankMemberPages.al; BC versions: 27.5+
//
// Area: what the reads and AssertEquals of a control answer for an Option whose first or middle member has no name, with and without a caption for
// it in the OptionCaption of the field or the control, for BlankZero on the control and on the field, for a procedure that gives an
// Enum, a field of another record variable on a card and a request page, and for the same controls on a card without a row. Every control reads
// Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime and AssertEquals of the number, its text, 0, a blank text, the next number, a caption, the
// same option or enum value and the next one.
// Skipped: SetValue, and AsDateTime (see TestPageOptionWithoutMember.al).
// Result: a member without a name never has a caption, whatever caption the field or the control gives it, and a procedure or a field of
// another record answers as the field itself does, by its member names up to BC 28. AssertEquals takes an option or enum value by its number.
// A card, a list, a document, a list plus and their parts without a row read blank, and there every number without a caption equals the
// blank; a worksheet, an editable list and a new record show the 0 of the new line. With BlankZero only 0 equals the blank of a stored
// number without a caption.
codeunit 87887 "TP Option Blank Member"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Number: Integer;
        Answer: Text;

    local procedure Initialize()
    var
        Row: Record "TP Option Blank Row";
    begin
        Row.DeleteAll();
        Answer := '';
    end;

    local procedure Store(NewNumber: Integer)
    var
        Row: Record "TP Option Blank Row";
    begin
        Row."No." := 'R1';
        Row.First := NewNumber;
        Row.FirstCap := NewNumber;
        Row.FirstSpace := NewNumber;
        Row.MidCap := NewNumber;
        Row.ZeroCap := NewNumber;
        Row.FieldZero := NewNumber;
        Row.EnumBlank := NewNumber;
        Row.EnumGap := NewNumber;
        Row.Insert();
    end;

    local procedure RunRequest(NewNumber: Integer; Expected: Text)
    var
        Rep: Report "TP Option Blank Report";
    begin
        Number := NewNumber;
        Rep.SetNumber(NewNumber);
        Commit(); // a request page does not open inside a write transaction
        Rep.RunModal();
        Assert.AreEqual(Expected, Answer, 'reads');
    end;

    [RequestPageHandler]
    procedure FirstReqHandler(var Request: TestRequestPage "TP Option Blank Report")
    begin
        Answer := ReadRequest(Request, 'FirstReq', Number);
        Request.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CapReqHandler(var Request: TestRequestPage "TP Option Blank Report")
    begin
        Answer := ReadRequest(Request, 'CapReq', Number);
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

    local procedure ReadCard(var Pg: TestPage "TP Option Blank Card"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellCard(Pg, Control + '_Value', N);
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
        Result += CellCard(Pg, Control + '_EqualsCaption', N);
        Result += CellCard(Pg, Control + '_EqualsSame', N);
        Result += CellCard(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellCard(var Pg: TestPage "TP Option Blank Card"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellCard(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellCard(var Pg: TestPage "TP Option Blank Card"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
            'FirstCap_Value':
                Got := Pg.FirstCap.Value();
            'FirstCap_AsInteger':
                Got := Format(Pg.FirstCap.AsInteger(), 0, 9);
            'FirstCap_AsDecimal':
                Got := Format(Pg.FirstCap.AsDecimal(), 0, 9);
            'FirstCap_AsBoolean':
                Got := Format(Pg.FirstCap.AsBoolean(), 0, 9);
            'FirstCap_AsDate':
                Got := DateText(Pg.FirstCap.AsDate());
            'FirstCap_AsTime':
                Got := Format(Pg.FirstCap.AsTime(), 0, 9);
            'FirstCap_EqualsNumber':
                Pg.FirstCap.AssertEquals(N);
            'FirstCap_EqualsNumberText':
                Pg.FirstCap.AssertEquals(Format(N, 0, 9));
            'FirstCap_EqualsZero':
                Pg.FirstCap.AssertEquals(0);
            'FirstCap_EqualsBlank':
                Pg.FirstCap.AssertEquals('');
            'FirstCap_EqualsNext':
                Pg.FirstCap.AssertEquals(N + 1);
            'FirstCap_EqualsCaption':
                Pg.FirstCap.AssertEquals('None');
            'FirstCap_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstCap.AssertEquals(Opt);
                end;
            'FirstCap_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstCap.AssertEquals(Opt);
                end;
            'FirstSpace_Value':
                Got := Pg.FirstSpace.Value();
            'FirstSpace_AsInteger':
                Got := Format(Pg.FirstSpace.AsInteger(), 0, 9);
            'FirstSpace_AsDecimal':
                Got := Format(Pg.FirstSpace.AsDecimal(), 0, 9);
            'FirstSpace_AsBoolean':
                Got := Format(Pg.FirstSpace.AsBoolean(), 0, 9);
            'FirstSpace_AsDate':
                Got := DateText(Pg.FirstSpace.AsDate());
            'FirstSpace_AsTime':
                Got := Format(Pg.FirstSpace.AsTime(), 0, 9);
            'FirstSpace_EqualsNumber':
                Pg.FirstSpace.AssertEquals(N);
            'FirstSpace_EqualsNumberText':
                Pg.FirstSpace.AssertEquals(Format(N, 0, 9));
            'FirstSpace_EqualsZero':
                Pg.FirstSpace.AssertEquals(0);
            'FirstSpace_EqualsBlank':
                Pg.FirstSpace.AssertEquals('');
            'FirstSpace_EqualsNext':
                Pg.FirstSpace.AssertEquals(N + 1);
            'FirstSpace_EqualsCaption':
                Pg.FirstSpace.AssertEquals(' ');
            'FirstSpace_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstSpace.AssertEquals(Opt);
                end;
            'FirstSpace_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstSpace.AssertEquals(Opt);
                end;
            'MidCap_Value':
                Got := Pg.MidCap.Value();
            'MidCap_AsInteger':
                Got := Format(Pg.MidCap.AsInteger(), 0, 9);
            'MidCap_AsDecimal':
                Got := Format(Pg.MidCap.AsDecimal(), 0, 9);
            'MidCap_AsBoolean':
                Got := Format(Pg.MidCap.AsBoolean(), 0, 9);
            'MidCap_AsDate':
                Got := DateText(Pg.MidCap.AsDate());
            'MidCap_AsTime':
                Got := Format(Pg.MidCap.AsTime(), 0, 9);
            'MidCap_EqualsNumber':
                Pg.MidCap.AssertEquals(N);
            'MidCap_EqualsNumberText':
                Pg.MidCap.AssertEquals(Format(N, 0, 9));
            'MidCap_EqualsZero':
                Pg.MidCap.AssertEquals(0);
            'MidCap_EqualsBlank':
                Pg.MidCap.AssertEquals('');
            'MidCap_EqualsNext':
                Pg.MidCap.AssertEquals(N + 1);
            'MidCap_EqualsCaption':
                Pg.MidCap.AssertEquals('Mid');
            'MidCap_EqualsSame':
                begin
                    Opt := N;
                    Pg.MidCap.AssertEquals(Opt);
                end;
            'MidCap_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.MidCap.AssertEquals(Opt);
                end;
            'ZeroCap_Value':
                Got := Pg.ZeroCap.Value();
            'ZeroCap_AsInteger':
                Got := Format(Pg.ZeroCap.AsInteger(), 0, 9);
            'ZeroCap_AsDecimal':
                Got := Format(Pg.ZeroCap.AsDecimal(), 0, 9);
            'ZeroCap_AsBoolean':
                Got := Format(Pg.ZeroCap.AsBoolean(), 0, 9);
            'ZeroCap_AsDate':
                Got := DateText(Pg.ZeroCap.AsDate());
            'ZeroCap_AsTime':
                Got := Format(Pg.ZeroCap.AsTime(), 0, 9);
            'ZeroCap_EqualsNumber':
                Pg.ZeroCap.AssertEquals(N);
            'ZeroCap_EqualsNumberText':
                Pg.ZeroCap.AssertEquals(Format(N, 0, 9));
            'ZeroCap_EqualsZero':
                Pg.ZeroCap.AssertEquals(0);
            'ZeroCap_EqualsBlank':
                Pg.ZeroCap.AssertEquals('');
            'ZeroCap_EqualsNext':
                Pg.ZeroCap.AssertEquals(N + 1);
            'ZeroCap_EqualsCaption':
                Pg.ZeroCap.AssertEquals('Zero');
            'ZeroCap_EqualsSame':
                begin
                    Opt := N;
                    Pg.ZeroCap.AssertEquals(Opt);
                end;
            'ZeroCap_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.ZeroCap.AssertEquals(Opt);
                end;
            'FirstCtl_Value':
                Got := Pg.FirstCtl.Value();
            'FirstCtl_AsInteger':
                Got := Format(Pg.FirstCtl.AsInteger(), 0, 9);
            'FirstCtl_AsDecimal':
                Got := Format(Pg.FirstCtl.AsDecimal(), 0, 9);
            'FirstCtl_AsBoolean':
                Got := Format(Pg.FirstCtl.AsBoolean(), 0, 9);
            'FirstCtl_AsDate':
                Got := DateText(Pg.FirstCtl.AsDate());
            'FirstCtl_AsTime':
                Got := Format(Pg.FirstCtl.AsTime(), 0, 9);
            'FirstCtl_EqualsNumber':
                Pg.FirstCtl.AssertEquals(N);
            'FirstCtl_EqualsNumberText':
                Pg.FirstCtl.AssertEquals(Format(N, 0, 9));
            'FirstCtl_EqualsZero':
                Pg.FirstCtl.AssertEquals(0);
            'FirstCtl_EqualsBlank':
                Pg.FirstCtl.AssertEquals('');
            'FirstCtl_EqualsNext':
                Pg.FirstCtl.AssertEquals(N + 1);
            'FirstCtl_EqualsCaption':
                Pg.FirstCtl.AssertEquals('None');
            'FirstCtl_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstCtl.AssertEquals(Opt);
                end;
            'FirstCtl_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstCtl.AssertEquals(Opt);
                end;
            'FirstCtlSpace_Value':
                Got := Pg.FirstCtlSpace.Value();
            'FirstCtlSpace_AsInteger':
                Got := Format(Pg.FirstCtlSpace.AsInteger(), 0, 9);
            'FirstCtlSpace_AsDecimal':
                Got := Format(Pg.FirstCtlSpace.AsDecimal(), 0, 9);
            'FirstCtlSpace_AsBoolean':
                Got := Format(Pg.FirstCtlSpace.AsBoolean(), 0, 9);
            'FirstCtlSpace_AsDate':
                Got := DateText(Pg.FirstCtlSpace.AsDate());
            'FirstCtlSpace_AsTime':
                Got := Format(Pg.FirstCtlSpace.AsTime(), 0, 9);
            'FirstCtlSpace_EqualsNumber':
                Pg.FirstCtlSpace.AssertEquals(N);
            'FirstCtlSpace_EqualsNumberText':
                Pg.FirstCtlSpace.AssertEquals(Format(N, 0, 9));
            'FirstCtlSpace_EqualsZero':
                Pg.FirstCtlSpace.AssertEquals(0);
            'FirstCtlSpace_EqualsBlank':
                Pg.FirstCtlSpace.AssertEquals('');
            'FirstCtlSpace_EqualsNext':
                Pg.FirstCtlSpace.AssertEquals(N + 1);
            'FirstCtlSpace_EqualsCaption':
                Pg.FirstCtlSpace.AssertEquals(' ');
            'FirstCtlSpace_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstCtlSpace.AssertEquals(Opt);
                end;
            'FirstCtlSpace_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstCtlSpace.AssertEquals(Opt);
                end;
            'MidCtl_Value':
                Got := Pg.MidCtl.Value();
            'MidCtl_AsInteger':
                Got := Format(Pg.MidCtl.AsInteger(), 0, 9);
            'MidCtl_AsDecimal':
                Got := Format(Pg.MidCtl.AsDecimal(), 0, 9);
            'MidCtl_AsBoolean':
                Got := Format(Pg.MidCtl.AsBoolean(), 0, 9);
            'MidCtl_AsDate':
                Got := DateText(Pg.MidCtl.AsDate());
            'MidCtl_AsTime':
                Got := Format(Pg.MidCtl.AsTime(), 0, 9);
            'MidCtl_EqualsNumber':
                Pg.MidCtl.AssertEquals(N);
            'MidCtl_EqualsNumberText':
                Pg.MidCtl.AssertEquals(Format(N, 0, 9));
            'MidCtl_EqualsZero':
                Pg.MidCtl.AssertEquals(0);
            'MidCtl_EqualsBlank':
                Pg.MidCtl.AssertEquals('');
            'MidCtl_EqualsNext':
                Pg.MidCtl.AssertEquals(N + 1);
            'MidCtl_EqualsCaption':
                Pg.MidCtl.AssertEquals('Ctl');
            'MidCtl_EqualsSame':
                begin
                    Opt := N;
                    Pg.MidCtl.AssertEquals(Opt);
                end;
            'MidCtl_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.MidCtl.AssertEquals(Opt);
                end;
            'FirstZero_Value':
                Got := Pg.FirstZero.Value();
            'FirstZero_AsInteger':
                Got := Format(Pg.FirstZero.AsInteger(), 0, 9);
            'FirstZero_AsDecimal':
                Got := Format(Pg.FirstZero.AsDecimal(), 0, 9);
            'FirstZero_AsBoolean':
                Got := Format(Pg.FirstZero.AsBoolean(), 0, 9);
            'FirstZero_AsDate':
                Got := DateText(Pg.FirstZero.AsDate());
            'FirstZero_AsTime':
                Got := Format(Pg.FirstZero.AsTime(), 0, 9);
            'FirstZero_EqualsNumber':
                Pg.FirstZero.AssertEquals(N);
            'FirstZero_EqualsNumberText':
                Pg.FirstZero.AssertEquals(Format(N, 0, 9));
            'FirstZero_EqualsZero':
                Pg.FirstZero.AssertEquals(0);
            'FirstZero_EqualsBlank':
                Pg.FirstZero.AssertEquals('');
            'FirstZero_EqualsNext':
                Pg.FirstZero.AssertEquals(N + 1);
            'FirstZero_EqualsCaption':
                Pg.FirstZero.AssertEquals('A');
            'FirstZero_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstZero.AssertEquals(Opt);
                end;
            'FirstZero_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstZero.AssertEquals(Opt);
                end;
            'FieldZero_Value':
                Got := Pg.FieldZero.Value();
            'FieldZero_AsInteger':
                Got := Format(Pg.FieldZero.AsInteger(), 0, 9);
            'FieldZero_AsDecimal':
                Got := Format(Pg.FieldZero.AsDecimal(), 0, 9);
            'FieldZero_AsBoolean':
                Got := Format(Pg.FieldZero.AsBoolean(), 0, 9);
            'FieldZero_AsDate':
                Got := DateText(Pg.FieldZero.AsDate());
            'FieldZero_AsTime':
                Got := Format(Pg.FieldZero.AsTime(), 0, 9);
            'FieldZero_EqualsNumber':
                Pg.FieldZero.AssertEquals(N);
            'FieldZero_EqualsNumberText':
                Pg.FieldZero.AssertEquals(Format(N, 0, 9));
            'FieldZero_EqualsZero':
                Pg.FieldZero.AssertEquals(0);
            'FieldZero_EqualsBlank':
                Pg.FieldZero.AssertEquals('');
            'FieldZero_EqualsNext':
                Pg.FieldZero.AssertEquals(N + 1);
            'FieldZero_EqualsCaption':
                Pg.FieldZero.AssertEquals('A');
            'FieldZero_EqualsSame':
                begin
                    Opt := N;
                    Pg.FieldZero.AssertEquals(Opt);
                end;
            'FieldZero_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FieldZero.AssertEquals(Opt);
                end;
            'FirstVar_Value':
                Got := Pg.FirstVar.Value();
            'FirstVar_AsInteger':
                Got := Format(Pg.FirstVar.AsInteger(), 0, 9);
            'FirstVar_AsDecimal':
                Got := Format(Pg.FirstVar.AsDecimal(), 0, 9);
            'FirstVar_AsBoolean':
                Got := Format(Pg.FirstVar.AsBoolean(), 0, 9);
            'FirstVar_AsDate':
                Got := DateText(Pg.FirstVar.AsDate());
            'FirstVar_AsTime':
                Got := Format(Pg.FirstVar.AsTime(), 0, 9);
            'FirstVar_EqualsNumber':
                Pg.FirstVar.AssertEquals(N);
            'FirstVar_EqualsNumberText':
                Pg.FirstVar.AssertEquals(Format(N, 0, 9));
            'FirstVar_EqualsZero':
                Pg.FirstVar.AssertEquals(0);
            'FirstVar_EqualsBlank':
                Pg.FirstVar.AssertEquals('');
            'FirstVar_EqualsNext':
                Pg.FirstVar.AssertEquals(N + 1);
            'FirstVar_EqualsCaption':
                Pg.FirstVar.AssertEquals('A');
            'FirstVar_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstVar.AssertEquals(Opt);
                end;
            'FirstVar_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstVar.AssertEquals(Opt);
                end;
            'EnumCall_Value':
                Got := Pg.EnumCall.Value();
            'EnumCall_AsInteger':
                Got := Format(Pg.EnumCall.AsInteger(), 0, 9);
            'EnumCall_AsDecimal':
                Got := Format(Pg.EnumCall.AsDecimal(), 0, 9);
            'EnumCall_AsBoolean':
                Got := Format(Pg.EnumCall.AsBoolean(), 0, 9);
            'EnumCall_AsDate':
                Got := DateText(Pg.EnumCall.AsDate());
            'EnumCall_AsTime':
                Got := Format(Pg.EnumCall.AsTime(), 0, 9);
            'EnumCall_EqualsNumber':
                Pg.EnumCall.AssertEquals(N);
            'EnumCall_EqualsNumberText':
                Pg.EnumCall.AssertEquals(Format(N, 0, 9));
            'EnumCall_EqualsZero':
                Pg.EnumCall.AssertEquals(0);
            'EnumCall_EqualsBlank':
                Pg.EnumCall.AssertEquals('');
            'EnumCall_EqualsNext':
                Pg.EnumCall.AssertEquals(N + 1);
            'EnumCall_EqualsCaption':
                Pg.EnumCall.AssertEquals('Zero');
            'EnumCall_EqualsSame':
                begin
                    EnumGap := N;
                    Pg.EnumCall.AssertEquals(EnumGap);
                end;
            'EnumCall_EqualsOther':
                begin
                    EnumGap := N + 1;
                    Pg.EnumCall.AssertEquals(EnumGap);
                end;
            'EnumBlankCall_Value':
                Got := Pg.EnumBlankCall.Value();
            'EnumBlankCall_AsInteger':
                Got := Format(Pg.EnumBlankCall.AsInteger(), 0, 9);
            'EnumBlankCall_AsDecimal':
                Got := Format(Pg.EnumBlankCall.AsDecimal(), 0, 9);
            'EnumBlankCall_AsBoolean':
                Got := Format(Pg.EnumBlankCall.AsBoolean(), 0, 9);
            'EnumBlankCall_AsDate':
                Got := DateText(Pg.EnumBlankCall.AsDate());
            'EnumBlankCall_AsTime':
                Got := Format(Pg.EnumBlankCall.AsTime(), 0, 9);
            'EnumBlankCall_EqualsNumber':
                Pg.EnumBlankCall.AssertEquals(N);
            'EnumBlankCall_EqualsNumberText':
                Pg.EnumBlankCall.AssertEquals(Format(N, 0, 9));
            'EnumBlankCall_EqualsZero':
                Pg.EnumBlankCall.AssertEquals(0);
            'EnumBlankCall_EqualsBlank':
                Pg.EnumBlankCall.AssertEquals('');
            'EnumBlankCall_EqualsNext':
                Pg.EnumBlankCall.AssertEquals(N + 1);
            'EnumBlankCall_EqualsCaption':
                Pg.EnumBlankCall.AssertEquals('One');
            'EnumBlankCall_EqualsSame':
                begin
                    EnumNone := N;
                    Pg.EnumBlankCall.AssertEquals(EnumNone);
                end;
            'EnumBlankCall_EqualsOther':
                begin
                    EnumNone := N + 1;
                    Pg.EnumBlankCall.AssertEquals(EnumNone);
                end;
            'EnumBlank_Value':
                Got := Pg.EnumBlank.Value();
            'EnumBlank_AsInteger':
                Got := Format(Pg.EnumBlank.AsInteger(), 0, 9);
            'EnumBlank_AsDecimal':
                Got := Format(Pg.EnumBlank.AsDecimal(), 0, 9);
            'EnumBlank_AsBoolean':
                Got := Format(Pg.EnumBlank.AsBoolean(), 0, 9);
            'EnumBlank_AsDate':
                Got := DateText(Pg.EnumBlank.AsDate());
            'EnumBlank_AsTime':
                Got := Format(Pg.EnumBlank.AsTime(), 0, 9);
            'EnumBlank_EqualsNumber':
                Pg.EnumBlank.AssertEquals(N);
            'EnumBlank_EqualsNumberText':
                Pg.EnumBlank.AssertEquals(Format(N, 0, 9));
            'EnumBlank_EqualsZero':
                Pg.EnumBlank.AssertEquals(0);
            'EnumBlank_EqualsBlank':
                Pg.EnumBlank.AssertEquals('');
            'EnumBlank_EqualsNext':
                Pg.EnumBlank.AssertEquals(N + 1);
            'EnumBlank_EqualsCaption':
                Pg.EnumBlank.AssertEquals('One');
            'EnumBlank_EqualsSame':
                begin
                    EnumNone := N;
                    Pg.EnumBlank.AssertEquals(EnumNone);
                end;
            'EnumBlank_EqualsOther':
                begin
                    EnumNone := N + 1;
                    Pg.EnumBlank.AssertEquals(EnumNone);
                end;
            'OtherOpt_Value':
                Got := Pg.OtherOpt.Value();
            'OtherOpt_AsInteger':
                Got := Format(Pg.OtherOpt.AsInteger(), 0, 9);
            'OtherOpt_AsDecimal':
                Got := Format(Pg.OtherOpt.AsDecimal(), 0, 9);
            'OtherOpt_AsBoolean':
                Got := Format(Pg.OtherOpt.AsBoolean(), 0, 9);
            'OtherOpt_AsDate':
                Got := DateText(Pg.OtherOpt.AsDate());
            'OtherOpt_AsTime':
                Got := Format(Pg.OtherOpt.AsTime(), 0, 9);
            'OtherOpt_EqualsNumber':
                Pg.OtherOpt.AssertEquals(N);
            'OtherOpt_EqualsNumberText':
                Pg.OtherOpt.AssertEquals(Format(N, 0, 9));
            'OtherOpt_EqualsZero':
                Pg.OtherOpt.AssertEquals(0);
            'OtherOpt_EqualsBlank':
                Pg.OtherOpt.AssertEquals('');
            'OtherOpt_EqualsNext':
                Pg.OtherOpt.AssertEquals(N + 1);
            'OtherOpt_EqualsCaption':
                Pg.OtherOpt.AssertEquals('A');
            'OtherOpt_EqualsSame':
                begin
                    Opt := N;
                    Pg.OtherOpt.AssertEquals(Opt);
                end;
            'OtherOpt_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.OtherOpt.AssertEquals(Opt);
                end;
            'OtherCap_Value':
                Got := Pg.OtherCap.Value();
            'OtherCap_AsInteger':
                Got := Format(Pg.OtherCap.AsInteger(), 0, 9);
            'OtherCap_AsDecimal':
                Got := Format(Pg.OtherCap.AsDecimal(), 0, 9);
            'OtherCap_AsBoolean':
                Got := Format(Pg.OtherCap.AsBoolean(), 0, 9);
            'OtherCap_AsDate':
                Got := DateText(Pg.OtherCap.AsDate());
            'OtherCap_AsTime':
                Got := Format(Pg.OtherCap.AsTime(), 0, 9);
            'OtherCap_EqualsNumber':
                Pg.OtherCap.AssertEquals(N);
            'OtherCap_EqualsNumberText':
                Pg.OtherCap.AssertEquals(Format(N, 0, 9));
            'OtherCap_EqualsZero':
                Pg.OtherCap.AssertEquals(0);
            'OtherCap_EqualsBlank':
                Pg.OtherCap.AssertEquals('');
            'OtherCap_EqualsNext':
                Pg.OtherCap.AssertEquals(N + 1);
            'OtherCap_EqualsCaption':
                Pg.OtherCap.AssertEquals('Zero');
            'OtherCap_EqualsSame':
                begin
                    Opt := N;
                    Pg.OtherCap.AssertEquals(Opt);
                end;
            'OtherCap_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.OtherCap.AssertEquals(Opt);
                end;
            'OtherEnum_Value':
                Got := Pg.OtherEnum.Value();
            'OtherEnum_AsInteger':
                Got := Format(Pg.OtherEnum.AsInteger(), 0, 9);
            'OtherEnum_AsDecimal':
                Got := Format(Pg.OtherEnum.AsDecimal(), 0, 9);
            'OtherEnum_AsBoolean':
                Got := Format(Pg.OtherEnum.AsBoolean(), 0, 9);
            'OtherEnum_AsDate':
                Got := DateText(Pg.OtherEnum.AsDate());
            'OtherEnum_AsTime':
                Got := Format(Pg.OtherEnum.AsTime(), 0, 9);
            'OtherEnum_EqualsNumber':
                Pg.OtherEnum.AssertEquals(N);
            'OtherEnum_EqualsNumberText':
                Pg.OtherEnum.AssertEquals(Format(N, 0, 9));
            'OtherEnum_EqualsZero':
                Pg.OtherEnum.AssertEquals(0);
            'OtherEnum_EqualsBlank':
                Pg.OtherEnum.AssertEquals('');
            'OtherEnum_EqualsNext':
                Pg.OtherEnum.AssertEquals(N + 1);
            'OtherEnum_EqualsCaption':
                Pg.OtherEnum.AssertEquals('Zero');
            'OtherEnum_EqualsSame':
                begin
                    EnumGap := N;
                    Pg.OtherEnum.AssertEquals(EnumGap);
                end;
            'OtherEnum_EqualsOther':
                begin
                    EnumGap := N + 1;
                    Pg.OtherEnum.AssertEquals(EnumGap);
                end;
        end;
    end;

    local procedure ReadRequest(var Pg: TestRequestPage "TP Option Blank Report"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellRequest(Pg, Control + '_Value', N);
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
        Result += CellRequest(Pg, Control + '_EqualsCaption', N);
        Result += CellRequest(Pg, Control + '_EqualsSame', N);
        Result += CellRequest(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellRequest(var Pg: TestRequestPage "TP Option Blank Report"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellRequest(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellRequest(var Pg: TestRequestPage "TP Option Blank Report"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'FirstReq_Value':
                Got := Pg.FirstReq.Value();
            'FirstReq_AsInteger':
                Got := Format(Pg.FirstReq.AsInteger(), 0, 9);
            'FirstReq_AsDecimal':
                Got := Format(Pg.FirstReq.AsDecimal(), 0, 9);
            'FirstReq_AsBoolean':
                Got := Format(Pg.FirstReq.AsBoolean(), 0, 9);
            'FirstReq_AsDate':
                Got := DateText(Pg.FirstReq.AsDate());
            'FirstReq_AsTime':
                Got := Format(Pg.FirstReq.AsTime(), 0, 9);
            'FirstReq_EqualsNumber':
                Pg.FirstReq.AssertEquals(N);
            'FirstReq_EqualsNumberText':
                Pg.FirstReq.AssertEquals(Format(N, 0, 9));
            'FirstReq_EqualsZero':
                Pg.FirstReq.AssertEquals(0);
            'FirstReq_EqualsBlank':
                Pg.FirstReq.AssertEquals('');
            'FirstReq_EqualsNext':
                Pg.FirstReq.AssertEquals(N + 1);
            'FirstReq_EqualsCaption':
                Pg.FirstReq.AssertEquals('A');
            'FirstReq_EqualsSame':
                begin
                    Opt := N;
                    Pg.FirstReq.AssertEquals(Opt);
                end;
            'FirstReq_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.FirstReq.AssertEquals(Opt);
                end;
            'CapReq_Value':
                Got := Pg.CapReq.Value();
            'CapReq_AsInteger':
                Got := Format(Pg.CapReq.AsInteger(), 0, 9);
            'CapReq_AsDecimal':
                Got := Format(Pg.CapReq.AsDecimal(), 0, 9);
            'CapReq_AsBoolean':
                Got := Format(Pg.CapReq.AsBoolean(), 0, 9);
            'CapReq_AsDate':
                Got := DateText(Pg.CapReq.AsDate());
            'CapReq_AsTime':
                Got := Format(Pg.CapReq.AsTime(), 0, 9);
            'CapReq_EqualsNumber':
                Pg.CapReq.AssertEquals(N);
            'CapReq_EqualsNumberText':
                Pg.CapReq.AssertEquals(Format(N, 0, 9));
            'CapReq_EqualsZero':
                Pg.CapReq.AssertEquals(0);
            'CapReq_EqualsBlank':
                Pg.CapReq.AssertEquals('');
            'CapReq_EqualsNext':
                Pg.CapReq.AssertEquals(N + 1);
            'CapReq_EqualsCaption':
                Pg.CapReq.AssertEquals('Zero');
            'CapReq_EqualsSame':
                begin
                    Opt := N;
                    Pg.CapReq.AssertEquals(Opt);
                end;
            'CapReq_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.CapReq.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadDoc(var Pg: TestPage "TP Option Blank Doc"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellDoc(Pg, Control + '_Value', N);
        Result += '|I:' + CellDoc(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellDoc(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellDoc(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellDoc(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellDoc(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellDoc(Pg, Control + '_EqualsNumber', N);
        Result += CellDoc(Pg, Control + '_EqualsNumberText', N);
        Result += CellDoc(Pg, Control + '_EqualsZero', N);
        Result += CellDoc(Pg, Control + '_EqualsBlank', N);
        Result += CellDoc(Pg, Control + '_EqualsNext', N);
        Result += CellDoc(Pg, Control + '_EqualsCaption', N);
        Result += CellDoc(Pg, Control + '_EqualsSame', N);
        Result += CellDoc(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellDoc(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellDoc(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellDoc(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadPlus(var Pg: TestPage "TP Option Blank Plus"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellPlus(Pg, Control + '_Value', N);
        Result += '|I:' + CellPlus(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellPlus(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellPlus(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellPlus(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellPlus(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellPlus(Pg, Control + '_EqualsNumber', N);
        Result += CellPlus(Pg, Control + '_EqualsNumberText', N);
        Result += CellPlus(Pg, Control + '_EqualsZero', N);
        Result += CellPlus(Pg, Control + '_EqualsBlank', N);
        Result += CellPlus(Pg, Control + '_EqualsNext', N);
        Result += CellPlus(Pg, Control + '_EqualsCaption', N);
        Result += CellPlus(Pg, Control + '_EqualsSame', N);
        Result += CellPlus(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellPlus(var Pg: TestPage "TP Option Blank Plus"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellPlus(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellPlus(var Pg: TestPage "TP Option Blank Plus"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadSheet(var Pg: TestPage "TP Option Blank Sheet"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellSheet(Pg, Control + '_Value', N);
        Result += '|I:' + CellSheet(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellSheet(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellSheet(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellSheet(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellSheet(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellSheet(Pg, Control + '_EqualsNumber', N);
        Result += CellSheet(Pg, Control + '_EqualsNumberText', N);
        Result += CellSheet(Pg, Control + '_EqualsZero', N);
        Result += CellSheet(Pg, Control + '_EqualsBlank', N);
        Result += CellSheet(Pg, Control + '_EqualsNext', N);
        Result += CellSheet(Pg, Control + '_EqualsCaption', N);
        Result += CellSheet(Pg, Control + '_EqualsSame', N);
        Result += CellSheet(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellSheet(var Pg: TestPage "TP Option Blank Sheet"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellSheet(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellSheet(var Pg: TestPage "TP Option Blank Sheet"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadLst(var Pg: TestPage "TP Option Blank Lst"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellLst(Pg, Control + '_Value', N);
        Result += '|I:' + CellLst(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellLst(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellLst(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellLst(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellLst(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellLst(Pg, Control + '_EqualsNumber', N);
        Result += CellLst(Pg, Control + '_EqualsNumberText', N);
        Result += CellLst(Pg, Control + '_EqualsZero', N);
        Result += CellLst(Pg, Control + '_EqualsBlank', N);
        Result += CellLst(Pg, Control + '_EqualsNext', N);
        Result += CellLst(Pg, Control + '_EqualsCaption', N);
        Result += CellLst(Pg, Control + '_EqualsSame', N);
        Result += CellLst(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellLst(var Pg: TestPage "TP Option Blank Lst"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellLst(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellLst(var Pg: TestPage "TP Option Blank Lst"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadLines(var Pg: TestPage "TP Option Blank Doc"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellLines(Pg, Control + '_Value', N);
        Result += '|I:' + CellLines(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellLines(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellLines(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellLines(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellLines(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellLines(Pg, Control + '_EqualsNumber', N);
        Result += CellLines(Pg, Control + '_EqualsNumberText', N);
        Result += CellLines(Pg, Control + '_EqualsZero', N);
        Result += CellLines(Pg, Control + '_EqualsBlank', N);
        Result += CellLines(Pg, Control + '_EqualsNext', N);
        Result += CellLines(Pg, Control + '_EqualsCaption', N);
        Result += CellLines(Pg, Control + '_EqualsSame', N);
        Result += CellLines(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellLines(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellLines(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellLines(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.Lines.First.Value();
            'First_AsInteger':
                Got := Format(Pg.Lines.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.Lines.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.Lines.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.Lines.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.Lines.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.Lines.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.Lines.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.Lines.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.Lines.First.AssertEquals('');
            'First_EqualsNext':
                Pg.Lines.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.Lines.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.Lines.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.Lines.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadBox(var Pg: TestPage "TP Option Blank Doc"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellBox(Pg, Control + '_Value', N);
        Result += '|I:' + CellBox(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellBox(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellBox(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellBox(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellBox(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellBox(Pg, Control + '_EqualsNumber', N);
        Result += CellBox(Pg, Control + '_EqualsNumberText', N);
        Result += CellBox(Pg, Control + '_EqualsZero', N);
        Result += CellBox(Pg, Control + '_EqualsBlank', N);
        Result += CellBox(Pg, Control + '_EqualsNext', N);
        Result += CellBox(Pg, Control + '_EqualsCaption', N);
        Result += CellBox(Pg, Control + '_EqualsSame', N);
        Result += CellBox(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellBox(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellBox(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellBox(var Pg: TestPage "TP Option Blank Doc"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.Box.First.Value();
            'First_AsInteger':
                Got := Format(Pg.Box.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.Box.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.Box.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.Box.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.Box.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.Box.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.Box.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.Box.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.Box.First.AssertEquals('');
            'First_EqualsNext':
                Pg.Box.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.Box.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.Box.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.Box.First.AssertEquals(Opt);
                end;
        end;
    end;

    local procedure ReadBare(var Pg: TestPage "TP Option Blank Bare"; Control: Text; N: Integer) Result: Text
    begin
        Result += CellBare(Pg, Control + '_Value', N);
        Result += '|I:' + CellBare(Pg, Control + '_AsInteger', N);
        Result += '|N:' + CellBare(Pg, Control + '_AsDecimal', N);
        Result += '|B:' + CellBare(Pg, Control + '_AsBoolean', N);
        Result += '|D:' + CellBare(Pg, Control + '_AsDate', N);
        Result += '|T:' + CellBare(Pg, Control + '_AsTime', N);
        Result += '|';
        Result += CellBare(Pg, Control + '_EqualsNumber', N);
        Result += CellBare(Pg, Control + '_EqualsNumberText', N);
        Result += CellBare(Pg, Control + '_EqualsZero', N);
        Result += CellBare(Pg, Control + '_EqualsBlank', N);
        Result += CellBare(Pg, Control + '_EqualsNext', N);
        Result += CellBare(Pg, Control + '_EqualsCaption', N);
        Result += CellBare(Pg, Control + '_EqualsSame', N);
        Result += CellBare(Pg, Control + '_EqualsOther', N);
    end;

    local procedure CellBare(var Pg: TestPage "TP Option Blank Bare"; Cell: Text; N: Integer) Got: Text
    begin
        if not TryCellBare(Pg, Cell, N, Got) then
            if Cell.Contains('_Equals') then
                Got := '#'
            else
                Got := Failed();
    end;

    [TryFunction]
    local procedure TryCellBare(var Pg: TestPage "TP Option Blank Bare"; Cell: Text; N: Integer; var Got: Text)
    var
        Opt: Option ,A,B;
        EnumGap: Enum "TP Option Gap";
        EnumNone: Enum "TP Option None First";
    begin
        Got := '=';
        case Cell of
            'First_Value':
                Got := Pg.First.Value();
            'First_AsInteger':
                Got := Format(Pg.First.AsInteger(), 0, 9);
            'First_AsDecimal':
                Got := Format(Pg.First.AsDecimal(), 0, 9);
            'First_AsBoolean':
                Got := Format(Pg.First.AsBoolean(), 0, 9);
            'First_AsDate':
                Got := DateText(Pg.First.AsDate());
            'First_AsTime':
                Got := Format(Pg.First.AsTime(), 0, 9);
            'First_EqualsNumber':
                Pg.First.AssertEquals(N);
            'First_EqualsNumberText':
                Pg.First.AssertEquals(Format(N, 0, 9));
            'First_EqualsZero':
                Pg.First.AssertEquals(0);
            'First_EqualsBlank':
                Pg.First.AssertEquals('');
            'First_EqualsNext':
                Pg.First.AssertEquals(N + 1);
            'First_EqualsCaption':
                Pg.First.AssertEquals('A');
            'First_EqualsSame':
                begin
                    Opt := N;
                    Pg.First.AssertEquals(Opt);
                end;
            'First_EqualsOther':
                begin
                    Opt := N + 1;
                    Pg.First.AssertEquals(Opt);
                end;
        end;
    end;

    [Test]
    procedure NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstCap', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstCap', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCap_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstCap', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstSpace_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstSpace', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstSpace_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstSpace', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstSpace_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstSpace', 99), 'reads');
    end;

    [Test]
    procedure NoRow_MidCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###==##=', ReadCard(Pg, 'MidCap', 0), 'reads');
    end;

    [Test]
    procedure NoRow_MidCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##=##=#', ReadCard(Pg, 'MidCap', 1), 'reads');
    end;

    [Test]
    procedure NoRow_MidCap_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##==#==', ReadCard(Pg, 'MidCap', 99), 'reads');
    end;

    [Test]
    procedure NoRow_ZeroCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'ZeroCap', 0), 'reads');
    end;

    [Test]
    procedure NoRow_ZeroCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'ZeroCap', 1), 'reads');
    end;

    [Test]
    procedure NoRow_ZeroCap_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'ZeroCap', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtl_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstCtl', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtl_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstCtl', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtl_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstCtl', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtlSpace_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstCtlSpace', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtlSpace_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstCtlSpace', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstCtlSpace_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstCtlSpace', 99), 'reads');
    end;

    [Test]
    procedure NoRow_MidCtl_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###==##=', ReadCard(Pg, 'MidCtl', 0), 'reads');
    end;

    [Test]
    procedure NoRow_MidCtl_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##=##=#', ReadCard(Pg, 'MidCtl', 1), 'reads');
    end;

    [Test]
    procedure NoRow_MidCtl_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##==#==', ReadCard(Pg, 'MidCtl', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstZero_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstZero', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstZero_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstZero', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstZero_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstZero', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FieldZero_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FieldZero', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FieldZero_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FieldZero', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FieldZero_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FieldZero', 99), 'reads');
    end;

    [Test]
    procedure NoRow_FirstVar_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstVar', 0), 'reads');
    end;

    [Test]
    procedure NoRow_FirstVar_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstVar', 1), 'reads');
    end;

    [Test]
    procedure NoRow_FirstVar_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'FirstVar', 99), 'reads');
    end;

    [Test]
    procedure NoRow_EnumCall_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'EnumCall', 0), 'reads');
    end;

    [Test]
    procedure NoRow_EnumCall_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'EnumCall', 1), 'reads');
    end;

    [Test]
    procedure NoRow_EnumCall_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##==#==', ReadCard(Pg, 'EnumCall', 99), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlankCall_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'EnumBlankCall', 0), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlankCall_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##===##=', ReadCard(Pg, 'EnumBlankCall', 1), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlankCall_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'EnumBlankCall', 99), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlank_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'EnumBlank', 0), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlank_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##===##=', ReadCard(Pg, 'EnumBlank', 1), 'reads');
    end;

    [Test]
    procedure NoRow_EnumBlank_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'EnumBlank', 99), 'reads');
    end;

    [Test]
    procedure NoRow_OtherOpt_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'OtherOpt', 0), 'reads');
    end;

    [Test]
    procedure NoRow_OtherOpt_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'OtherOpt', 1), 'reads');
    end;

    [Test]
    procedure NoRow_OtherOpt_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'OtherOpt', 99), 'reads');
    end;

#if not BC29PLUS // BC 29 shows the OptionCaption of the field of another record
    [Test]
    procedure NoRow_OtherCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'OtherCap', 0), 'reads');
    end;

    [Test]
    procedure NoRow_OtherCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'OtherCap', 1), 'reads');
    end;

    [Test]
    procedure NoRow_OtherCap_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##==#==', ReadCard(Pg, 'OtherCap', 99), 'reads');
    end;
#endif

    [Test]
    procedure NoRow_OtherEnum_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'OtherEnum', 0), 'reads');
    end;

    [Test]
    procedure NoRow_OtherEnum_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|###=####', ReadCard(Pg, 'OtherEnum', 1), 'reads');
    end;

    [Test]
    procedure NoRow_OtherEnum_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=##==#==', ReadCard(Pg, 'OtherEnum', 99), 'reads');
    end;

    [Test]
    procedure Card_First_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'First', -1), 'reads');
    end;

    [Test]
    procedure Card_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Card_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Card_First_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'First', 2), 'reads');
    end;

    [Test]
    procedure Card_First_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'First', 3), 'reads');
    end;

    [Test]
    procedure Card_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Card_First_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'First', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCap', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'FirstCap', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'FirstCap', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstCap', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCap', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCap', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstCap_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCap', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstSpace', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'FirstSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'FirstSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstSpace_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstSpace', 999), 'reads');
    end;

    [Test]
    procedure Card_MidCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'MidCap', -1), 'reads');
    end;

    [Test]
    procedure Card_MidCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('A|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###=#', ReadCard(Pg, 'MidCap', 0), 'reads');
    end;

    [Test]
    procedure Card_MidCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'MidCap', 1), 'reads');
    end;

    [Test]
    procedure Card_MidCap_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'MidCap', 2), 'reads');
    end;

    [Test]
    procedure Card_MidCap_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCap', 3), 'reads');
    end;

    [Test]
    procedure Card_MidCap_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCap', 5), 'reads');
    end;

    [Test]
    procedure Card_MidCap_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCap', 999), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'ZeroCap', -1), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'ZeroCap', 0), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'ZeroCap', 1), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'ZeroCap', 2), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'ZeroCap', 3), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'ZeroCap', 5), 'reads');
    end;

    [Test]
    procedure Card_ZeroCap_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'ZeroCap', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtl', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'FirstCtl', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('X|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'FirstCtl', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Y|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstCtl', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtl', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtl', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstCtl_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtl', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtlSpace', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'FirstCtlSpace', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('X|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'FirstCtlSpace', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Y|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstCtlSpace', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtlSpace', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtlSpace', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstCtlSpace_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstCtlSpace', 999), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'MidCtl', -1), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('X|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=###=#', ReadCard(Pg, 'MidCtl', 0), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'MidCtl', 1), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Y|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'MidCtl', 2), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCtl', 3), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCtl', 5), 'reads');
    end;

    [Test]
    procedure Card_MidCtl_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'MidCtl', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##===##=', ReadCard(Pg, 'FirstZero', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'FirstZero', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'FirstZero', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstZero', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstZero', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstZero', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstZero_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FirstZero', 999), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##===##=', ReadCard(Pg, 'FieldZero', -1), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#==##=#', ReadCard(Pg, 'FieldZero', 0), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'FieldZero', 1), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FieldZero', 2), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FieldZero', 3), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FieldZero', 5), 'reads');
    end;

    [Test]
    procedure Card_FieldZero_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'FieldZero', 999), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstVar', -1), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'FirstVar', 0), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'FirstVar', 1), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'FirstVar', 2), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstVar', 3), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstVar', 5), 'reads');
    end;

    [Test]
    procedure Card_FirstVar_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'FirstVar', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'EnumCall', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=##==#', ReadCard(Pg, 'EnumCall', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'EnumCall', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'EnumCall', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'EnumCall', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####=#', ReadCard(Pg, 'EnumCall', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumCall_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'EnumCall', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlankCall', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'EnumBlankCall', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'EnumBlankCall', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlankCall', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlankCall', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlankCall', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumBlankCall_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlankCall', 999), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlank', -1), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'EnumBlank', 0), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'EnumBlank', 1), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('2|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlank', 2), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlank', 3), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlank', 5), 'reads');
    end;

    [Test]
    procedure Card_EnumBlank_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'EnumBlank', 999), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'OtherOpt', -1), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'OtherOpt', 0), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'OtherOpt', 1), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'OtherOpt', 2), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'OtherOpt', 3), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'OtherOpt', 5), 'reads');
    end;

    [Test]
    procedure Card_OtherOpt_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'OtherOpt', 999), 'reads');
    end;

#if not BC29PLUS // BC 29 shows the OptionCaption of the field of another record
    [Test]
    procedure Card_OtherCap_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'OtherCap', -1), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=##==#', ReadCard(Pg, 'OtherCap', 0), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'OtherCap', 1), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'OtherCap', 2), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'OtherCap', 3), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'OtherCap', 5), 'reads');
    end;

    [Test]
    procedure Card_OtherCap_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'OtherCap', 999), 'reads');
    end;
#endif

    [Test]
    procedure Card_OtherEnum_Minus1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(-1);
        Pg.OpenView();
        Assert.AreEqual('-1|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'OtherEnum', -1), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=##==#', ReadCard(Pg, 'OtherEnum', 0), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('One|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#', ReadCard(Pg, 'OtherEnum', 1), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_2_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(2);
        Pg.OpenView();
        Assert.AreEqual('Two|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#', ReadCard(Pg, 'OtherEnum', 2), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_3_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(3);
        Pg.OpenView();
        Assert.AreEqual('3|I:0|N:0|B:false|D:|T:|==##=#==', ReadCard(Pg, 'OtherEnum', 3), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('Five|I:5|N:5|B:!ArgumentDestination: NavBoolean.|D:!DateInvalid|T:00:00:00.004|=#####=#', ReadCard(Pg, 'OtherEnum', 5), 'reads');
    end;

    [Test]
    procedure Card_OtherEnum_999_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(999);
        Pg.OpenView();
        Assert.AreEqual('999|I:0|N:0|B:false|D:|T:|==####=#', ReadCard(Pg, 'OtherEnum', 999), 'reads');
    end;

    [Test]
    procedure Doc_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadDoc(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Doc_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadDoc(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Doc_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadDoc(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Doc_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadDoc(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Doc_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadDoc(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Doc_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadDoc(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Plus_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadPlus(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Plus_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadPlus(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Plus_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadPlus(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Plus_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadPlus(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Plus_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadPlus(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Plus_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Plus";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadPlus(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Sheet_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadSheet(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Sheet_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadSheet(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Sheet_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadSheet(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Sheet_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadSheet(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Sheet_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|##=#####', ReadSheet(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Sheet_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|=#=#=#==', ReadSheet(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Lst_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadLst(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lst_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadLst(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lst_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadLst(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Lst_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadLst(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lst_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadLst(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lst_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadLst(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Lines_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadLines(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lines_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadLines(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lines_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadLines(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Lines_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadLines(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lines_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadLines(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lines_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadLines(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Box_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadBox(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Box_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadBox(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Box_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadBox(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Box_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadBox(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Box_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadBox(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Box_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Doc";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadBox(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Bare_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Bare";
    begin
        Initialize();
        Store(0);
        Pg.OpenView();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadBare(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Bare_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Bare";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadBare(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Bare_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Bare";
    begin
        Initialize();
        Store(5);
        Pg.OpenView();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadBare(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(0);
        Pg.OpenEdit();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenEdit();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadCard(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Store(5);
        Pg.OpenEdit();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadCard(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#==##=#', ReadCard(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|##==####', ReadCard(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Card_OpenEdit_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('|I:0|N:0|B:false|D:|T:|=#===#==', ReadCard(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Card_OpenNew_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadCard(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Card_OpenNew_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|##=#####', ReadCard(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Card_OpenNew_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|=#=#=#==', ReadCard(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(0);
        Pg.OpenEdit();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadLst(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(1);
        Pg.OpenEdit();
        Assert.AreEqual('A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#', ReadLst(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_First_5_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Store(5);
        Pg.OpenEdit();
        Assert.AreEqual('5|I:0|N:0|B:false|D:|T:|===#=#==', ReadLst(Pg, 'First', 5), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadLst(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|##=#####', ReadLst(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lst_OpenEdit_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|=#=#=#==', ReadLst(Pg, 'First', 99), 'reads');
    end;

    [Test]
    procedure Lst_OpenNew_NoRow_First_0_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|===###=#', ReadLst(Pg, 'First', 0), 'reads');
    end;

    [Test]
    procedure Lst_OpenNew_NoRow_First_1_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|##=#####', ReadLst(Pg, 'First', 1), 'reads');
    end;

    [Test]
    procedure Lst_OpenNew_NoRow_First_99_Reads()
    var
        Pg: TestPage "TP Option Blank Lst";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual('0|I:0|N:0|B:false|D:|T:|=#=#=#==', ReadLst(Pg, 'First', 99), 'reads');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_Minus1_Reads()
    begin
        Initialize();
        RunRequest(-1, '-1|I:0|N:0|B:false|D:|T:|===#=#==');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_0_Reads()
    begin
        Initialize();
        RunRequest(0, '0|I:0|N:0|B:false|D:|T:|===###=#');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_1_Reads()
    begin
        Initialize();
        RunRequest(1, 'A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=####==#');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_2_Reads()
    begin
        Initialize();
        RunRequest(2, 'B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_3_Reads()
    begin
        Initialize();
        RunRequest(3, '3|I:0|N:0|B:false|D:|T:|===#=#==');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_5_Reads()
    begin
        Initialize();
        RunRequest(5, '5|I:0|N:0|B:false|D:|T:|===#=#==');
    end;

    [Test]
    [HandlerFunctions('FirstReqHandler')]
    procedure Request_FirstReq_999_Reads()
    begin
        Initialize();
        RunRequest(999, '999|I:0|N:0|B:false|D:|T:|===#=#==');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_Minus1_Reads()
    begin
        Initialize();
        RunRequest(-1, '-1|I:0|N:0|B:false|D:|T:|==####=#');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_0_Reads()
    begin
        Initialize();
        RunRequest(0, 'Zero|I:0|N:0|B:!ArgumentDestination: NavBoolean.|D:|T:|=#=##==#');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_1_Reads()
    begin
        Initialize();
        RunRequest(1, 'A|I:1|N:1|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00|=#####=#');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_2_Reads()
    begin
        Initialize();
        RunRequest(2, 'B|I:2|N:2|B:!ArgumentDestination: NavBoolean.|D:0001-01-02|T:00:00:00.001|=#####=#');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_3_Reads()
    begin
        Initialize();
        RunRequest(3, '3|I:0|N:0|B:false|D:|T:|==##=#==');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_5_Reads()
    begin
        Initialize();
        RunRequest(5, '5|I:0|N:0|B:false|D:|T:|==##=#==');
    end;

    [Test]
    [HandlerFunctions('CapReqHandler')]
    procedure Request_CapReq_999_Reads()
    begin
        Initialize();
        RunRequest(999, '999|I:0|N:0|B:false|D:|T:|==##=#==');
    end;
}
