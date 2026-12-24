// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own objects of this file
// The caption of a literal CaptionClass field, read several times on one page with a bound subscriber.
// Each assert names its cell. A cell is one shape with its own table, page or CaptionClass text, so that the
// session's caption cache of one cell does not answer another.
// Not covered: a language change between the reads. For GlobalLanguage(1031) between read 2 and read 3 (SetValue), BC 28.5 gave
// 'Literal2#2' (a second resolution) in one local run and 'Literal1#1' in another, where an earlier cell may have left 1031 on.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

table 97845 "LT OD Lit Cap Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP35,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97850 "LT OD Lit Cap Page"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97836 "LT OD Cap Sub"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP35' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97846 "LT OD Lit Cap Row 2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP37,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97851 "LT OD Lit Cap Page 2"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 2";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97837 "LT OD Cap Sub 2"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP37' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97847 "LT OD Lit Cap Row 3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP38,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97852 "LT OD Lit Cap Page 3"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 3";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97838 "LT OD Cap Sub 3"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP38' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97848 "LT OD Lit Cap Row 4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP39,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97853 "LT OD Lit Cap Page 4"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 4";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; trigger OnValidate() begin end; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97839 "LT OD Cap Sub 4"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP39' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97849 "LT OD Lit Cap Row 5"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP40,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97854 "LT OD Lit Cap Page 5"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 5";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97841 "LT OD Cap Sub 5"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP40' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97852 "LT OD Lit Cap Row 6"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP41,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97855 "LT OD Lit Cap Page 6"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 6";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97842 "LT OD Cap Sub 6"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP41' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

table 97853 "LT OD Lit Cap Row 7"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Text[20]) { CaptionClass = 'LTODP42,Literal'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 97856 "LT OD Lit Cap Page 7"
{
    PageType = Card;
    SourceTable = "LT OD Lit Cap Row 7";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Payload; Rec.Payload) { ApplicationArea = All; }
                field(EditValue; EditValue) { ApplicationArea = All; }
            }
        }
    }
    var
        EditValue: Text[20];
}

codeunit 97843 "LT OD Cap Sub 7"
{
    EventSubscriberInstance = Manual;
    var
        Calls: Integer;

    procedure Count(): Integer
    begin
        exit(Calls);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> 'LTODP42' then
            exit;
        Calls += 1;
        Caption := CaptionExpr + Format(Calls);
        Resolved := true;
    end;
}

codeunit 97844 "LT CapOwn Field Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LiteralFieldCaption_ReadsUnderOneLanguage_UseOneResolution()
    begin
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_Pinned(), '>', ' '), 'Cap_Pinned');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_UnbindBind(), '>', ' '), 'Cap_UnbindBind');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_Unbind(), '>', ' '), 'Cap_Unbind');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_ValidatedWrite(), '>', ' '), 'Cap_ValidatedWrite');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_SetValueOwn(), '>', ' '), 'Cap_SetValueOwn');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_ValueOther(), '>', ' '), 'Cap_ValueOther');
        Assert.AreEqual('open=1 1=Literal1#1 2=Literal1#1 3=Literal1#1', DelChr(Cap_Next(), '>', ' '), 'Cap_Next');
        GlobalLanguage(1033);
    end;

    local procedure Cap_Pinned(): Text
    var
        Row: Record "LT OD Lit Cap Row";
        Pg: TestPage "LT OD Lit Cap Page";
        Subscriber: Codeunit "LT OD Cap Sub";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_UnbindBind(): Text
    var
        Row: Record "LT OD Lit Cap Row 2";
        Pg: TestPage "LT OD Lit Cap Page 2";
        Subscriber: Codeunit "LT OD Cap Sub 2";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        UnbindSubscription(Subscriber); BindSubscription(Subscriber);
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_Unbind(): Text
    var
        Row: Record "LT OD Lit Cap Row 3";
        Pg: TestPage "LT OD Lit Cap Page 3";
        Subscriber: Codeunit "LT OD Cap Sub 3";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        UnbindSubscription(Subscriber);
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_ValidatedWrite(): Text
    var
        Row: Record "LT OD Lit Cap Row 4";
        Pg: TestPage "LT OD Lit Cap Page 4";
        Subscriber: Codeunit "LT OD Cap Sub 4";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_SetValueOwn(): Text
    var
        Row: Record "LT OD Lit Cap Row 5";
        Pg: TestPage "LT OD Lit Cap Page 5";
        Subscriber: Codeunit "LT OD Cap Sub 5";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Payload.SetValue('X');
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_ValueOther(): Text
    var
        Row: Record "LT OD Lit Cap Row 6";
        Pg: TestPage "LT OD Lit Cap Page 6";
        Subscriber: Codeunit "LT OD Cap Sub 6";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        if Pg.EditValue.Value() = '' then;
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;

    local procedure Cap_Next(): Text
    var
        Row: Record "LT OD Lit Cap Row 7";
        Pg: TestPage "LT OD Lit Cap Page 7";
        Subscriber: Codeunit "LT OD Cap Sub 7";
        Got: Text;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        GlobalLanguage(1033);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        Got := 'open=' + Format(Subscriber.Count());
        Got += ' 1=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Next();
        Got += ' 2=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.EditValue.SetValue('X');
        Got += ' 3=' + Pg.Payload.Caption() + '#' + Format(Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
        exit(Got);
    end;
}
