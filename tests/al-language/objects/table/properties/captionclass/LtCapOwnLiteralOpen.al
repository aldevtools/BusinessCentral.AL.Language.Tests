// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own objects of this file
// A literal CaptionClass of a table field: the event at the page open and no event at the caption reads.
// Each assert names its cell. A cell is one shape with its own table, page or CaptionClass text, so that the
// session's caption cache of one cell does not answer another.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97953 "LT OA Log"
{
    SingleInstance = true;
    var
        Calls: Text;
        Expr: Text;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Calls;
        Calls := '';
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    procedure SetExpr(NewExpr: Text)
    begin
        Expr := NewExpr;
    end;

    procedure GetExpr(): Text
    begin
        exit(Expr);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if not CaptionArea.StartsWith('LTOA') then
            exit;
        Calls += '(' + CaptionArea + '|' + CaptionExpr + ')';
        Caption := 'R[' + CaptionExpr + ']';
        Resolved := true;
    end;
}

table 97820 "LT OA Lit Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL00,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM00,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97820 "LT OA Lit Card"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97821 "LT OA Lit Row 2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL01,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM01,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97821 "LT OA Lit Card 2"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 2";
    Editable = false;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97822 "LT OA Lit Row 3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL02,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM02,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97822 "LT OA Lit Card 3"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 3";
    Caption = 'Other';
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97823 "LT OA Lit Row 4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL03,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM03,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97823 "LT OA Lit Card 4"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 4";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97824 "LT OA Lit Row 5"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL04,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM04,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97824 "LT OA Lit Card 5"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 5";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97825 "LT OA Lit Row 6"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL05,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM05,2,1'; Enabled = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97825 "LT OA Lit Card 6"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 6";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97826 "LT OA Lit Row 7"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL06,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM06,2,1'; FieldClass = FlowFilter; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97828 "LT OA Lit Card 7"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 7";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97827 "LT OA Lit Row 8"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL07,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM07,2,1'; ObsoleteState = Pending; ObsoleteReason = 'x'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97829 "LT OA Lit Card 8"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 8";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97828 "LT OA Lit Row 9"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL08,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM08,2,1'; Caption = 'Shown'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97830 "LT OA Lit Card 9"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 9";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97829 "LT OA Lit Row 10"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL09,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM09,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97831 "LT OA Lit Card 10"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 10";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97830 "LT OA Lit Row 11"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL10,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM10,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97832 "LT OA Lit Card 11"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 11";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97831 "LT OA Lit Row 12"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL60,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM60,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97833 "LT OA Lit Card 12"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 12";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

codeunit 97825 "LT OA UI Sub" { [EventSubscriber(ObjectType::Codeunit, Codeunit::"UI Helper Triggers", 'CaptionClassTranslate', '', false, false)] local procedure OnTranslate(Language: Integer; CaptionExpr: Text[1024]; var Translation: Text[1024]) begin end; }

