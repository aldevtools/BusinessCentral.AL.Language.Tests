// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler over a TableRelation with where().
// Fixtures used: Probe Observer (codeunit 69160); own tables 67720-67724, table extension 67720, pages 67759-67766, codeunit 67255
// local object: the relations, the lookup lists and the host shapes are what the cells vary
// Area: Lookup() over where(): two conditions on a subpage field, a row added in the list (al-runner issue 12007), and a
//   page variable control (al-runner issue 12329).
// BC versions: 27, 28, 29

table 67720 "VLW Variant"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLW Variants";

    fields
    {
        field(1; "Item No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}

table 67721 "VLW Doc Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; "Item No."; Code[10]) { DataClassification = SystemMetadata; }
        field(4; "Base Variant"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "VLW Variant"."Code" where("Item No." = field("Item No."), "Code" = filter(<> ''));
        }
        field(5; "No Where Variant"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "VLW Variant"."Code";
        }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 67722 "VLW Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 67724 "VLW Unit"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLW Units";

    fields
    {
        field(1; "Item No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", "Code") { Clustered = true; }
    }
}

table 67723 "VLW Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Unit; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "VLW Unit"."Code" where("Item No." = field("No."));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 67720 "VLW Doc Line Ext" extends "VLW Doc Line"
{
    fields
    {
        field(67720; "VLW Variant"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "VLW Variant"."Code" where("Item No." = field("Item No."), "Code" = filter(<> ''));
        }
        field(67721; "VLW Variant One"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "VLW Variant"."Code" where("Item No." = field("Item No."));
        }
    }
}

page 67759 "VLW Variants"
{
    PageType = List;
    SourceTable = "VLW Variant";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 67760 "VLW Units"
{
    PageType = List;
    SourceTable = "VLW Unit";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 67761 "VLW Doc Lines"
{
    PageType = ListPart;
    SourceTable = "VLW Doc Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(VLWVariant; Rec."VLW Variant") { ApplicationArea = All; }
                field(VLWVariantOne; Rec."VLW Variant One") { ApplicationArea = All; }
                field(BaseVariant; Rec."Base Variant") { ApplicationArea = All; }
                field(NoWhereVariant; Rec."No Where Variant") { ApplicationArea = All; }
            }
        }
    }
}

page 67762 "VLW Doc Page"
{
    PageType = Document;
    SourceTable = "VLW Doc";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "VLW Doc Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 67766 "VLW Line Card"
{
    PageType = Card;
    SourceTable = "VLW Doc Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Item No."; Rec."Item No.") { ApplicationArea = All; }
            field(VLWVariant; Rec."VLW Variant") { ApplicationArea = All; }
        }
    }
}

page 67763 "VLW Item Card"
{
    PageType = Card;
    SourceTable = "VLW Item";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Unit; Rec.Unit) { ApplicationArea = All; }
        }
    }
}

page 67764 "VLW Plain Plan"
{
    PageType = Card;
    SourceTable = "VLW Item";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(VariantCode; VariantCode)
            {
                ApplicationArea = All;
                TableRelation = "VLW Variant"."Code" where("Item No." = field("No."));
            }
        }
    }

    var
        VariantCode: Code[10];
}

