// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope. Tables, page and helper codeunits of "Write Collation Sends" (FilterCollationSends.al).
// BC versions: 27, 28, 29

// local object: its own key, relations and FlowFields are what the test measures
table 99812 "FC SendRow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; G; Integer) { }
        field(4; Rel; Text[20]) { TableRelation = "FC SendRow".K; }
        field(5; RelO; Text[20]) { TableRelation = "FC SendOther".K; }
        field(6; Cnt; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC SendRow" where(F = field(F)));
        }
        field(7; CntO; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC SendOther" where(F = field(F)));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: the second table of the tests
table 99813 "FC SendOther"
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

// local object: the only table with a database trigger subscriber
table 99814 "FC SendSub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; G; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its SQLTimestamp field is what the test measures
table 99815 "FC SendStamp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; Stamp; BigInteger) { SqlTimestamp = true; }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its OnInsert trigger is what the test measures
table 99816 "FC SendTrg"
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

    trigger OnInsert()
    begin
    end;
}

// local object: a page whose action and field trigger save a respelled key
page 99813 "FC SendCard"
{
    PageType = Card;
    SourceTable = "FC SendRow";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(G; Rec.G) { ApplicationArea = All; }
            field(Choose; PairNo)
            {
                ApplicationArea = All;
            }
            field(Save; SaveValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Respell();
                end;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SaveAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Respell();
                end;
            }
            action(SaveAgain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.G := 8;
                    CurrPage.SaveRecord();
                end;
            }
            action(ModifyRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.G := 9;
                    Rec.Modify();
                end;
            }
        }
    }

    var
        PairNo: Integer;
        SaveValue: Integer;

    local procedure Respell()
    begin
        if PairNo = 1 then
            Rec.K := 'Strasse'
        else
            Rec.K := 'AB ';
        CurrPage.SaveRecord();
    end;
}

codeunit 99813 "FC SendSubscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"FC SendSub" then
            exit;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
    end;
}

codeunit 99814 "FC SendEmpty"
{
    trigger OnRun()
    begin
    end;
}

codeunit 99815 "FC SendReader"
{
    trigger OnRun()
    var
        Row: Record "FC SendRow";
    begin
        if Row.FindFirst() then;
    end;
}
