// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler over a TableRelation with where().
// Fixtures used: Probe Observer (codeunit 69160); own tables 67720-67724, table extension 67720, pages 67759-67766, codeunit 67255
// local object: the relations, the lookup lists and the host shapes are what the cells vary
// Area: Lookup() over where() (al-runner issues 12007 and 12329).
// Result (BC 27.5, 28.5, 29.0 agree):
//   subpage: both where() conditions apply; OK writes the picked row, return and Cancel keep the value; a handler cannot
//     read "Item No." of the list (with or without where()), nor "Code" read first (without where()).
//   card: a two-condition where() lists the rows both keep; a row added with New on a one-condition where() is written on OK and
//     return.
//   variable control with where(field()): lists the host item rows, does not open on the held value.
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

    // CLAIM: A handler of a lookup opened from a subpage cannot read "Item No." of the list, with two conditions.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesTwoConditionsFieldRead_RaisesFieldNotFound()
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
        if Try_LinesTwoConditionsFieldRead_RaisesFieldNotFound(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.BaseVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesTwoConditionsFieldRead_RaisesFieldNotFound', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_LinesTwoConditionsFieldRead_RaisesFieldNotFound', 'before= outcome=The field with field id 792649675 is not found on the page. value= open caption=Select ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesTwoConditionsFieldRead_RaisesFieldNotFound(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.BaseVariant.Lookup();
    end;

    // CLAIM: A handler of a lookup opened from a subpage cannot read "Item No." of the list, with no where().
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_LinesNoWhereFieldRead_RaisesFieldNotFound()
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
        if Try_LinesNoWhereFieldRead_RaisesFieldNotFound(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.NoWhereVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesNoWhereFieldRead_RaisesFieldNotFound', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_LinesNoWhereFieldRead_RaisesFieldNotFound', 'before= outcome=The field with field id 792649675 is not found on the page. value= open caption=Select ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesNoWhereFieldRead_RaisesFieldNotFound(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    // CLAIM: A handler of a lookup opened from a subpage cannot read Code either, read first.
    [Test]
    [HandlerFunctions('ReadCodeFirst')]
    procedure TestField_Lookup_LinesNoWhereCodeRead_RaisesFieldNotFound()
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
        if Try_LinesNoWhereCodeRead_RaisesFieldNotFound(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Lines.NoWhereVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_LinesNoWhereCodeRead_RaisesFieldNotFound', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_LinesNoWhereCodeRead_RaisesFieldNotFound', 'before= outcome=The field with field id 885473626 is not found on the page. value= open first=Yes ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesNoWhereCodeRead_RaisesFieldNotFound(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    // CLAIM: On a card the two-condition lookup lists the two rows both conditions keep and a return writes the last one.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_CardExtField_ListsRowsBothConditionsKeep()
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
        if Try_CardExtField_ListsRowsBothConditionsKeep(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VLWVariant.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_CardExtField_ListsRowsBothConditionsKeep', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_CardExtField_ListsRowsBothConditionsKeep', 'before= outcome=ok value=V2 open caption=Select - VLW Variants row=I1/V1 row=I1/V2 ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_CardExtField_ListsRowsBothConditionsKeep(var P: TestPage "VLW Line Card")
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
        Observer.Expect('TestField_Lookup_NewRowOk_WritesIt', 'before= outcome=ok value=BOX item=I1 units=I1/BOX;I1/PCS;I2/PAL;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_NewRowOk_WritesIt(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: A row added with New on a where() lookup list whose handler returns is written to the field.
    [Test]
    [HandlerFunctions('NewReturn')]
    procedure TestField_Lookup_NewRowReturn_WritesIt()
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
        if Try_NewRowReturn_WritesIt(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Unit.Value();
        Extra := ' units=' + Units();
        P.Close();
        Observer.Observe('TestField_Lookup_NewRowReturn_WritesIt', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_NewRowReturn_WritesIt', 'before= outcome=ok value=BOX item=I1 units=I1/BOX;I1/PCS;I2/PAL;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_NewRowReturn_WritesIt(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: Cancel after New keeps the field blank and the added row stays in the table.
    [Test]
    [HandlerFunctions('NewCancel')]
    procedure TestField_Lookup_NewRowCancel_KeepsBlankAndRow()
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
        if Try_NewRowCancel_KeepsBlankAndRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.Unit.Value();
        Extra := ' units=' + Units();
        P.Close();
        Observer.Observe('TestField_Lookup_NewRowCancel_KeepsBlankAndRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_NewRowCancel_KeepsBlankAndRow', 'before= outcome=ok value= item=I1 units=I1/BOX;I1/PCS;I2/PAL;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_NewRowCancel_KeepsBlankAndRow(var P: TestPage "VLW Item Card")
    begin
        P.Unit.Lookup();
    end;

    // CLAIM: On a plain card a where() variable lookup lists the host item rows and a return writes the last one.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_PlainBlankWalkReturn_WritesLastItemRow()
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
        if Try_PlainBlankWalkReturn_WritesLastItemRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainBlankWalkReturn_WritesLastItemRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_PlainBlankWalkReturn_WritesLastItemRow', 'before= outcome=ok value=V2 open caption=Select - VLW Variants row=I1/ row=I1/V1 row=I1/V2 ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PlainBlankWalkReturn_WritesLastItemRow(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a plain card a where() variable lookup over a held value opens on a row with a blank Code and a return writes the blank.
    [Test]
    [HandlerFunctions('StayVariants')]
    procedure TestField_Lookup_PlainHeldSecond_OpensOnBlankCodeRow()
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
        if Try_PlainHeldSecond_OpensOnBlankCodeRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := '';
        P.Close();
        Observer.Observe('TestField_Lookup_PlainHeldSecond_OpensOnBlankCodeRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_PlainHeldSecond_OpensOnBlankCodeRow', 'before=V2 outcome=ok value= at=I1/');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PlainHeldSecond_OpensOnBlankCodeRow(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a plain card OK on a where() variable lookup writes the picked row.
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
        Observer.Expect('TestField_Lookup_PlainLastOk_WritesRow', 'before= outcome=ok value=V2 at=V2');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PlainLastOk_WritesRow(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a plain card Cancel on a where() variable lookup keeps the value.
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
        Observer.Expect('TestField_Lookup_PlainCancel_KeepsValue', 'before=V1 outcome=ok value=V1 at=V2');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PlainCancel_KeepsValue(var P: TestPage "VLW Plain Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a card with page properties, a part and triggers a where() variable lookup lists the host item rows and a return writes the last one.
    [Test]
    [HandlerFunctions('WalkVariants')]
    procedure TestField_Lookup_PagedBlankWalkReturn_WritesLastItemRow()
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
        if Try_PagedBlankWalkReturn_WritesLastItemRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedBlankWalkReturn_WritesLastItemRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_PagedBlankWalkReturn_WritesLastItemRow', 'before= outcome=ok value=V2 open caption=Select - VLW Variants row=I1/ row=I1/V1 row=I1/V2  validated=<V2>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PagedBlankWalkReturn_WritesLastItemRow(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a card with page properties, a part and triggers a where() variable lookup over a held value opens on a row with a blank Code and a return writes the blank.
    [Test]
    [HandlerFunctions('StayVariants')]
    procedure TestField_Lookup_PagedHeldSecond_OpensOnBlankCodeRow()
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
        if Try_PagedHeldSecond_OpensOnBlankCodeRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText().Replace('with ID = ', 'with field id ');
        Value := P.VariantCode.Value();
        Extra := ' validated=' + P.Validated.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PagedHeldSecond_OpensOnBlankCodeRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' ' + Seen + Extra);
        Observer.Expect('TestField_Lookup_PagedHeldSecond_OpensOnBlankCodeRow', 'before=V2 outcome=ok value= at=I1/ validated=<V2><>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PagedHeldSecond_OpensOnBlankCodeRow(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a card with page properties, a part and triggers OK on a where() variable lookup writes the picked row.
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
        Observer.Expect('TestField_Lookup_PagedLastOk_WritesRow', 'before= outcome=ok value=V2 at=V2 validated=<V2>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PagedLastOk_WritesRow(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: On a card with page properties, a part and triggers Cancel on a where() variable lookup keeps the value.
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
        Observer.Expect('TestField_Lookup_PagedCancel_KeepsValue', 'before=V1 outcome=ok value=V1 at=V2 validated=<V1>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_PagedCancel_KeepsValue(var P: TestPage "VLW Plan")
    begin
        P.VariantCode.Lookup();
    end;

    // CLAIM: A two-condition lookup from a subpage lists two rows.
    [Test]
    [HandlerFunctions('CountOnly')]
    procedure TestField_Lookup_LinesTwoConditions_ListsTwoRows()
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
        if Try_LinesTwoConditions_ListsTwoRows(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesTwoConditions_ListsTwoRows', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesTwoConditions_ListsTwoRows', 'before= outcome=ok value= saved=/ rows=2 caption=Select');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesTwoConditions_ListsTwoRows(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Last and OK in a two-condition lookup from a subpage writes V2.
    [Test]
    [HandlerFunctions('PickLast')]
    procedure TestField_Lookup_LinesPickLastOk_WritesLastKeptRow()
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
        if Try_LinesPickLastOk_WritesLastKeptRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesPickLastOk_WritesLastKeptRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesPickLastOk_WritesLastKeptRow', 'before= outcome=ok value=V2 saved=V2/ last=Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesPickLastOk_WritesLastKeptRow(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: First and OK in a two-condition lookup from a subpage writes V1, not the blank row.
    [Test]
    [HandlerFunctions('PickFirst')]
    procedure TestField_Lookup_LinesPickFirstOk_WritesFirstKeptRow()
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
        if Try_LinesPickFirstOk_WritesFirstKeptRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesPickFirstOk_WritesFirstKeptRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesPickFirstOk_WritesFirstKeptRow', 'before=V2 outcome=ok value=V1 saved=V1/ first=Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesPickFirstOk_WritesFirstKeptRow(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: A handler that moves and returns from a subpage lookup keeps the value.
    [Test]
    [HandlerFunctions('LastOnly')]
    procedure TestField_Lookup_LinesLastReturn_KeepsValue()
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
        if Try_LinesLastReturn_KeepsValue(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesLastReturn_KeepsValue', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesLastReturn_KeepsValue', 'before=V1 outcome=ok value=V1 saved=V1/ last=Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesLastReturn_KeepsValue(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: Cancel in a subpage lookup keeps the value.
    [Test]
    [HandlerFunctions('LastCancel')]
    procedure TestField_Lookup_LinesLastCancel_KeepsValue()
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
        if Try_LinesLastCancel_KeepsValue(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.VLWVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesLastCancel_KeepsValue', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesLastCancel_KeepsValue', 'before=V1 outcome=ok value=V1 saved=V1/ last=Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesLastCancel_KeepsValue(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.VLWVariant.Lookup();
    end;

    // CLAIM: A lookup from a subpage without where() lists all four rows.
    [Test]
    [HandlerFunctions('CountOnly')]
    procedure TestField_Lookup_LinesNoWhere_ListsFourRows()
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
        if Try_LinesNoWhere_ListsFourRows(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.NoWhereVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesNoWhere_ListsFourRows', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesNoWhere_ListsFourRows', 'before= outcome=ok value= saved=/ rows=4 caption=Select');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesNoWhere_ListsFourRows(var P: TestPage "VLW Doc Page")
    begin
        P.Lines.NoWhereVariant.Lookup();
    end;

    // CLAIM: Last and OK in a lookup from a subpage without where() writes the last row.
    [Test]
    [HandlerFunctions('PickLast')]
    procedure TestField_Lookup_LinesNoWherePickLastOk_WritesLastRow()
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
        if Try_LinesNoWherePickLastOk_WritesLastRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Lines.NoWhereVariant.Value();
        P.Close();
        Line.Get('D1', 10000);
        Observer.Observe('TestField_Lookup_LinesNoWherePickLastOk_WritesLastRow', 'before=' + Before + ' outcome=' + Outcome + ' value=' + Value + ' saved=' + Line."VLW Variant" + '/' + Line."No Where Variant" + ' ' + Seen);
        Observer.Expect('TestField_Lookup_LinesNoWherePickLastOk_WritesLastRow', 'before= outcome=ok value=V3 saved=/V3 last=Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try_LinesNoWherePickLastOk_WritesLastRow(var P: TestPage "VLW Doc Page")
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
    procedure ReadCodeFirst(var L: TestPage "VLW Variants")
    begin
        Seen += 'open ';
        Seen += 'first=' + Format(L.First()) + ' ';
        Seen += 'code=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure StayVariants(var L: TestPage "VLW Variants")
    begin
        Seen += 'at=' + L."Item No.".Value() + '/' + L."Code".Value();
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
    begin
        Seen += 'last=' + Format(L.Last());
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickFirst(var L: TestPage "VLW Variants")
    begin
        Seen += 'first=' + Format(L.First());
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure LastOnly(var L: TestPage "VLW Variants")
    begin
        Seen += 'last=' + Format(L.Last());
    end;

    [ModalPageHandler]
    procedure LastCancel(var L: TestPage "VLW Variants")
    begin
        Seen += 'last=' + Format(L.Last());
        L.Cancel().Invoke();
    end;
}
