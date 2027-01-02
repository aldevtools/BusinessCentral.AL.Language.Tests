// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-in-al
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert, ALTFixtureCleanup
// BC versions: 27.5+
// Area: words of the AL language as namespace segments that the compiler accepts, next to the must-not-compile cases 6600 to 6673.
// The places differ in the words they reject: a type takes If and Lookup unquoted, code takes Lookup but not If, and a property takes neither;
// quoted, each is taken in all three. Not in this file: a quoted segment in `namespace` or `using`, which does not compile.
// local object: the namespace names in the objects' own headers and properties are under test

namespace LNG.Where.Exit.Page;

using LNG.If.Lookup.Table.Local;

table 53621 "LNG KwSegment Total"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { TableRelation = LNG."If"."Lookup".Table.Local."LNG KwSegment Row".Code; }
        field(2; "Amt Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum(LNG."If"."Lookup".Table.Local."LNG KwSegment Row".Amt where(Code = field("No.")));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 53622 "LNG KwSegment Runner"
{
    TableNo = LNG."If"."Lookup".Table.Local."LNG KwSegment Row";

    trigger OnRun()
    begin
        Rec.Amt := Rec.Amt + 5;
    end;
}

codeunit 53623 "LNG KwSegment Answer 42" implements LNG.If.Lookup.Table.Local."LNG KwSegment Answer"
{
    procedure Answer(): Integer
    begin
        exit(42);
    end;
}

tableextension 53624 "LNG KwSegment Row Ext" extends LNG.If.Lookup.Table.Local."LNG KwSegment Row"
{
    fields
    {
        field(53624; "LNG KwSegment Note"; Text[30]) { }
    }
}

table 53626 "FieldElement"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Amt; Decimal) { }
        field(3; "Amt Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum(FieldElement.Amt);
        }
        field(4; Other; Code[20]) { TableRelation = FieldElement.Code; }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

page 53627 "LNG KwSegment Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = LNG."If"."Lookup".Table.Local."LNG KwSegment Row";

    layout
    {
        area(Content)
        {
            field(AmtCtl; Rec.Amt) { ApplicationArea = All; }
        }
    }
}

report 53628 "LNG KwSegment Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    requestpage
    {
        actions
        {
            area(Processing)
            {
                action(Act) { }
            }
        }
    }

    trigger OnPostReport()
    var
        Row: Record "LNG KwSegment Row";
    begin
        Row.Code := 'G';
        Row.Amt := 23;
        Row.Insert(false);
    end;
}

// The compiler skips the value of a property that is not for an action in this `modify`, so the unquoted segment Lookup, which SourceTable
// does not take on a page, compiles here.
reportextension 53629 "LNG KwSegment Report Ext" extends "LNG KwSegment Report"
{
    requestpage
    {
        actions
        {
            modify(Act)
            {
                SourceTable = LNG."If".Lookup.Table."Local"."LNG KwSegment Row";
            }
        }
    }
}

