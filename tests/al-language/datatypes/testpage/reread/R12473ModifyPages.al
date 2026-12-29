// Fixtures of R12473ModifyTests.al: one table per kind of modify code, a card on each, and a second page with an action.
codeunit 99971 "RVQ Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        TableNo: Integer;
        State: Text;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;

    procedure SetTable(No: Integer)
    begin
        TableNo := No;
    end;

    // Field 2 of the stored row 10000 of the table set by SetTable.
    procedure Stored(): Text
    var
        Ref: RecordRef;
        F: FieldRef;
    begin
        Ref.Open(TableNo);
        F := Ref.Field(1);
        F.SetRange(10000);
        if not Ref.FindFirst() then
            exit('<none>');
        exit(Format(Ref.Field(2).Value));
    end;

    procedure SetState(S: Text)
    begin
        State := S;
    end;

    procedure GetState(): Text
    begin
        exit(State);
    end;
}

table 99855 "RVQ A0"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99856 "RVQ A1"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('OnModify(' + Description + ',x=' + xRec.Description + ',st=' + Log.Stored() + ')');
    end;
}

table 99857 "RVQ A2"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99858 "RVQ A3"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99859 "RVQ A4"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

tableextension 99985"RVQ A4 Ext" extends "RVQ A4"
{
    trigger OnBeforeModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extBefore(' + Description + ',x=' + xRec.Description + ',st=' + Log.Stored() + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extOn(' + Description + ',st=' + Log.Stored() + ')');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extAfter(' + Description + ',st=' + Log.Stored() + ')');
    end;
}

table 99860 "RVQ A5"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99861 "RVQ A6"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99862 "RVQ A7"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('OnModify(' + Description + ',st=' + Log.Stored() + ')');
    end;
}

tableextension 99988"RVQ A7 Ext" extends "RVQ A7"
{
    trigger OnBeforeModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extBefore(st=' + Log.Stored() + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extOn(st=' + Log.Stored() + ')');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('extAfter(st=' + Log.Stored() + ')');
    end;
}

codeunit 99972"RVQ Modify Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"RVQ A2", 'OnBeforeModifyEvent', '', false, false)]
    local procedure A2Before(var Rec: Record "RVQ A2"; var xRec: Record "RVQ A2"; RunTrigger: Boolean)
    var
        Log: Codeunit "RVQ Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('subBefore(' + Rec.Description + ',x=' + xRec.Description + ',run=' + Format(RunTrigger) + ',st=' + Log.Stored() + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"RVQ A3", 'OnAfterModifyEvent', '', false, false)]
    local procedure A3After(var Rec: Record "RVQ A3"; var xRec: Record "RVQ A3"; RunTrigger: Boolean)
    var
        Log: Codeunit "RVQ Log";
    begin
        if not Rec.IsTemporary() then
            Log.Add('subAfter(' + Rec.Description + ',x=' + xRec.Description + ',run=' + Format(RunTrigger) + ',st=' + Log.Stored() + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"RVQ A7", 'OnBeforeModifyEvent', '', false, false)]
    local procedure A7Before(var Rec: Record "RVQ A7"; RunTrigger: Boolean)
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('subBefore(run=' + Format(RunTrigger) + ',st=' + Log.Stored() + ')');
    end;

    [EventSubscriber(ObjectType::Table, Database::"RVQ A7", 'OnAfterModifyEvent', '', false, false)]
    local procedure A7After(var Rec: Record "RVQ A7"; RunTrigger: Boolean)
    var
        Log: Codeunit "RVQ Log";
    begin
        Log.Add('subAfter(st=' + Log.Stored() + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure DbSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId in [Database::"RVQ A5", Database::"RVQ A7"] then
            OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DbModify(RecRef: RecordRef)
    var
        Log: Codeunit "RVQ Log";
    begin
        if RecRef.Number in [Database::"RVQ A5", Database::"RVQ A7"] then
            Log.Add('database(' + Format(RecRef.Field(2).Value) + ',st=' + Log.Stored() + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure Mask(TableId: Integer; var TableTriggerMask: Integer)
    begin
        if TableId in [Database::"RVQ A6", Database::"RVQ A7"] then
            TableTriggerMask := 15;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalModify', '', false, false)]
    local procedure GlobalModify(RecRef: RecordRef; xRecRef: RecordRef)
    var
        Log: Codeunit "RVQ Log";
    begin
        if RecRef.Number in [Database::"RVQ A6", Database::"RVQ A7"] then
            Log.Add('global(' + Format(RecRef.Field(2).Value) + ',st=' + Log.Stored() + ')');
    end;
}

page 99874"RVQ A0 Card"
{
    PageType = Card;
    SourceTable = "RVQ A0";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99875"RVQ A1 Card"
{
    PageType = Card;
    SourceTable = "RVQ A1";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99876"RVQ A2 Card"
{
    PageType = Card;
    SourceTable = "RVQ A2";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99877"RVQ A3 Card"
{
    PageType = Card;
    SourceTable = "RVQ A3";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99878"RVQ A4 Card"
{
    PageType = Card;
    SourceTable = "RVQ A4";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99879"RVQ A5 Card"
{
    PageType = Card;
    SourceTable = "RVQ A5";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99880"RVQ A6 Card"
{
    PageType = Card;
    SourceTable = "RVQ A6";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99881"RVQ A7 Card"
{
    PageType = Card;
    SourceTable = "RVQ A7";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

page 99882"RVQ A7 List"
{
    PageType = List;
    SourceTable = "RVQ A7";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } } }
}

table 99863"RVQ W Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

page 99883"RVQ W"
{
    PageType = Card;
    SourceTable = "RVQ W Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } } }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RVQ Log";
                begin
                    Log.Add('ACTION(st=' + Log.Stored() + ')');
                end;
            }
        }
    }
}
