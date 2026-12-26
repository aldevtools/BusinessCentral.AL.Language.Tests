// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

// local object: change the caller of the same insert without changing the row.
codeunit 68573 "REC Key Writer"
{
    EventSubscriberInstance = Manual;

    trigger OnRun()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    var
        Active: Integer;

    procedure Choose(Kind: Integer)
    begin
        Active := Kind;
    end;

    local procedure Store()
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnExplicitGuid', '', false, false)]
    local procedure ExplicitGuid(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 1 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnSubscriberHelper', '', false, false)]
    local procedure SubscriberHelper(var Source: Record "REC Key Publisher")
    begin
        Store();
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBusiness', '', false, false)]
    local procedure Business(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 3 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 4 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 5 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 6 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 7 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 8 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "REC Key Publisher"; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 9 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnBeforeValidateEvent', 'Note', false, false)]
    local procedure BeforeValidate(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; CurrFieldNo: Integer)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 10 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnAfterValidateEvent', 'Note', false, false)]
    local procedure AfterValidate(var Rec: Record "REC Key Publisher"; var xRec: Record "REC Key Publisher"; CurrFieldNo: Integer)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 11 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Item, 'OnAfterInsertEvent', '', false, false)]
    local procedure ItemInsert(var Rec: Record Item; RunTrigger: Boolean)
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 12 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC Key Publisher", 'OnSkipFlags', '', true, true)]
    local procedure SkipFlags(var Source: Record "REC Key Publisher")
    var
        Row: Record "Tenant Media";
        EmptyId: Guid;
    begin
        if Active <> 13 then
            exit;
        Row.Init();
        Row.ID := EmptyId;
        Row.Description := 'Writer';
        Row.Insert(false);
    end;
}