codeunit 53625 "LNG KwSegment Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
        Row: Record "LNG KwSegment Row";
        Total: Record "LNG KwSegment Total";
        KeyRow: Record "FieldElement";
    begin
        Cleanup.DeleteAll();
        Row.DeleteAll();
        Total.DeleteAll();
        KeyRow.DeleteAll();
    end;

    [Test]
    procedure Namespace_KeywordSegments_UsingAndDeclaration_Resolve()
    // CLAIM: If, Lookup, Table and Local are segments of a `namespace` and a `using` line; the bare name resolves through the using.
    var
        Row: Record "LNG KwSegment Row";
    begin
        Initialize();
        Row.Code := 'A';
        Row.Amt := 7;
        Row.Insert(false);
        Assert.AreEqual(7, ReadAmt('A'), 'the row written through the bare name');
    end;

    [Test]
    procedure Namespace_KeywordSegments_UnquotedInAType_Resolve()
    // CLAIM: a variable's type takes If and Lookup as unquoted segments, and a quoted segment too.
    var
        Plain: Record LNG.If.Lookup.Table.Local."LNG KwSegment Row";
        Quoted: Record LNG."If".Lookup."Table"."Local"."LNG KwSegment Row";
    begin
        Initialize();
        Plain.Code := 'B';
        Plain.Amt := 11;
        Plain.Insert(false);
        Quoted.Get('B');
        Assert.AreEqual(11, Quoted.Amt, 'the row read through the quoted segments');
    end;

    [Test]
    procedure Namespace_KeywordSegments_InExtends_AddsTheField()
    // CLAIM: `extends` takes If and Lookup as unquoted segments.
    var
        Row: Record "LNG KwSegment Row";
    begin
        Initialize();
        Row.Code := 'C';
        Row."LNG KwSegment Note" := 'note';
        Row.Insert(false);
        Row.Reset();
        Row.FindFirst();
        Assert.AreEqual('note', Row."LNG KwSegment Note", 'the extension field');
    end;

    [Test]
    procedure Namespace_KeywordSegments_InImplements_Dispatches()
    // CLAIM: `implements` takes If and Lookup as unquoted segments after the first.
    var
        Impl: Codeunit "LNG KwSegment Answer 42";
        Answer: Interface LNG.If.Lookup.Table.Local."LNG KwSegment Answer";
    begin
        Initialize();
        Answer := Impl;
        Assert.AreEqual(42, Answer.Answer(), 'the implementation');
    end;

    [Test]
    procedure Namespace_KeywordSegments_QuotedInTableNo_PassesTheRecord()
    // CLAIM: TableNo takes the segments If and Lookup in quotes.
    var
        Row: Record "LNG KwSegment Row";
    begin
        Initialize();
        Row.Amt := 3;
        Codeunit.Run(Codeunit::"LNG KwSegment Runner", Row);
        Assert.AreEqual(8, Row.Amt, 'the record OnRun changed');
    end;

    [Test]
    procedure Namespace_KeywordSegments_QuotedInCalcFormula_Sums()
    // CLAIM: CalcFormula takes the segments If and Lookup in quotes.
    var
        Row: Record "LNG KwSegment Row";
        Total: Record "LNG KwSegment Total";
    begin
        Initialize();
        Row.Code := 'D';
        Row.Amt := 13;
        Row.Insert(false);
        Total."No." := 'D';
        Total.CalcFields("Amt Sum");
        Assert.AreEqual(13, Total."Amt Sum", 'the sum');
    end;

    [Test]
    procedure Namespace_KeywordSegments_QuotedInTableRelation_Validates()
    // CLAIM: TableRelation takes the segments If and Lookup in quotes, and the relation is checked.
    var
        Total: Record "LNG KwSegment Total";
    begin
        Initialize();
        asserterror Total.Validate("No.", 'MISSING');
        Assert.ExpectedError('LNG KwSegment Row');
    end;

    [Test]
    procedure Namespace_KeywordSegments_InDatabaseId_GiveTheId()
    // CLAIM: in code Lookup is an unquoted segment and If a quoted one.
    begin
        Initialize();
        Assert.AreEqual(53620, Database::LNG."If".Lookup.Table.Local."LNG KwSegment Row", 'the table id');
    end;

    [Test]
    procedure Namespace_KeywordTable_FieldElementBeforeAField_SumsAndRelates()
    // CLAIM: FieldElement, which is no segment of a namespace line, is a table name before a field in CalcFormula and TableRelation.
    var
        Row: Record "FieldElement";
    begin
        Initialize();
        Row.Code := 'E';
        Row.Amt := 17;
        Row.Insert(false);
        Row.CalcFields("Amt Sum");
        Assert.AreEqual(17, Row."Amt Sum", 'the sum over FieldElement.Amt');
        asserterror Row.Validate(Other, 'MISSING');
        Assert.ExpectedError('FieldElement');
    end;

    [Test]
    procedure Namespace_KeywordSegments_QuotedInSourceTable_PageShowsTheRow()
    // CLAIM: SourceTable takes the segments If and Lookup in quotes.
    var
        Row: Record "LNG KwSegment Row";
        Card: TestPage "LNG KwSegment Card";
    begin
        Initialize();
        Row.Code := 'F';
        Row.Amt := 19;
        Row.Insert(false);
        Card.OpenView();
        Assert.AreEqual(19, Card.AmtCtl.AsDecimal(), 'the field of the page');
        Card.Close();
    end;

    [Test]
    procedure Namespace_KeywordSegments_InModifyOfARequestPageAction_ReportRuns()
    // CLAIM: a report extension with the unquoted segment Lookup in a property its `modify` of an action skips compiles, and the report runs.
    var
        Row: Record "LNG KwSegment Row";
    begin
        Initialize();
        Commit();
        Report.Run(Report::"LNG KwSegment Report", false);
        Row.Get('G');
        Assert.AreEqual(23, Row.Amt, 'the row the report writes');
    end;

    local procedure ReadAmt(RowCode: Code[20]): Decimal
    var
        Row: Record LNG.If.Lookup.Table.Local."LNG KwSegment Row";
    begin
        Row.Get(RowCode);
        exit(Row.Amt);
    end;
}
