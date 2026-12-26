// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own objects of this file
// A CaptionClass expression of a table field whose result is a text in the CaptionClass syntax: Card and List.
// Each assert names its cell. A cell is one shape with its own table, page or CaptionClass text, so that the
// session's caption cache of one cell does not answer another.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97833 "LT OC Log"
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
        if not CaptionArea.StartsWith('LTOC') then
            exit;
        Calls += '(' + CaptionArea + '|' + CaptionExpr + ')';
        Caption := 'R[' + CaptionExpr + ']';
        Resolved := true;
    end;
}

table 97843 "LT OC Ex Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dyn; Decimal) { Caption = 'Dyn Caption'; CaptionClass = DynCc(); }
    }
    keys { key(PK; Id) { Clustered = true; } }
    var
        Log: Codeunit "LT OC Log";

    local procedure DynCc(): Text
    begin
        exit(Log.GetExpr());
    end;
}

page 97845 "LT OC Ex Card"
{
    PageType = Card;
    SourceTable = "LT OC Ex Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Dyn; Rec.Dyn) { ApplicationArea = All; }
        }
    }
}

page 97846 "LT OC Ex Card 2"
{
    PageType = Card;
    SourceTable = "LT OC Ex Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Dyn; Rec.Dyn) { ApplicationArea = All; }
            }
        }
    }
}

table 97844 "LT OC Ex Row 2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Dyn; Decimal) { Caption = 'Dyn Caption'; CaptionClass = DynCc(); }
    }
    keys { key(PK; Id) { Clustered = true; } }
    var
        Log: Codeunit "LT OC Log";

    trigger OnModify()
    begin
    end;

    local procedure DynCc(): Text
    begin
        exit(Log.GetExpr());
    end;
}

page 97847 "LT OC Ex Card 3"
{
    PageType = Card;
    SourceTable = "LT OC Ex Row 2";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Dyn; Rec.Dyn) { ApplicationArea = All; }
        }
    }
}

page 97848 "LT OC Ex Card 4"
{
    PageType = Card;
    SourceTable = "LT OC Ex Row";
    UsageCategory = None;
    Caption = 'Other';
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Dyn; Rec.Dyn) { ApplicationArea = All; }
        }
    }
}

page 97849 "LT OC Ex List"
{
    PageType = List;
    SourceTable = "LT OC Ex Row";
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Dyn; Rec.Dyn) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 97834 "LT CapOwn Expression"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ExpressionCard_Open_CaptionByShape()
    begin
        Assert.AreEqual('open=(LTOCX61|2,1) cap=[R[2,1]]', DelChr(Expr_Pinned(), '>', ' '), 'Expr_Pinned');
        Assert.AreEqual('open=(LTOCX62|2,1) cap=[R[2,1]]', DelChr(Expr_OpenView(), '>', ' '), 'Expr_OpenView');
        Assert.AreEqual('open=(LTOCX63|2,1) cap=[R[2,1]]', DelChr(Expr_Group(), '>', ' '), 'Expr_Group');
        Assert.AreEqual('open=(LTOCX64|2,1) cap=[R[2,1]]', DelChr(Expr_TableTrigger(), '>', ' '), 'Expr_TableTrigger');
        Assert.AreEqual('open=(LTOCX65|2,1) cap=[R[2,1]]', DelChr(Expr_PageCaption(), '>', ' '), 'Expr_PageCaption');
        Assert.AreEqual('open=(LTOCX66|2,1) cap=[R[2,1]]', DelChr(Expr_Next(), '>', ' '), 'Expr_Next');
        Assert.AreEqual('open=(LTOCX67|2,1) cap=[R[2,1]]', DelChr(Expr_Next2Rows(), '>', ' '), 'Expr_Next2Rows');
        Assert.AreEqual('open=(LTOCX68|2,1) cap=[R[2,1]]', DelChr(Expr_Lang1031AfterOpen(), '>', ' '), 'Expr_Lang1031AfterOpen');
        Assert.AreEqual('open=(LTOCX69|2,1) cap=[R[2,1]]', DelChr(Expr_SetValue(), '>', ' '), 'Expr_SetValue');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure ExpressionList_Open_CaptionByShape()
    begin
        Assert.AreEqual('open=(LTOCY32|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Expr_ListPinned(), '>', ' '), 'Expr_ListPinned');
        Assert.AreEqual('open=(LTOCY33|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Expr_ListTwoRows(), '>', ' '), 'Expr_ListTwoRows');
        Assert.AreEqual('open=(LTOCY34|2,1) r1=[R[2,1]] ev=none r2=[R[2,1]] ev=none', DelChr(Expr_ListOpenEdit(), '>', ' '), 'Expr_ListOpenEdit');
        GlobalLanguage(1033);
    end;

    local procedure Expr_Pinned(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX61,2,1');
        Card.OpenEdit();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_OpenView(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX62,2,1');
        Card.OpenView();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_Group(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card 2";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX63,2,1');
        Card.OpenEdit();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_TableTrigger(): Text
    var
        Row: Record "LT OC Ex Row 2";
        Card: TestPage "LT OC Ex Card 3";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX64,2,1');
        Card.OpenEdit();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_PageCaption(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card 4";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX65,2,1');
        Card.OpenEdit();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_Next(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX66,2,1');
        Card.OpenEdit();
        Card.Next();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_Next2Rows(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Log.SetExpr('LTOCX67,2,1');
        Card.OpenEdit();
        Card.Next();
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_Lang1031AfterOpen(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX68,2,1');
        Card.OpenEdit();
        GlobalLanguage(1031);
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_SetValue(): Text
    var
        Row: Record "LT OC Ex Row";
        Card: TestPage "LT OC Ex Card";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCX69,2,1');
        Card.OpenEdit();
        Card.Dyn.SetValue(5);
        Got := StrSubstNo('open=%1 cap=[%2]', Log.Take(), Card.Dyn.Caption());
        Card.Close();
        exit(Got);
    end;

    local procedure Expr_ListPinned(): Text
    var
        Row: Record "LT OC Ex Row";
        List: TestPage "LT OC Ex List";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCY32,2,1');
        Log.Take();
        List.OpenView();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        List.Close();
        exit(Got);
    end;

    local procedure Expr_ListTwoRows(): Text
    var
        Row: Record "LT OC Ex Row";
        List: TestPage "LT OC Ex List";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 2;
        Row.Insert();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCY33,2,1');
        Log.Take();
        List.OpenView();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        List.Close();
        exit(Got);
    end;

    local procedure Expr_ListOpenEdit(): Text
    var
        Row: Record "LT OC Ex Row";
        List: TestPage "LT OC Ex List";
        Got: Text;
        Log: Codeunit "LT OC Log";
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetExpr('LTOCY34,2,1');
        Log.Take();
        List.OpenEdit();
        Got := 'open=' + Log.Take();
        Got += ' r1=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        Got += ' r2=[' + List.Dyn.Caption() + '] ev=' + Log.Take();
        List.Close();
        exit(Got);
    end;
}
