// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getview-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: GetView(true) writes the caption of an Enum or Option value, and SetView reads a caption two members share as the first of them.
// A caption that equals another member's name reads as the captioned member. An empty caption writes the ordinal (Enum) or the member
// name (Option). On a TestPage filter, a quoted caption sets no filter.
// BC versions: 27, 28, 29

enum 96505 "PKF Page Kind"
{
    value(0; Plain) { Caption = 'Plain'; }
    value(1; Paren) { Caption = 'Paren (x)'; }
    value(14; Comma) { Caption = 'A,B'; }
}

enum 96506 "PKF Dup Kind"
{
    value(0; N0) { Caption = 'Plain'; }
    value(1; N1) { Caption = 'Same'; }
    value(2; N2) { Caption = 'Same'; }
    value(3; N3) { Caption = 'N0'; }
    value(4; N4) { Caption = ''; }
}

table 96505 "PKF Page Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Kind; Enum "PKF Page Kind") { }
        field(3; OptC; Option)
        {
            OptionMembers = M0,M1,M2;
            OptionCaption = 'Plain,Paren (x), Lead';
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 96506 "PKF Dup Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Kind; Enum "PKF Dup Kind") { }
        field(3; OptC; Option)
        {
            OptionMembers = M0,M1,M2,M3,M4;
            OptionCaption = 'Plain,Same,Same,M0,';
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 96543 "PKF Page Rows"
{
    PageType = List;
    SourceTable = "PKF Page Row";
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
            }
        }
    }
}

codeunit 96510 "PKF GetFilter Pages And Dups"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure PageOpt_PlainQuoted()
    begin
        AssertPageOpt('''Plain''', '1;2;3;', '');
    end;

    [Test]
    procedure PageOpt_ParenQuoted()
    begin
        AssertPageOpt('''Paren (x)''', '1;2;3;', '');
    end;

    [Test]
    procedure PageOpt_ParenUnquoted()
    begin
        AssertPageOpt('Paren (x)', '2;', '''Paren (x)''');
    end;

    [Test]
    procedure PageOpt_LeadQuoted()
    begin
        AssertPageOpt(''' Lead''', '1;2;3;', '');
    end;

    [Test]
    procedure PageOpt_LeadUnquoted()
    begin
        AssertPageOpt(' Lead', '3;', ' Lead');
    end;

    [Test]
    procedure PageEnum_CommaQuoted()
    begin
        AssertPageEnum('''A,B''', '1;2;3;', '');
    end;

    [Test]
    procedure PageEnum_CommaUnquoted()
    begin
        AssertPageEnum('A,B', '1;2;3;', '');
    end;

    [Test]
    procedure PageEnum_ParenQuoted()
    begin
        AssertPageEnum('''Paren (x)''', '1;2;3;', '');
    end;

    [Test]
    procedure DupView_EnumSameFirst()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(Kind, Row.Kind::N1);
        AssertViews(Row, 'Kind: Same', 'VERSION(1) SORTING(No.) WHERE(Kind=FILTER(Same))', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1))');
    end;

    [Test]
    procedure DupView_EnumSameSecond()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(Kind, Row.Kind::N2);
        AssertViews(Row, 'Kind: Same', 'VERSION(1) SORTING(No.) WHERE(Kind=FILTER(Same))', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1))');
    end;

    [Test]
    procedure DupView_EnumOtherName()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(Kind, Row.Kind::N3);
        AssertViews(Row, 'Kind: N0', 'VERSION(1) SORTING(No.) WHERE(Kind=FILTER(N0))', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(3))');
    end;

    [Test]
    procedure DupView_EnumEmpty()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(Kind, Row.Kind::N4);
        AssertViews(Row, 'Kind: 4', 'VERSION(1) SORTING(No.) WHERE(Kind=FILTER(4))', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(4))');
    end;

    [Test]
    procedure DupView_OptionSameFirst()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(OptC, Row.OptC::M1);
        AssertViews(Row, 'OptC: Same', 'VERSION(1) SORTING(No.) WHERE(OptC=FILTER(Same))', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(1))');
    end;

    [Test]
    procedure DupView_OptionSameSecond()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(OptC, Row.OptC::M2);
        AssertViews(Row, 'OptC: Same', 'VERSION(1) SORTING(No.) WHERE(OptC=FILTER(Same))', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(1))');
    end;

    [Test]
    procedure DupView_OptionOtherName()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(OptC, Row.OptC::M3);
        AssertViews(Row, 'OptC: M0', 'VERSION(1) SORTING(No.) WHERE(OptC=FILTER(M0))', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(3))');
    end;

    [Test]
    procedure DupView_OptionEmpty()
    var
        Row: Record "PKF Dup Row";
    begin
        Row.SetRange(OptC, Row.OptC::M4);
        AssertViews(Row, 'OptC: M4', 'VERSION(1) SORTING(No.) WHERE(OptC=FILTER(M4))', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(4))');
    end;

    local procedure AssertPageOpt(FilterText: Text; ExpectedRows: Text; ExpectedFilter: Text)
    var
        RowsPage: TestPage "PKF Page Rows";
    begin
        Fill();
        RowsPage.OpenView();
        RowsPage.Filter.SetFilter(OptC, FilterText);
        Assert.AreEqual(ExpectedRows, ShownRows(RowsPage), 'rows');
        Assert.AreEqual(ExpectedFilter, RowsPage.Filter.GetFilter(OptC), 'filter');
    end;

    local procedure AssertPageEnum(FilterText: Text; ExpectedRows: Text; ExpectedFilter: Text)
    var
        RowsPage: TestPage "PKF Page Rows";
    begin
        Fill();
        RowsPage.OpenView();
        RowsPage.Filter.SetFilter(Kind, FilterText);
        Assert.AreEqual(ExpectedRows, ShownRows(RowsPage), 'rows');
        Assert.AreEqual(ExpectedFilter, RowsPage.Filter.GetFilter(Kind), 'filter');
    end;

    local procedure ShownRows(var RowsPage: TestPage "PKF Page Rows"): Text
    var
        Rows: Text;
    begin
        if RowsPage.First() then
            repeat
                Rows += RowsPage."No.".Value() + ';';
            until not RowsPage.Next();
        exit(Rows);
    end;

    local procedure Fill()
    var
        Row: Record "PKF Page Row";
    begin
        Row.DeleteAll();
        Row."No." := 1;
        Row.Kind := Row.Kind::Plain;
        Row.OptC := Row.OptC::M0;
        Row.Insert();
        Row."No." := 2;
        Row.Kind := Row.Kind::Paren;
        Row.OptC := Row.OptC::M1;
        Row.Insert();
        Row."No." := 3;
        Row.Kind := Row.Kind::Comma;
        Row.OptC := Row.OptC::M2;
        Row.Insert();
    end;

    local procedure AssertViews(var Row: Record "PKF Dup Row"; ExpectedFilters: Text; ExpectedView: Text; ExpectedBack: Text)
    var
        Other: Record "PKF Dup Row";
        View: Text;
    begin
        View := Row.GetView(true);
        Assert.AreEqual(ExpectedView, View, 'GetView');
        Assert.AreEqual(ExpectedFilters, Row.GetFilters(), 'GetFilters');
        Other.SetView(View);
        Assert.AreEqual(ExpectedBack, Other.GetView(false), 'SetView');
    end;
}