page 67765 "VLW Plan"
{
    PageType = Card;
    SourceTable = "VLW Item";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    DataCaptionExpression = Rec."No.";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(VariantCode; VariantCode)
            {
                ApplicationArea = All;
                TableRelation = "VLW Variant"."Code" where("Item No." = field("No."));

                trigger OnValidate()
                begin
                    Validated += '<' + VariantCode + '>';
                end;
            }
            field(Validated; Validated) { ApplicationArea = All; }
            part(Lines; "VLW Doc Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        VariantCode: Code[10];
        Validated: Text;
}

codeunit 67255 "VLW Lookup Where Shapes"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;

    local procedure Initialize()
    var
        Variant: Record "VLW Variant";
        Line: Record "VLW Doc Line";
        Doc: Record "VLW Doc";
        Item: Record "VLW Item";
        Unit: Record "VLW Unit";
    begin
        Variant.DeleteAll();
        Line.DeleteAll();
        Doc.DeleteAll();
        Item.DeleteAll();
        Unit.DeleteAll();
        AddVariant('I1', '');
        AddVariant('I1', 'V1');
        AddVariant('I1', 'V2');
        AddVariant('I2', 'V3');
        AddUnit('I1', 'PCS');
        AddUnit('I2', 'PAL');
        Item."No." := 'I1';
        Item.Insert();
        Doc."No." := 'D1';
        Doc.Insert();
        Line."Doc No." := 'D1';
        Line."Line No." := 10000;
        Line."Item No." := 'I1';
        Line.Insert();
        Clear(Observer);
        Seen := '';
    end;

    local procedure AddVariant(ItemNo: Code[10]; NewCode: Code[10])
    var
        Variant: Record "VLW Variant";
    begin
        Variant."Item No." := ItemNo;
        Variant."Code" := NewCode;
        Variant.Insert();
    end;

    local procedure AddUnit(ItemNo: Code[10]; NewCode: Code[10])
    var
        Unit: Record "VLW Unit";
    begin
        Unit."Item No." := ItemNo;
        Unit."Code" := NewCode;
        Unit.Insert();
    end;

    local procedure HoldOnLine(Held: Code[10])
    var
        Line: Record "VLW Doc Line";
    begin
        Line.Get('D1', 10000);
        Line."VLW Variant" := Held;
        Line.Modify();
    end;

    local procedure Units(): Text
    var
        Unit: Record "VLW Unit";
        Result: Text;
    begin
        if Unit.FindSet() then
            repeat
                Result += Unit."Item No." + '/' + Unit."Code" + ';';
            until Unit.Next() = 0;
        exit(Result);
    end;

    // CLAIM: A where() relation with field() and filter() on a subpage field lists the rows both conditions keep.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesBlankWalk_ListsItemVariants()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesBlankWalk_ListsItemVariants(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesBlankWalk_ListsItemVariants', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesBlankWalk_ListsItemVariants(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: The list of a two-condition where() relation opens on the row holding the field value.
    [Test]
    [HandlerFunctions('StayVariants')]
    procedure TestField_Lookup_LinesHeldSecond_OpensOnRow()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        HoldOnLine('V2');
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesHeldSecond_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesHeldSecond_OpensOnRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesHeldSecond_OpensOnRow(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: OK on a two-condition where() lookup of a subpage field writes the picked row.
    [Test]
    [HandlerFunctions('LastOkVariants')]
    procedure TestField_Lookup_LinesLastOk_WritesRow()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesLastOk_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesLastOk_WritesRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesLastOk_WritesRow(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Cancel on a two-condition where() lookup of a subpage field keeps the value.
    [Test]
    [HandlerFunctions('CancelVariants')]
    procedure TestField_Lookup_LinesCancel_KeepsValue()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        HoldOnLine('V1');
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesCancel_KeepsValue(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesCancel_KeepsValue', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesCancel_KeepsValue(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: A handler that returns after moving writes or keeps the subpage field value.
    [Test]
    [HandlerFunctions('SecondVariants')]
    procedure TestField_Lookup_LinesReturnOnSecond_WritesRow()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesReturnOnSecond_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesReturnOnSecond_WritesRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesReturnOnSecond_WritesRow(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: The same subpage extension field with one where() condition.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesOneConditionExtField_Outcome()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariantOne.Value();
        ClearLastError();
        Commit();
        if Try_LinesOneConditionExtField_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.VLWVariantOne.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesOneConditionExtField_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesOneConditionExtField_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariantOne.Lookup();
    end;

    // CLAIM: The same two conditions on a field of the table itself.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesTwoConditionsBaseField_Outcome()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.BaseVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesTwoConditionsBaseField_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.BaseVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesTwoConditionsBaseField_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesTwoConditionsBaseField_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.BaseVariant.Lookup();
    end;

    // CLAIM: A relation without where() on a subpage field.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesNoWhere_Outcome()
    var
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.NoWhereVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesNoWhere_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.NoWhereVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesNoWhere_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesNoWhere_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    // CLAIM: The two-condition extension field on a card, not on a subpage.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_CardExtField_Outcome()
    var
        P: TestPage "VLW Line Card";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        Before := P.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_CardExtField_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_CardExtField_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_CardExtField_Outcome(var P: TestPage "VLW Line Card")
    begin
        P.VLWVariant.Lookup();
    end;

    // CLAIM: A row added with New on a where() lookup list and picked with OK is written to the field.
    [Test]
    [HandlerFunctions('NewOk')]
    procedure TestField_Lookup_NewRowOk_WritesIt()
    var
        P: TestPage "VLW Item Card";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        Before := P.Unit.Value();
        ClearLastError();
        Commit();
        if Try_NewRowOk_WritesIt(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Unit.Value();
        Extra := ' units=' + Units();
        P.Close();
        Observer.Observe('TestField_Lookup_NewRowOk_WritesIt', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_NewRowOk_WritesIt(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: A row added with New on a where() lookup list whose handler returns.
    [Test]
    [HandlerFunctions('NewReturn')]
    procedure TestField_Lookup_NewRowReturn_Outcome()
    var
        P: TestPage "VLW Item Card";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        Before := P.Unit.Value();
        ClearLastError();
        Commit();
        if Try_NewRowReturn_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Unit.Value();
        Extra := ' units=' + Units();
        P.Close();
        Observer.Observe('TestField_Lookup_NewRowReturn_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_NewRowReturn_Outcome(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: A row added with New on a where() lookup list closed with Cancel.
    [Test]
    [HandlerFunctions('NewCancel')]
    procedure TestField_Lookup_NewRowCancel_Outcome()
    var
        P: TestPage "VLW Item Card";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        Before := P.Unit.Value();
        ClearLastError();
        Commit();
        if Try_NewRowCancel_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Unit.Value();
        Extra := ' units=' + Units();
        P.Close();
        Observer.Observe('TestField_Lookup_NewRowCancel_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_NewRowCancel_Outcome(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: A where() relation on a page variable control lists the rows of the host item.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_PlainBlankWalk_ListsItemVariants()
    var
        P: TestPage "VLW Plain Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();

        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PlainBlankWalk_ListsItemVariants(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainBlankWalk_ListsItemVariants', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PlainBlankWalk_ListsItemVariants(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: The where() lookup of a page variable control opens on the row holding the variable value.
    [Test]
    [HandlerFunctions('StayVariants')]
    procedure TestField_Lookup_PlainHeldSecond_OpensOnRow()
    var
        P: TestPage "VLW Plain Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.VariantCode.SetValue('V2');
        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PlainHeldSecond_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainHeldSecond_OpensOnRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PlainHeldSecond_OpensOnRow(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: OK on the where() lookup of a page variable control writes the picked row.
    [Test]
    [HandlerFunctions('LastOkVariants')]
    procedure TestField_Lookup_PlainLastOk_WritesRow()
    var
        P: TestPage "VLW Plain Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();

        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PlainLastOk_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainLastOk_WritesRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PlainLastOk_WritesRow(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: Cancel on the where() lookup of a page variable control keeps the variable value.
    [Test]
    [HandlerFunctions('CancelVariants')]
    procedure TestField_Lookup_PlainCancel_KeepsValue()
    var
        P: TestPage "VLW Plain Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.VariantCode.SetValue('V1');
        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PlainCancel_KeepsValue(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainCancel_KeepsValue', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PlainCancel_KeepsValue(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: A where() relation on a page variable control lists the rows of the host item.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_PagedBlankWalk_ListsItemVariants()
    var
        P: TestPage "VLW Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();

        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PagedBlankWalk_ListsItemVariants(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedBlankWalk_ListsItemVariants', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PagedBlankWalk_ListsItemVariants(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: The where() lookup of a page variable control opens on the row holding the variable value.
    [Test]
    [HandlerFunctions('StayVariants')]
    procedure TestField_Lookup_PagedHeldSecond_OpensOnRow()
    var
        P: TestPage "VLW Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.VariantCode.SetValue('V2');
        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PagedHeldSecond_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedHeldSecond_OpensOnRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PagedHeldSecond_OpensOnRow(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: OK on the where() lookup of a page variable control writes the picked row.
    [Test]
    [HandlerFunctions('LastOkVariants')]
    procedure TestField_Lookup_PagedLastOk_WritesRow()
    var
        P: TestPage "VLW Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();

        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PagedLastOk_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedLastOk_WritesRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PagedLastOk_WritesRow(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: Cancel on the where() lookup of a page variable control keeps the variable value.
    [Test]
    [HandlerFunctions('CancelVariants')]
    procedure TestField_Lookup_PagedCancel_KeepsValue()
    var
        P: TestPage "VLW Plan";
        Outcome: Text;
        Value: Text;
        Before: Text;
        Extra: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.VariantCode.SetValue('V1');
        Before := P.VariantCode.Value();
        ClearLastError();
        Commit();
        if Try_PagedCancel_KeepsValue(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedCancel_KeepsValue', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_PagedCancel_KeepsValue(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: The rows a two-condition lookup from a subpage lists, counted without reading a field.
    [Test]
    [HandlerFunctions('CountOnly')]
    procedure TestField_Lookup_LinesCount_ListsRows()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesCount_ListsRows(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesCount_ListsRows', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesCount_ListsRows(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Last and OK in a two-condition lookup from a subpage.
    [Test]
    [HandlerFunctions('PickLast')]
    procedure TestField_Lookup_LinesPickLastOk_Outcome()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesPickLastOk_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesPickLastOk_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesPickLastOk_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: First and OK in a two-condition lookup from a subpage.
    [Test]
    [HandlerFunctions('PickFirst')]
    procedure TestField_Lookup_LinesPickFirstOk_Outcome()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        HoldOnLine('V2');
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesPickFirstOk_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesPickFirstOk_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesPickFirstOk_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Last and return in a two-condition lookup from a subpage.
    [Test]
    [HandlerFunctions('LastOnly')]
    procedure TestField_Lookup_LinesLastReturn_Outcome()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        HoldOnLine('V1');
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesLastReturn_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesLastReturn_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesLastReturn_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Last and Cancel in a two-condition lookup from a subpage.
    [Test]
    [HandlerFunctions('LastCancel')]
    procedure TestField_Lookup_LinesLastCancel_Outcome()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        HoldOnLine('V1');
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.VLWVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesLastCancel_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesLastCancel_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesLastCancel_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: The rows a lookup from a subpage without where() lists.
    [Test]
    [HandlerFunctions('CountOnly')]
    procedure TestField_Lookup_LinesNoWhereCount_ListsRows()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.NoWhereVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesNoWhereCount_ListsRows(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.NoWhereVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesNoWhereCount_ListsRows', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesNoWhereCount_ListsRows(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    // CLAIM: Last and OK in a lookup from a subpage without where().
    [Test]
    [HandlerFunctions('PickLast')]
    procedure TestField_Lookup_LinesNoWherePickLastOk_Outcome()
    var
        Line: Record "VLW Doc Line";
        P: TestPage "VLW Doc Page";
        Outcome: Text;
        Value: Text;
        Before: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Lines.First();
        Before := P.Lines.NoWhereVariant.Value();
        ClearLastError();
        Commit();
        if Try_LinesNoWherePickLastOk_Outcome(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.NoWhereVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesNoWherePickLastOk_Outcome', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LinesNoWherePickLastOk_Outcome(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    [ModalPageHandler]
    procedure WalkVariants(var L: TestPage "VLW Variants")
    begin
        Seen += 'open caption=' + L.Caption() + ' ';
        if L.First() then
            repeat
                Seen += 'row=' + L."Item No.".Value() + '/' + L."Code".Value() + ' ';
            until not L.Next();
    end;

    [ModalPageHandler]
    procedure StayVariants(var L: TestPage "VLW Variants")
    begin
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure LastOkVariants(var L: TestPage "VLW Variants")
    begin
        L.Last();
        Seen += 'at=' + L."Code".Value();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CancelVariants(var L: TestPage "VLW Variants")
    begin
        L.Last();
        Seen += 'at=' + L."Code".Value();
        L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure SecondVariants(var L: TestPage "VLW Variants")
    begin
        L.First();
        L.Next();
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure NewOk(var L: TestPage "VLW Units")
    begin
        L.New();
        L."Code".SetValue('BOX');
        Seen += 'item=' + L."Item No.".Value();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NewReturn(var L: TestPage "VLW Units")
    begin
        L.New();
        L."Code".SetValue('BOX');
        Seen += 'item=' + L."Item No.".Value();
    end;

    [ModalPageHandler]
    procedure NewCancel(var L: TestPage "VLW Units")
    begin
        L.New();
        L."Code".SetValue('BOX');
        Seen += 'item=' + L."Item No.".Value();
        L.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure CountOnly(var L: TestPage "VLW Variants")
    var
        Rows: Integer;
    begin
        if L.First() then
            repeat
                Rows += 1;
            until not L.Next();
        Seen += 'rows=' + Format(Rows) + ' caption=' + L.Caption();
    end;

    [ModalPageHandler]
    procedure PickLast(var L: TestPage "VLW Variants")
    var
        Rows: Integer;
    begin
        Seen += 'last=' + Format(L.Last());
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickFirst(var L: TestPage "VLW Variants")
    var
        Rows: Integer;
    begin
        Seen += 'first=' + Format(L.First());
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure LastOnly(var L: TestPage "VLW Variants")
    var
        Rows: Integer;
    begin
        Seen += 'last=' + Format(L.Last());
    end;

    [ModalPageHandler]
    procedure LastCancel(var L: TestPage "VLW Variants")
    var
        Rows: Integer;
    begin
        Seen += 'last=' + Format(L.Last());
        L.Cancel().Invoke();
    end;
}
