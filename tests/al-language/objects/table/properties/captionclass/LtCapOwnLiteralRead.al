// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own objects of this file
// A literal CaptionClass of a table field: a step between the open and the caption reads.
// Each assert names its cell. A cell is one shape with its own table, page or CaptionClass text, so that the
// session's caption cache of one cell does not answer another.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97827 "LT OB Log"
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
        if not CaptionArea.StartsWith('LTOB') then
            exit;
        Calls += '(' + CaptionArea + '|' + CaptionExpr + ')';
        Caption := 'R[' + CaptionExpr + ']';
        Resolved := true;
    end;
}

table 97834 "LT OB Lit Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL14,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM14,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97836 "LT OB Lit Card"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row";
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

table 97835 "LT OB Lit Row 2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL15,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM15,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97837 "LT OB Lit Card 2"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 2";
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

table 97836 "LT OB Lit Row 3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL16,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM16,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97838 "LT OB Lit Card 3"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 3";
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

table 97837 "LT OB Lit Row 4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL17,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM17,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97839 "LT OB Lit Card 4"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 4";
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

table 97838 "LT OB Lit Row 5"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL18,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM18,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97840 "LT OB Lit Card 5"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 5";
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

table 97839 "LT OB Lit Row 6"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL19,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM19,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97841 "LT OB Lit Card 6"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 6";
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

codeunit 97831 "LT OB Manual"
{
    EventSubscriberInstance = Manual;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
    end;
}

table 97840 "LT OB Lit Row 7"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL20,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM20,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97842 "LT OB Lit Card 7"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 7";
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

table 97841 "LT OB Lit Row 8"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL21,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM21,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97843 "LT OB Lit Card 8"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 8";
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

table 97842 "LT OB Lit Row 9"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'LTOBL22,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'LTOBM22,2,1'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97844 "LT OB Lit Card 9"
{
    PageType = Card;
    SourceTable = "LT OB Lit Row 9";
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

codeunit 97832 "LT CapOwn Literal Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LiteralClassCard_StepBeforeRead_ReadsKeepTheTextOfTheOpen()
    begin
        Assert.AreEqual('open=(LTOBL14|2,1)(LTOBM14|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_NextBeforeFirst(), '>', ' '), 'Read_NextBeforeFirst');
        Assert.AreEqual('open=(LTOBL15|2,1)(LTOBM15|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_NextBetween(), '>', ' '), 'Read_NextBetween');
        Assert.AreEqual('open=(LTOBL16|2,1)(LTOBM16|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_FailedSetValue(), '>', ' '), 'Read_FailedSetValue');
        Assert.AreEqual('open=(LTOBL17|2,1)(LTOBM17|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_SetValueBeforeFirst(), '>', ' '), 'Read_SetValueBeforeFirst');
        Assert.AreEqual('open=(LTOBL18|2,1)(LTOBM18|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_Filter(), '>', ' '), 'Read_Filter');
        Assert.AreEqual('open=(LTOBL19|2,1)(LTOBM19|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_Lang1031AfterOpen(), '>', ' '), 'Read_Lang1031AfterOpen');
        Assert.AreEqual('open=(LTOBL20|2,1)(LTOBM20|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_BindAfterOpen(), '>', ' '), 'Read_BindAfterOpen');
        Assert.AreEqual('open=(LTOBL21|2,1)(LTOBM21|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_SelectLatestVersion(), '>', ' '), 'Read_SelectLatestVersion');
        Assert.AreEqual('open=(LTOBL22|2,1)(LTOBM22|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Read_Next2Rows(), '>', ' '), 'Read_Next2Rows');
        GlobalLanguage(1033);
    end;

    local procedure Read_NextBeforeFirst(): Text
    var
        Row: Record "LT OB Lit Row";
        Card: TestPage "LT OB Lit Card";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Card.Next();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_NextBetween(): Text
    var
        Row: Record "LT OB Lit Row 2";
        Card: TestPage "LT OB Lit Card 2";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Next();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_FailedSetValue(): Text
    var
        Row: Record "LT OB Lit Row 3";
        Card: TestPage "LT OB Lit Card 3";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        asserterror Card."Dimension 1".SetValue('abc');
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_SetValueBeforeFirst(): Text
    var
        Row: Record "LT OB Lit Row 4";
        Card: TestPage "LT OB Lit Card 4";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Card."Dimension 1".SetValue(5);
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_Filter(): Text
    var
        Row: Record "LT OB Lit Row 5";
        Card: TestPage "LT OB Lit Card 5";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        Card.Filter.SetFilter(Id, '1');
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_Lang1031AfterOpen(): Text
    var
        Row: Record "LT OB Lit Row 6";
        Card: TestPage "LT OB Lit Card 6";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        GlobalLanguage(1031);
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_BindAfterOpen(): Text
    var
        Row: Record "LT OB Lit Row 7";
        Card: TestPage "LT OB Lit Card 7";
        Manual: Codeunit "LT OB Manual";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        BindSubscription(Manual);
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_SelectLatestVersion(): Text
    var
        Row: Record "LT OB Lit Row 8";
        Card: TestPage "LT OB Lit Card 8";
        Got: Text;
        Log: Codeunit "LT OB Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        SelectLatestVersion();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;

    local procedure Read_Next2Rows(): Text
    var
        Row: Record "LT OB Lit Row 9";
        Card: TestPage "LT OB Lit Card 9";
        Got: Text;
        Log: Codeunit "LT OB Log";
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
        Card.Next();
        Got += ' r1=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + Card."Dimension 1".Caption() + '] ev=' + Log.Take();
        Card.Close();
        exit(Got);
    end;
}