table 97832 "LT OA Lit Row 13"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL12,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM12,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97834 "LT OA Lit Card 13"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 13";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 97833 "LT OA Lit Row 14"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOAL13,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOAM13,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97835 "LT OA Lit Card 14"
{
    PageType = Card;
    SourceTable = "LT OA Lit Row 14";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

codeunit 97826 "LT CapOwn Literal Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LiteralClassCard_Open_RaisesBothTextsAndReadsRaiseNone()
    begin
        Assert.AreEqual('open=(LTOAL00|2,1)(LTOAM00|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_Pinned(), '>', ' '), 'Lit_Pinned');
        Assert.AreEqual('open=(LTOAL01|2,1)(LTOAM01|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_EditableFalse(), '>', ' '), 'Lit_EditableFalse');
        Assert.AreEqual('open=(LTOAL02|2,1)(LTOAM02|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_PageCaption(), '>', ' '), 'Lit_PageCaption');
        Assert.AreEqual('open=(LTOAL03|2,1)(LTOAM03|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_EmptyTable(), '>', ' '), 'Lit_EmptyTable');
        Assert.AreEqual('open=(LTOAL04|2,1)(LTOAM04|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_TwoRows(), '>', ' '), 'Lit_TwoRows');
        Assert.AreEqual('open=(LTOAL05|2,1)(LTOAM05|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_EnabledFalse(), '>', ' '), 'Lit_EnabledFalse');
        Assert.AreEqual('open=(LTOAL06|2,1)(LTOAM06|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_FlowFilter(), '>', ' '), 'Lit_FlowFilter');
        Assert.AreEqual('open=(LTOAL07|2,1)(LTOAM07|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_ObsoletePending(), '>', ' '), 'Lit_ObsoletePending');
        Assert.AreEqual('open=(LTOAL08|2,1)(LTOAM08|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_FieldCaption(), '>', ' '), 'Lit_FieldCaption');
        Assert.AreEqual('open=(LTOAL09|2,1)(LTOAM09|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_TableProperty(), '>', ' '), 'Lit_TableProperty');
        Assert.AreEqual('open=(LTOAL10|2,1)(LTOAM10|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Lit_Lang1031BeforeOpen(), '>', ' '), 'Lit_Lang1031BeforeOpen');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure LiteralClassCard_OtherLanguageAndUiHelperSubscriber()
    begin
        Assert.AreEqual('fc=[R[2,1]] ev=(LTOAL60|2,1) open=(LTOAL60|2,1)(LTOAM60|2,1) id=1', DelChr(Open_OtherLanguageHeld(), '>', ' '), 'Open_OtherLanguageHeld');
        Assert.AreEqual('open=(LTOAL12|2,1)(LTOAM12|2,1) id=1', DelChr(Open_UiHelperSub(), '>', ' '), 'Open_UiHelperSub');
        Assert.AreEqual('open=(LTOAL13|2,1)(LTOAM13|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Open_UiHelperSub_Reads(), '>', ' '), 'Open_UiHelperSub_Reads');
        GlobalLanguage(1033);
    end;

    local procedure Lit_Pinned(): Text
    var
        Row: Record "LT OA Lit Row";
        Card: TestPage "LT OA Lit Card";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_EditableFalse(): Text
    var
        Row: Record "LT OA Lit Row 2";
        Card: TestPage "LT OA Lit Card 2";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_PageCaption(): Text
    var
        Row: Record "LT OA Lit Row 3";
        Card: TestPage "LT OA Lit Card 3";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_EmptyTable(): Text
    var
        Row: Record "LT OA Lit Row 4";
        Card: TestPage "LT OA Lit Card 4";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_TwoRows(): Text
    var
        Row: Record "LT OA Lit Row 5";
        Card: TestPage "LT OA Lit Card 5";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 2;
        Row.Insert();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_EnabledFalse(): Text
    var
        Row: Record "LT OA Lit Row 6";
        Card: TestPage "LT OA Lit Card 6";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_FlowFilter(): Text
    var
        Row: Record "LT OA Lit Row 7";
        Card: TestPage "LT OA Lit Card 7";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_ObsoletePending(): Text
    var
        Row: Record "LT OA Lit Row 8";
        Card: TestPage "LT OA Lit Card 8";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_FieldCaption(): Text
    var
        Row: Record "LT OA Lit Row 9";
        Card: TestPage "LT OA Lit Card 9";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_TableProperty(): Text
    var
        Row: Record "LT OA Lit Row 10";
        Card: TestPage "LT OA Lit Card 10";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Lit_Lang1031BeforeOpen(): Text
    var
        Row: Record "LT OA Lit Row 11";
        Card: TestPage "LT OA Lit Card 11";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        GlobalLanguage(1031);
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Open_OtherLanguageHeld(): Text
    var
        Row: Record "LT OA Lit Row 12";
        Card: TestPage "LT OA Lit Card 12";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        GlobalLanguage(1031);
        Got := 'fc=[' + Row.FieldCaption("Dimension 1") + '] ev=' + Log.Take();
        GlobalLanguage(1033);
        Log.Take();
        Card.OpenEdit();
        Got += ' open=' + Log.Take();
        Got += ' id=' + Format(Card.Id.AsInteger());
        Card.Close();
        exit(Got);
    end;

    local procedure Open_UiHelperSub(): Text
    var
        Row: Record "LT OA Lit Row 13";
        Card: TestPage "LT OA Lit Card 13";
        UiSub: Codeunit "LT OA UI Sub";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' id=' + Format(Card.Id.AsInteger());
        Card.Close();
        exit(Got);
    end;

    local procedure Open_UiHelperSub_Reads(): Text
    var
        Row: Record "LT OA Lit Row 14";
        Card: TestPage "LT OA Lit Card 14";
        UiSub: Codeunit "LT OA UI Sub";
        Got: Text;
        Log: Codeunit "LT OA Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;
}
