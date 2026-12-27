// local object: header and line tables whose triggers, keys and subscribers are the facts under test.
table 78420 "ONH Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;
}

table 78421 "ONH Row Modify"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;

    trigger OnModify()
    begin
    end;
}

table 78422 "ONH Row Sub"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;
}

table 78423 "ONH Row Ext"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;
}

tableextension 78420 "ONH Row TabExt" extends "ONH Row Ext"
{
    trigger OnBeforeInsert()
    begin
    end;
}

table 78424 "ONH Row Kind"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
        field(3; Kind; Integer) { }
    }
    keys { key(PK; "No.", Kind) { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;
}

table 78425 "ONH Row FieldVal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
        field(3; Kind; Integer)
        {
            trigger OnValidate()
            begin
            end;
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := 'AUTO1';
    end;
}

table 78426 "ONH Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Code Field"; Code[20]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

page 78440 "ONH Lines"
{
    PageType = ListPart;
    SourceTable = "ONH Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(EntryNo; Rec."Entry No.") { ApplicationArea = All; } } } }
}

page 78441 "ONH Lines Trigger"
{
    PageType = ListPart;
    SourceTable = "ONH Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(EntryNo; Rec."Entry No.") { ApplicationArea = All; } } } }
    trigger OnAfterGetRecord()
    begin
    end;
}

page 78442 "ONH Lines Ext"
{
    PageType = ListPart;
    SourceTable = "ONH Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(EntryNo; Rec."Entry No.") { ApplicationArea = All; } } } }
}

pageextension 78440 "ONH Lines PageExt" extends "ONH Lines Ext"
{
    trigger OnAfterGetCurrRecord()
    begin
    end;
}

page 78443 "ONH Lines Sub"
{
    PageType = ListPart;
    SourceTable = "ONH Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(EntryNo; Rec."Entry No.") { ApplicationArea = All; } } } }
}

page 78444 "ONH Lines Sorted"
{
    PageType = ListPart;
    SourceTable = "ONH Line";
    SourceTableView = sorting("Entry No.") order(descending);
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(EntryNo; Rec."Entry No.") { ApplicationArea = All; } } } }
}

codeunit 78663 "ONH Shape Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"ONH Doc PageSub", 'OnInsertRecordEvent', '', false, false)]
    local procedure OnInsertRecordOfDoc(var Rec: Record "ONH Row"; BelowxRec: Boolean; var xRec: Record "ONH Row"; var AllowInsert: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"ONH Doc PageSub Part", 'OnInsertRecordEvent', '', false, false)]
    local procedure OnInsertRecordOfDocPart(var Rec: Record "ONH Row"; BelowxRec: Boolean; var xRec: Record "ONH Row"; var AllowInsert: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"ONH Row Sub", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertOfRow(var Rec: Record "ONH Row Sub"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"ONH Lines Sub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurrOfLines(var Rec: Record "ONH Line")
    begin
    end;
}
