// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Fixtures of XRecNestedMatrixSidNullTests.Codeunit.al

table 80603 "LT XN7N Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Setup: Codeunit "LT XN7N Setup";
    begin
        if not Setup.Armed() then
            exit;
        Setup.Note(Rec.SystemId, xRec.SystemId);
        Rec.Val := 'mod';
        if Setup.Modifies() then
            Rec.Modify();
    end;
}

codeunit 80608 "LT XN7N Setup"
{
    SingleInstance = true;

    var
        IsArmed: Boolean;
        DoesModify: Boolean;
        Held: Guid;
        InTrigger: Guid;
        XInTrigger: Guid;

    procedure Arm(AModify: Boolean; AHeld: Guid)
    begin
        IsArmed := true;
        DoesModify := AModify;
        Held := AHeld;
        Clear(InTrigger);
        Clear(XInTrigger);
    end;

    procedure Disarm()
    begin
        IsArmed := false;
    end;

    procedure Armed(): Boolean
    begin
        exit(IsArmed);
    end;

    procedure Modifies(): Boolean
    begin
        exit(DoesModify);
    end;

    procedure Note(Id: Guid; XId: Guid)
    begin
        InTrigger := Id;
        XInTrigger := XId;
    end;

    procedure TriggerId(): Guid
    begin
        exit(InTrigger);
    end;

    procedure XTriggerId(): Guid
    begin
        exit(XInTrigger);
    end;

    procedure Name(Id: Guid): Text
    begin
        if IsNullGuid(Id) then
            exit('null');
        if Id = Held then
            exit('held');
        if Id = InTrigger then
            exit('trig');
        exit('other');
    end;
}
