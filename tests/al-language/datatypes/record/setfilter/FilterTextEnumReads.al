// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getview-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below and in FilterTextEnumCaption.al
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: the quoted form is the same in GetFilters, GetView, CopyFilter, FieldRef and FilterPageBuilder.
// GetView(false) holds the ordinal. CopyFilter to a Text field is refused. A TestPage filter set with the quoted text reads back empty.
// BC versions: 27, 28, 29

page 96439 "PKF Rows"
{
    PageType = List;
    SourceTable = "PKF Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(OptC; Rec.OptC) { ApplicationArea = All; }
                field(OptN; Rec.OptN) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 96493 "PKF GetFilter Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Read_EnumParen_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(1);
        Row.SetRange(Kind, Row.Kind::Paren);
        AssertKind(Row, '''Paren (x)''', 1);
    end;

    [Test]
    procedure Read_EnumPipe_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(5);
        Row.SetRange(Kind, Row.Kind::Pipe);
        AssertKind(Row, '''A|B''', 5);
    end;

    [Test]
    procedure Read_OptionCaptionParen_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(1);
        Row.SetRange(OptC, Row.OptC::M1);
        AssertOptC(Row, '''Paren (x)''', 1);
    end;

    [Test]
    procedure Read_OptionCaptionPipe_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(2);
        Row.SetRange(OptC, Row.OptC::M2);
        AssertOptC(Row, '''A|B''', 2);
    end;

    [Test]
    procedure Read_OptionMemberParen_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(1);
        Row.SetRange(OptN, Row.OptN::"Paren (x)");
        AssertOptN(Row, '''Paren (x)''', 1);
    end;

    [Test]
    procedure Read_OptionMemberPipe_QuotedEverywhere()
    var
        Row: Record "PKF Row";
    begin
        Fill(3);
        Row.SetRange(OptN, Row.OptN::"A|B");
        AssertOptN(Row, '''A|B''', 3);
    end;

    local procedure Fill(No: Integer)
    var
        Row: Record "PKF Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := No;
        Row.Kind := Enum::"PKF Kind".FromInteger(No);
        Row.OptC := No;
        Row.OptN := No;
        Row.Insert();
    end;

    local procedure AssertKind(var Row: Record "PKF Row"; Expected: Text; Ordinal: Integer)
    var
        Other: Record "PKF Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Fpb: FilterPageBuilder;
        TP: TestPage "PKF Rows";
    begin
        AssertViews(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'Kind', 2, Expected, Ordinal);
        Other.SetView(Row.GetView(true));
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(Kind), 'after SetView');
        Other.Reset();
        Row.CopyFilter(Kind, Other.Kind);
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(Kind), 'after CopyFilter');
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(Kind));
        Assert.AreEqual(Expected, FldRef.GetFilter(), 'FieldRef.GetFilter');
        Fpb.AddRecord('R', Row);
        Assert.AreEqual('VERSION(1) SORTING(No.) WHERE(Kind=FILTER(' + Expected + '))', Fpb.GetView('R'), 'FilterPageBuilder');
        TP.OpenView();
        TP.Filter.SetFilter(Kind, Row.GetFilter(Kind));
        Assert.AreEqual('', TP.Filter.GetFilter(Kind), 'TestPage filter');
        TP.Close();
        Other.Reset();
        asserterror Row.CopyFilter(Kind, Other.Txt);
        AssertTextFieldRefused();
    end;

    local procedure AssertOptC(var Row: Record "PKF Row"; Expected: Text; Ordinal: Integer)
    var
        Other: Record "PKF Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Fpb: FilterPageBuilder;
        TP: TestPage "PKF Rows";
    begin
        AssertViews(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'OptC', 3, Expected, Ordinal);
        Other.SetView(Row.GetView(true));
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(OptC), 'after SetView');
        Other.Reset();
        Row.CopyFilter(OptC, Other.OptC);
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(OptC), 'after CopyFilter');
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(OptC));
        Assert.AreEqual(Expected, FldRef.GetFilter(), 'FieldRef.GetFilter');
        Fpb.AddRecord('R', Row);
        Assert.AreEqual('VERSION(1) SORTING(No.) WHERE(OptC=FILTER(' + Expected + '))', Fpb.GetView('R'), 'FilterPageBuilder');
        TP.OpenView();
        TP.Filter.SetFilter(OptC, Row.GetFilter(OptC));
        Assert.AreEqual('', TP.Filter.GetFilter(OptC), 'TestPage filter');
        TP.Close();
        Other.Reset();
        asserterror Row.CopyFilter(OptC, Other.Txt);
        AssertTextFieldRefused();
    end;

    local procedure AssertOptN(var Row: Record "PKF Row"; Expected: Text; Ordinal: Integer)
    var
        Other: Record "PKF Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Fpb: FilterPageBuilder;
        TP: TestPage "PKF Rows";
    begin
        AssertViews(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'OptN', 4, Expected, Ordinal);
        Other.SetView(Row.GetView(true));
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(OptN), 'after SetView');
        Other.Reset();
        Row.CopyFilter(OptN, Other.OptN);
        Assert.AreEqual('1 ' + Expected, Format(Other.Count()) + ' ' + Other.GetFilter(OptN), 'after CopyFilter');
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(OptN));
        Assert.AreEqual(Expected, FldRef.GetFilter(), 'FieldRef.GetFilter');
        Fpb.AddRecord('R', Row);
        Assert.AreEqual('VERSION(1) SORTING(No.) WHERE(OptN=FILTER(' + Expected + '))', Fpb.GetView('R'), 'FilterPageBuilder');
        TP.OpenView();
        TP.Filter.SetFilter(OptN, Row.GetFilter(OptN));
        Assert.AreEqual('', TP.Filter.GetFilter(OptN), 'TestPage filter');
        TP.Close();
        Other.Reset();
        asserterror Row.CopyFilter(OptN, Other.Txt);
        AssertTextFieldRefused();
    end;

    local procedure AssertViews(Filters: Text; ViewNames: Text; ViewNumbers: Text; FieldName: Text; FieldNumber: Integer; Expected: Text; Ordinal: Integer)
    begin
        Assert.AreEqual(FieldName + ': ' + Expected, Filters, 'GetFilters');
        Assert.AreEqual('VERSION(1) SORTING(No.) WHERE(' + FieldName + '=FILTER(' + Expected + '))', ViewNames, 'GetView(true)');
        Assert.AreEqual(
            'VERSION(1) SORTING(Field1) WHERE(Field' + Format(FieldNumber) + '=1(' + Format(Ordinal) + '))', ViewNumbers, 'GetView(false)');
    end;

    local procedure AssertTextFieldRefused()
    begin
        Assert.ExpectedError('The type of the constant must be compatible with that of the Txt field, and the length of the constant must not exceed the length of the field.');
    end;
}
