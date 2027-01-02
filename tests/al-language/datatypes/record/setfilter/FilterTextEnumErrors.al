// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findfirst-method
// Scope: in-scope
// Fixtures used: Assert (60021); enum "PKF Kind" in FilterTextEnumCaption.al; own table below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: RecordRef reads, the Find errors and the GetRangeMax/GetRangeMin errors show an Enum or Option filter in the same quoted form as GetFilter.
// Those errors name the table and field by caption; the refused CopyFilter to a Text field names them by name.
// BC versions: 27, 28, 29

table 96417 "PKF Cap Row"
{
    Caption = 'The Cap Rows';

    fields
    {
        field(1; "No."; Integer) { Caption = 'The No.'; }
        field(2; Kind; Enum "PKF Kind") { Caption = 'The Kind'; }
        field(3; OptC; Option)
        {
            Caption = 'The Opt';
            OptionMembers = M0,M1,M2,M3;
            OptionCaption = 'Plain,Paren (x),It''s,A*B';
        }
        field(5; Txt; Text[250]) { Caption = 'The Txt'; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 96494 "PKF GetFilter Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure RecRefViews_EnumPlain()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Plain);
        AssertRecRefViews(Row, 'The Kind', 2, 'Plain', 0);
    end;

    [Test]
    procedure RecRefViews_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Paren);
        AssertRecRefViews(Row, 'The Kind', 2, '''Paren (x)''', 1);
    end;

    [Test]
    procedure RecRefViews_EnumApos()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Apos);
        AssertRecRefViews(Row, 'The Kind', 2, 'It''s', 13);
    end;

    [Test]
    procedure RecRefViews_EnumStar()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Star);
        AssertRecRefViews(Row, 'The Kind', 2, 'A*B', 10);
    end;

    [Test]
    procedure RecRefViews_OptionPlain()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M0);
        AssertRecRefViews(Row, 'The Opt', 3, 'Plain', 0);
    end;

    [Test]
    procedure RecRefViews_OptionParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M1);
        AssertRecRefViews(Row, 'The Opt', 3, '''Paren (x)''', 1);
    end;

    [Test]
    procedure RecRefViews_OptionApos()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M2);
        AssertRecRefViews(Row, 'The Opt', 3, 'It''s', 2);
    end;

    [Test]
    procedure RecRefViews_OptionStar()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M3);
        AssertRecRefViews(Row, 'The Opt', 3, 'A*B', 3);
    end;

    [Test]
    procedure RecRefOpen_EnumParen()
    var
        Row: Record "PKF Cap Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(Database::"PKF Cap Row");
        FldRef := RecRef.Field(2);
        FldRef.SetRange(Row.Kind::Paren);
        AssertViews(RecRef, 'The Kind', 2, '''Paren (x)''', 1);
    end;

    [Test]
    procedure RecRefOpen_OptionParen()
    var
        Row: Record "PKF Cap Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(Database::"PKF Cap Row");
        FldRef := RecRef.Field(3);
        FldRef.SetRange(Row.OptC::M1);
        AssertViews(RecRef, 'The Opt', 3, '''Paren (x)''', 1);
    end;

    [Test]
    procedure FindFirstError_EnumPlain()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Plain);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: Plain');
    end;

    [Test]
    procedure FindFirstError_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)''');
    end;

    [Test]
    procedure FindFirstError_EnumApos()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Apos);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: It''s');
    end;

    [Test]
    procedure FindFirstError_EnumStar()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Star);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: A*B');
    end;

    [Test]
    procedure FindFirstError_OptionPlain()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(OptC, Row.OptC::M0);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Opt: Plain');
    end;

    [Test]
    procedure FindFirstError_OptionParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(OptC, Row.OptC::M1);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Opt: ''Paren (x)''');
    end;

    [Test]
    procedure FindFirstError_OptionApos()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(OptC, Row.OptC::M2);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Opt: It''s');
    end;

    [Test]
    procedure FindFirstError_OptionStar()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(OptC, Row.OptC::M3);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Opt: A*B');
    end;

    [Test]
    procedure FindFirstError_TwoFields()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        Row.SetRange(OptC, Row.OptC::M1);
        asserterror Row.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)'', The Opt: ''Paren (x)''');
    end;

    [Test]
    procedure FindLastError_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.FindLast();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)''');
    end;

    [Test]
    procedure FindSetError_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.FindSet();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)''');
    end;

    [Test]
    procedure FindDashError_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.Find('-');
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)''');
    end;

    [Test]
    procedure FindEqualError_EnumParen()
    var
        Row: Record "PKF Cap Row";
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.Find('=');
        VerifyError('The The Cap Rows does not exist. Identification fields and values: The No.=''0''');
    end;

    [Test]
    procedure RecRefFindFirstError_TwoFields()
    var
        Row: Record "PKF Cap Row";
        RecRef: RecordRef;
    begin
        Row.DeleteAll();
        Row.SetRange(Kind, Row.Kind::Paren);
        Row.SetRange(OptC, Row.OptC::M1);
        RecRef.GetTable(Row);
        asserterror RecRef.FindFirst();
        VerifyError('There is no The Cap Rows within the filter.\\Filters: The Kind: ''Paren (x)'', The Opt: ''Paren (x)''');
    end;

    [Test]
    procedure RangeMaxError_EnumPlain()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '>%1', Row.Kind::Plain);
        asserterror K := Row.GetRangeMax(Kind);
        VerifyError('The filter ">Plain" on the The Kind field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_EnumParen()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '>%1', Row.Kind::Paren);
        asserterror K := Row.GetRangeMax(Kind);
        VerifyError('The filter ">''Paren (x)''" on the The Kind field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_EnumApos()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '>%1', Row.Kind::Apos);
        asserterror K := Row.GetRangeMax(Kind);
        VerifyError('The filter ">It''s" on the The Kind field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_EnumStar()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '>%1', Row.Kind::Star);
        asserterror K := Row.GetRangeMax(Kind);
        VerifyError('The filter ">A*B" on the The Kind field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_OptionPlain()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '>%1', Row.OptC::M0);
        asserterror Result := Row.GetRangeMax(OptC);
        VerifyError('The filter ">Plain" on the The Opt field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_OptionParen()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '>%1', Row.OptC::M1);
        asserterror Result := Row.GetRangeMax(OptC);
        VerifyError('The filter ">''Paren (x)''" on the The Opt field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_OptionApos()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '>%1', Row.OptC::M2);
        asserterror Result := Row.GetRangeMax(OptC);
        VerifyError('The filter ">It''s" on the The Opt field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMaxError_OptionStar()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '>%1', Row.OptC::M3);
        asserterror Result := Row.GetRangeMax(OptC);
        VerifyError('The filter ">A*B" on the The Opt field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure RangeMinError_EnumPlain()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '<%1', Row.Kind::Plain);
        asserterror K := Row.GetRangeMin(Kind);
        VerifyError('The filter "<Plain" on the The Kind field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_EnumParen()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '<%1', Row.Kind::Paren);
        asserterror K := Row.GetRangeMin(Kind);
        VerifyError('The filter "<''Paren (x)''" on the The Kind field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_EnumApos()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '<%1', Row.Kind::Apos);
        asserterror K := Row.GetRangeMin(Kind);
        VerifyError('The filter "<It''s" on the The Kind field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_EnumStar()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '<%1', Row.Kind::Star);
        asserterror K := Row.GetRangeMin(Kind);
        VerifyError('The filter "<A*B" on the The Kind field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_OptionPlain()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '<%1', Row.OptC::M0);
        asserterror Result := Row.GetRangeMin(OptC);
        VerifyError('The filter "<Plain" on the The Opt field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_OptionParen()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '<%1', Row.OptC::M1);
        asserterror Result := Row.GetRangeMin(OptC);
        VerifyError('The filter "<''Paren (x)''" on the The Opt field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_OptionApos()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '<%1', Row.OptC::M2);
        asserterror Result := Row.GetRangeMin(OptC);
        VerifyError('The filter "<It''s" on the The Opt field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMinError_OptionStar()
    var
        Row: Record "PKF Cap Row";
        Result: Option;
    begin
        Row.SetFilter(OptC, '<%1', Row.OptC::M3);
        asserterror Result := Row.GetRangeMin(OptC);
        VerifyError('The filter "<A*B" on the The Opt field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure RangeMaxError_EnumParenOr()
    var
        Row: Record "PKF Cap Row";
        K: Enum "PKF Kind";
    begin
        Row.SetFilter(Kind, '%1|%2', Row.Kind::Paren, Row.Kind::Apos);
        asserterror K := Row.GetRangeMax(Kind);
        VerifyError('The filter expression "''Paren (x)''|It''s" applied to the field The Kind in the The Cap Rows table results in more than one range.');
    end;

    [Test]
    procedure FieldRefRangeMaxError_EnumParen()
    var
        Row: Record "PKF Cap Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Variant;
    begin
        Row.SetFilter(Kind, '>%1', Row.Kind::Paren);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        asserterror Result := FldRef.GetRangeMax();
        VerifyError('The filter ">''Paren (x)''" on the The Kind field in the The Cap Rows table has no upper bound.');
    end;

    [Test]
    procedure FieldRefRangeMinError_OptionParen()
    var
        Row: Record "PKF Cap Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Variant;
    begin
        Row.SetFilter(OptC, '<%1', Row.OptC::M1);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(3);
        asserterror Result := FldRef.GetRangeMin();
        VerifyError('The filter "<''Paren (x)''" on the The Opt field in the The Cap Rows table has no lower bound.');
    end;

    [Test]
    procedure CopyFilter_EnumPlain_ToTextRefused()
    var
        Row: Record "PKF Cap Row";
        Other: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Plain);
        asserterror Row.CopyFilter(Kind, Other.Txt);
        AssertTextFieldRefused('Kind');
    end;

    [Test]
    procedure CopyFilter_EnumParen_ToTextRefused()
    var
        Row: Record "PKF Cap Row";
        Other: Record "PKF Cap Row";
    begin
        Row.SetRange(Kind, Row.Kind::Paren);
        asserterror Row.CopyFilter(Kind, Other.Txt);
        AssertTextFieldRefused('Kind');
    end;

    [Test]
    procedure CopyFilter_OptionPlain_ToTextRefused()
    var
        Row: Record "PKF Cap Row";
        Other: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M0);
        asserterror Row.CopyFilter(OptC, Other.Txt);
        AssertTextFieldRefused('OptC');
    end;

    [Test]
    procedure CopyFilter_OptionParen_ToTextRefused()
    var
        Row: Record "PKF Cap Row";
        Other: Record "PKF Cap Row";
    begin
        Row.SetRange(OptC, Row.OptC::M1);
        asserterror Row.CopyFilter(OptC, Other.Txt);
        AssertTextFieldRefused('OptC');
    end;

    local procedure AssertRecRefViews(var Row: Record "PKF Cap Row"; FieldCaptionText: Text; FieldNumber: Integer; Expected: Text; Ordinal: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Row);
        AssertViews(RecRef, FieldCaptionText, FieldNumber, Expected, Ordinal);
    end;

    local procedure AssertViews(var RecRef: RecordRef; FieldCaptionText: Text; FieldNumber: Integer; Expected: Text; Ordinal: Integer)
    begin
        Assert.AreEqual(FieldCaptionText + ': ' + Expected, RecRef.GetFilters(), 'GetFilters');
        Assert.AreEqual(
            'VERSION(1) SORTING(The No.) WHERE(' + FieldCaptionText + '=FILTER(' + Expected + '))', RecRef.GetView(true), 'GetView(true)');
        Assert.AreEqual(
            'VERSION(1) SORTING(Field1) WHERE(Field' + Format(FieldNumber) + '=1(' + Format(Ordinal) + '))', RecRef.GetView(false), 'GetView(false)');
    end;

    local procedure VerifyError(Expected: Text)
    begin
        Assert.AreEqual(Expected, GetLastErrorText(), 'error text');
    end;

    local procedure AssertTextFieldRefused(SourceFieldName: Text)
    begin
        VerifyError(
            'The type of the constant must be compatible with that of the Txt field, and the length of the constant must not exceed the length of the field.\\Type: Text <-- Option\Field: Txt <-- '
            + SourceFieldName + '\Table: PKF Cap Row');
    end;
}
