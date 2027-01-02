// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope. Tables, pages, XmlPorts and subscribers of "Write Collation Send Kinds" (FilterCollationSendKinds.al).
// BC versions: 27, 28, 29

// local object: its Media field is what the test measures
table 99817 "FC SendMedia"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; M; Media) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its AutoIncrement field is what the test measures
table 99818 "FC SendAuto"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; A; Integer) { AutoIncrement = true; }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its OnBeforeInsertEvent subscriber is what the test measures
table 99819 "FC SendBefore"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its OnAfterInsertEvent subscriber is what the test measures
table 99820 "FC SendAfter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: the database insert trigger turned on for it is what the test measures
table 99821 "FC SendDbInsert"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 99817 "FC SendKindEvents"
{
    [EventSubscriber(ObjectType::Table, Database::"FC SendBefore", 'OnBeforeInsertEvent', '', false, false)]
    local procedure Before(var Rec: Record "FC SendBefore")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"FC SendAfter", 'OnAfterInsertEvent', '', false, false)]
    local procedure After(var Rec: Record "FC SendAfter")
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"FC SendDbInsert" then
            exit;
        OnDatabaseInsert := true;
    end;
}

// local object: a card page that only inserts
page 99814 "FC SendPlainCard"
{
    PageType = Card;
    SourceTable = "FC SendRow";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(F; Rec.F) { ApplicationArea = All; }
        }
    }
}

// local object: a list page on the same table, only opened
page 99816 "FC SendOwnList"
{
    PageType = List;
    SourceTable = "FC SendRow";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }
}

// local object: a page on another table
page 99815 "FC SendOtherList"
{
    PageType = List;
    SourceTable = "FC SendOther";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }
}

// local object: the platform inserts its rows (AutoSave)
xmlport 99816 "FC SendImportAuto"
{
    Direction = Import;
    Encoding = UTF8;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "FC SendRow")
            {
                XmlName = 'Row';
                fieldelement(KVal; Row.K) { }
                fieldelement(FVal; Row.F) { }
            }
        }
    }
}

// local object: a trigger inserts its rows
xmlport 99817 "FC SendImportTrg"
{
    Direction = Import;
    Encoding = UTF8;

    schema
    {
        textelement(root)
        {
            textelement(Row)
            {
                textelement(KVal) { }
                textelement(FVal)
                {
                    trigger OnAfterAssignVariable()
                    var
                        NewRow: Record "FC SendRow";
                    begin
                        NewRow.K := CopyStr(KVal, 1, 20);
                        Evaluate(NewRow.F, FVal);
                        NewRow.Insert();
                    end;
                }
            }
        }
    }
}
