// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: every way of setting an Enum or Option filter gives the same quoted text. Objects in FilterTextEnumCaption.al.
// BC versions: 27, 28, 29

codeunit 96484 "PKF GetFilter Ways"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure SetFilterWays_EnumParen_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(Kind, Row.Kind::Paren);
        AssertKind(Row, '''Paren (x)''', 1, 1);
        // SetRangeFromTo
        Row.SetRange(Kind, Row.Kind::Plain, Row.Kind::Paren);
        AssertKind(Row, 'Plain..''Paren (x)''', 2, 0);
        // Placeholder
        Row.SetFilter(Kind, '%1', Row.Kind::Paren);
        AssertKind(Row, '''Paren (x)''', 1, 1);
        // PlaceholderOr
        Row.SetFilter(Kind, '%1|%2', Row.Kind::Paren, Row.Kind::Pipe);
        AssertKind(Row, '''Paren (x)''|''A|B''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(Kind, '<>%1', Row.Kind::Paren);
        AssertKind(Row, '<>''Paren (x)''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(Kind, '%1..%2', Row.Kind::Plain, Row.Kind::Paren);
        AssertKind(Row, 'Plain..''Paren (x)''', 2, 0);
        // QuotedLiteral
        Row.SetFilter(Kind, '''Paren (x)''');
        AssertKind(Row, '''Paren (x)''', 1, 1);
        // OrdinalText
        Row.SetFilter(Kind, '1');
        AssertKind(Row, '''Paren (x)''', 1, 1);
        // OrdinalPlaceholder
        Row.SetFilter(Kind, '%1', 1);
        AssertKind(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure SetFilterWays_EnumPipe_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(Kind, Row.Kind::Pipe);
        AssertKind(Row, '''A|B''', 1, 5);
        // SetRangeFromTo
        Row.SetRange(Kind, Row.Kind::Plain, Row.Kind::Pipe);
        AssertKind(Row, 'Plain..''A|B''', 6, 0);
        // Placeholder
        Row.SetFilter(Kind, '%1', Row.Kind::Pipe);
        AssertKind(Row, '''A|B''', 1, 5);
        // PlaceholderOr
        Row.SetFilter(Kind, '%1|%2', Row.Kind::Pipe, Row.Kind::Paren);
        AssertKind(Row, '''A|B''|''Paren (x)''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(Kind, '<>%1', Row.Kind::Pipe);
        AssertKind(Row, '<>''A|B''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(Kind, '%1..%2', Row.Kind::Plain, Row.Kind::Pipe);
        AssertKind(Row, 'Plain..''A|B''', 6, 0);
        // QuotedLiteral
        Row.SetFilter(Kind, '''A|B''');
        AssertKind(Row, '''A|B''', 1, 5);
        // OrdinalText
        Row.SetFilter(Kind, '5');
        AssertKind(Row, '''A|B''', 1, 5);
        // OrdinalPlaceholder
        Row.SetFilter(Kind, '%1', 5);
        AssertKind(Row, '''A|B''', 1, 5);
    end;

    [Test]
    procedure SetFilterWays_ExtParen_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(Kind, Row.Kind::ExtParen);
        AssertKind(Row, '''Ext (x)''', 1, 100);
        // SetRangeFromTo
        Row.SetRange(Kind, Row.Kind::Plain, Row.Kind::ExtParen);
        AssertKind(Row, 'Plain..''Ext (x)''', 31, 0);
        // Placeholder
        Row.SetFilter(Kind, '%1', Row.Kind::ExtParen);
        AssertKind(Row, '''Ext (x)''', 1, 100);
        // PlaceholderOr
        Row.SetFilter(Kind, '%1|%2', Row.Kind::ExtParen, Row.Kind::ExtPipe);
        AssertKind(Row, '''Ext (x)''|''Ext|B''', 2, 100);
        // PlaceholderNot
        Row.SetFilter(Kind, '<>%1', Row.Kind::ExtParen);
        AssertKind(Row, '<>''Ext (x)''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(Kind, '%1..%2', Row.Kind::Plain, Row.Kind::ExtParen);
        AssertKind(Row, 'Plain..''Ext (x)''', 31, 0);
        // QuotedLiteral
        Row.SetFilter(Kind, '''Ext (x)''');
        AssertKind(Row, '''Ext (x)''', 1, 100);
        // OrdinalText
        Row.SetFilter(Kind, '100');
        AssertKind(Row, '''Ext (x)''', 1, 100);
        // OrdinalPlaceholder
        Row.SetFilter(Kind, '%1', 100);
        AssertKind(Row, '''Ext (x)''', 1, 100);
    end;

    [Test]
    procedure SetFilterWays_ExtPipe_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(Kind, Row.Kind::ExtPipe);
        AssertKind(Row, '''Ext|B''', 1, 101);
        // SetRangeFromTo
        Row.SetRange(Kind, Row.Kind::Plain, Row.Kind::ExtPipe);
        AssertKind(Row, 'Plain..''Ext|B''', 32, 0);
        // Placeholder
        Row.SetFilter(Kind, '%1', Row.Kind::ExtPipe);
        AssertKind(Row, '''Ext|B''', 1, 101);
        // PlaceholderOr
        Row.SetFilter(Kind, '%1|%2', Row.Kind::ExtPipe, Row.Kind::ExtParen);
        AssertKind(Row, '''Ext|B''|''Ext (x)''', 2, 100);
        // PlaceholderNot
        Row.SetFilter(Kind, '<>%1', Row.Kind::ExtPipe);
        AssertKind(Row, '<>''Ext|B''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(Kind, '%1..%2', Row.Kind::Plain, Row.Kind::ExtPipe);
        AssertKind(Row, 'Plain..''Ext|B''', 32, 0);
        // QuotedLiteral
        Row.SetFilter(Kind, '''Ext|B''');
        AssertKind(Row, '''Ext|B''', 1, 101);
        // OrdinalText
        Row.SetFilter(Kind, '101');
        AssertKind(Row, '''Ext|B''', 1, 101);
        // OrdinalPlaceholder
        Row.SetFilter(Kind, '%1', 101);
        AssertKind(Row, '''Ext|B''', 1, 101);
    end;

    [Test]
    procedure SetFilterWays_OptCParen_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(OptC, Row.OptC::M1);
        AssertOptC(Row, '''Paren (x)''', 1, 1);
        // SetRangeFromTo
        Row.SetRange(OptC, Row.OptC::M0, Row.OptC::M1);
        AssertOptC(Row, 'Plain..''Paren (x)''', 2, 0);
        // Placeholder
        Row.SetFilter(OptC, '%1', Row.OptC::M1);
        AssertOptC(Row, '''Paren (x)''', 1, 1);
        // PlaceholderOr
        Row.SetFilter(OptC, '%1|%2', Row.OptC::M1, Row.OptC::M2);
        AssertOptC(Row, '''Paren (x)''|''A|B''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(OptC, '<>%1', Row.OptC::M1);
        AssertOptC(Row, '<>''Paren (x)''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(OptC, '%1..%2', Row.OptC::M0, Row.OptC::M1);
        AssertOptC(Row, 'Plain..''Paren (x)''', 2, 0);
        // QuotedLiteral
        Row.SetFilter(OptC, '''Paren (x)''');
        AssertOptC(Row, '''Paren (x)''', 1, 1);
        // OrdinalText
        Row.SetFilter(OptC, '1');
        AssertOptC(Row, '''Paren (x)''', 1, 1);
        // OrdinalPlaceholder
        Row.SetFilter(OptC, '%1', 1);
        AssertOptC(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure SetFilterWays_OptCPipe_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(OptC, Row.OptC::M2);
        AssertOptC(Row, '''A|B''', 1, 2);
        // SetRangeFromTo
        Row.SetRange(OptC, Row.OptC::M0, Row.OptC::M2);
        AssertOptC(Row, 'Plain..''A|B''', 3, 0);
        // Placeholder
        Row.SetFilter(OptC, '%1', Row.OptC::M2);
        AssertOptC(Row, '''A|B''', 1, 2);
        // PlaceholderOr
        Row.SetFilter(OptC, '%1|%2', Row.OptC::M2, Row.OptC::M1);
        AssertOptC(Row, '''A|B''|''Paren (x)''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(OptC, '<>%1', Row.OptC::M2);
        AssertOptC(Row, '<>''A|B''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(OptC, '%1..%2', Row.OptC::M0, Row.OptC::M2);
        AssertOptC(Row, 'Plain..''A|B''', 3, 0);
        // QuotedLiteral
        Row.SetFilter(OptC, '''A|B''');
        AssertOptC(Row, '''A|B''', 1, 2);
        // OrdinalText
        Row.SetFilter(OptC, '2');
        AssertOptC(Row, '''A|B''', 1, 2);
        // OrdinalPlaceholder
        Row.SetFilter(OptC, '%1', 2);
        AssertOptC(Row, '''A|B''', 1, 2);
    end;

    [Test]
    procedure SetFilterWays_OptNParen_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(OptN, Row.OptN::"Paren (x)");
        AssertOptN(Row, '''Paren (x)''', 1, 1);
        // SetRangeFromTo
        Row.SetRange(OptN, Row.OptN::Plain, Row.OptN::"Paren (x)");
        AssertOptN(Row, 'Plain..''Paren (x)''', 2, 0);
        // Placeholder
        Row.SetFilter(OptN, '%1', Row.OptN::"Paren (x)");
        AssertOptN(Row, '''Paren (x)''', 1, 1);
        // PlaceholderOr
        Row.SetFilter(OptN, '%1|%2', Row.OptN::"Paren (x)", Row.OptN::"A|B");
        AssertOptN(Row, '''Paren (x)''|''A|B''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(OptN, '<>%1', Row.OptN::"Paren (x)");
        AssertOptN(Row, '<>''Paren (x)''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(OptN, '%1..%2', Row.OptN::Plain, Row.OptN::"Paren (x)");
        AssertOptN(Row, 'Plain..''Paren (x)''', 2, 0);
        // QuotedLiteral
        Row.SetFilter(OptN, '''Paren (x)''');
        AssertOptN(Row, '''Paren (x)''', 1, 1);
        // OrdinalText
        Row.SetFilter(OptN, '1');
        AssertOptN(Row, '''Paren (x)''', 1, 1);
        // OrdinalPlaceholder
        Row.SetFilter(OptN, '%1', 1);
        AssertOptN(Row, '''Paren (x)''', 1, 1);
    end;

    [Test]
    procedure SetFilterWays_OptNPipe_Quoted()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        // SetRange
        Row.SetRange(OptN, Row.OptN::"A|B");
        AssertOptN(Row, '''A|B''', 1, 3);
        // SetRangeFromTo
        Row.SetRange(OptN, Row.OptN::Plain, Row.OptN::"A|B");
        AssertOptN(Row, 'Plain..''A|B''', 4, 0);
        // Placeholder
        Row.SetFilter(OptN, '%1', Row.OptN::"A|B");
        AssertOptN(Row, '''A|B''', 1, 3);
        // PlaceholderOr
        Row.SetFilter(OptN, '%1|%2', Row.OptN::"A|B", Row.OptN::"Paren (x)");
        AssertOptN(Row, '''A|B''|''Paren (x)''', 2, 1);
        // PlaceholderNot
        Row.SetFilter(OptN, '<>%1', Row.OptN::"A|B");
        AssertOptN(Row, '<>''A|B''', 31, 0);
        // PlaceholderRange
        Row.SetFilter(OptN, '%1..%2', Row.OptN::Plain, Row.OptN::"A|B");
        AssertOptN(Row, 'Plain..''A|B''', 4, 0);
        // QuotedLiteral
        Row.SetFilter(OptN, '''A|B''');
        AssertOptN(Row, '''A|B''', 1, 3);
        // OrdinalText
        Row.SetFilter(OptN, '3');
        AssertOptN(Row, '''A|B''', 1, 3);
        // OrdinalPlaceholder
        Row.SetFilter(OptN, '%1', 3);
        AssertOptN(Row, '''A|B''', 1, 3);
    end;

    local procedure AssertKind(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(Kind), 'GetFilter');
        Other.SetFilter(Kind, Row.GetFilter(Kind));
        Assert.AreEqual(Expected, Other.GetFilter(Kind), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure AssertOptC(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptC), 'GetFilter');
        Other.SetFilter(OptC, Row.GetFilter(OptC));
        Assert.AreEqual(Expected, Other.GetFilter(OptC), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure AssertOptN(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptN), 'GetFilter');
        Other.SetFilter(OptN, Row.GetFilter(OptN));
        Assert.AreEqual(Expected, Other.GetFilter(OptN), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure Fill()
    var
        Row: Record "PKF Row";
        No: Integer;
    begin
        Row.DeleteAll();
        // one row per value: "No." = the ordinal set in Kind, OptC and OptN
        for No := 0 to 29 do
            Insert(No);
        Insert(100);
        Insert(101);
    end;

    local procedure Insert(No: Integer)
    var
        Row: Record "PKF Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Kind := Enum::"PKF Kind".FromInteger(No);
        Row.OptC := No;
        Row.OptN := No;
        Row.Insert();
    end;
}

codeunit 96485 "PKF GetFilter Literals"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure SetFilter_UnquotedParen_Refused()
    var
        Row: Record "PKF Row";
    begin
        asserterror Row.SetFilter(Kind, 'Paren (x)');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(Kind, 'Ext (x)');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(OptC, 'Paren (x)');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(OptN, 'Paren (x)');
        Assert.ExpectedError('Did not expect ''(''.');
    end;

    [Test]
    procedure SetFilter_UnquotedParenOr_Refused()
    var
        Row: Record "PKF Row";
    begin
        asserterror Row.SetFilter(Kind, 'Paren (x)|Plain');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(Kind, 'Ext (x)|Plain');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(OptC, 'Paren (x)|Plain');
        Assert.ExpectedError('Did not expect ''(''.');
        asserterror Row.SetFilter(OptN, 'Paren (x)|Plain');
        Assert.ExpectedError('Did not expect ''(''.');
    end;

    [Test]
    procedure SetFilter_QuotedWithAt_Refused()
    var
        Row: Record "PKF Row";
    begin
        asserterror Row.SetFilter(Kind, '@''paren (x)''');
        Assert.ExpectedError('An single quote ('') is missing.');
        asserterror Row.SetFilter(Kind, '@''ext (x)''');
        Assert.ExpectedError('An single quote ('') is missing.');
        asserterror Row.SetFilter(OptC, '@''paren (x)''');
        Assert.ExpectedError('An single quote ('') is missing.');
        asserterror Row.SetFilter(OptN, '@''paren (x)''');
        Assert.ExpectedError('An single quote ('') is missing.');
    end;

    [Test]
    procedure SetFilter_QuotedWildcard_Refused()
    var
        Row: Record "PKF Row";
    begin
        asserterror Row.SetFilter(Kind, '''Par*''');
        Assert.ExpectedError('''Par*'' is not an option. The existing options are: ');
        asserterror Row.SetFilter(Kind, '''Par*''');
        Assert.ExpectedError('''Par*'' is not an option. The existing options are: ');
        asserterror Row.SetFilter(OptC, '''Par*''');
        Assert.ExpectedError('''Par*'' is not an option. The existing options are: ');
        asserterror Row.SetFilter(OptN, '''Par*''');
        Assert.ExpectedError('''Par*'' is not an option. The existing options are: ');
    end;

    [Test]
    procedure SetFilter_QuotedOr_Matches()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        Row.SetFilter(Kind, '''Paren (x)''|''A|B''');
        AssertKind(Row, '''Paren (x)''|''A|B''', 2, 1);
        Row.SetFilter(Kind, '''Ext (x)''|''Ext|B''');
        AssertKind(Row, '''Ext (x)''|''Ext|B''', 2, 100);
        Row.SetFilter(OptC, '''Paren (x)''|''A|B''');
        AssertOptC(Row, '''Paren (x)''|''A|B''', 2, 1);
        Row.SetFilter(OptN, '''Paren (x)''|''A|B''');
        AssertOptN(Row, '''Paren (x)''|''A|B''', 2, 1);
    end;

    [Test]
    procedure SetFilter_QuotedNot_Matches()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        Row.SetFilter(Kind, '<>''Paren (x)''');
        AssertKind(Row, '<>''Paren (x)''', 31, 0);
        Row.SetFilter(Kind, '<>''Ext (x)''');
        AssertKind(Row, '<>''Ext (x)''', 31, 0);
        Row.SetFilter(OptC, '<>''Paren (x)''');
        AssertOptC(Row, '<>''Paren (x)''', 31, 0);
        Row.SetFilter(OptN, '<>''Paren (x)''');
        AssertOptN(Row, '<>''Paren (x)''', 31, 0);
    end;

    [Test]
    procedure SetRange_OrdinalWithoutMember_ShowsNumber()
    var
        Row: Record "PKF Row";
    begin
        Fill();
        Row.SetRange(Kind, 99);
        AssertKind(Row, '99', 0, 0);
        Row.SetRange(Kind, 99);
        AssertKind(Row, '99', 0, 0);
        Row.SetRange(OptC, 99);
        AssertOptC(Row, '99', 0, 0);
        Row.SetRange(OptN, 99);
        AssertOptN(Row, '99', 0, 0);
    end;

    local procedure AssertKind(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(Kind), 'GetFilter');
        Other.SetFilter(Kind, Row.GetFilter(Kind));
        Assert.AreEqual(Expected, Other.GetFilter(Kind), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure AssertOptC(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptC), 'GetFilter');
        Other.SetFilter(OptC, Row.GetFilter(OptC));
        Assert.AreEqual(Expected, Other.GetFilter(OptC), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure AssertOptN(var Row: Record "PKF Row"; Expected: Text; ExpectedCount: Integer; ExpectedFirst: Integer)
    var
        Other: Record "PKF Row";
    begin
        Assert.AreEqual(Expected, Row.GetFilter(OptN), 'GetFilter');
        Other.SetFilter(OptN, Row.GetFilter(OptN));
        Assert.AreEqual(Expected, Other.GetFilter(OptN), 'GetFilter after SetFilter of the same text');
        Assert.AreEqual(ExpectedCount, Other.Count(), 'rows the returned text selects');
        if ExpectedCount = 0 then
            exit;
        Other.FindFirst();
        Assert.AreEqual(ExpectedFirst, Other."No.", 'first row');
    end;

    local procedure Fill()
    var
        Row: Record "PKF Row";
        No: Integer;
    begin
        Row.DeleteAll();
        // one row per value: "No." = the ordinal set in Kind, OptC and OptN
        for No := 0 to 29 do
            Insert(No);
        Insert(100);
        Insert(101);
    end;

    local procedure Insert(No: Integer)
    var
        Row: Record "PKF Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Kind := Enum::"PKF Kind".FromInteger(No);
        Row.OptC := No;
        Row.OptN := No;
        Row.Insert();
    end;
}
