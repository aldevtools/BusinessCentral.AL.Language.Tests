// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: the attributes, triggers and parameter lists of the procedures that hand on or get a record by value are under test.
// Probe (al-runner issue 10765): the view of a record handed by value, for calls that differ in one fact from the cells of
//   ByValueTableProcedureView.al, ByValueOwnTableLocalCopy.al, ByValueOwnTableViewFacts.al, ByValuePageProcedureView.al and
//   ByValuePagePartProcedureView.al. The area is a matrix. Each test hands the record with a filter, and (where the shape
//   allows it) on a declared secondary key without a filter:
//   - Buffer.Proc(Entry), a procedure of another table: NonDebuggable, InherentPermissions or CommitBehavior on the
//     procedure, on the codeunit's procedure that calls it and on the third table's procedure that calls it; also Obsolete
//     on the codeunit's procedure, TryFunction on the third table's, and a test method with HandlerFunctions; the call made in
//     the OnValidate, OnModify, OnDelete or OnRename trigger itself; the record as the first of two or three parameters;
//     MarkedOnly on without a mark; a record of a system table (Company) and of a virtual table (Field);
//   - Proc(Local) within one table and within one table extension: the same three attributes on the procedure and on its
//     caller; the record before a Text and a Decimal;
//   - a list page's Rec to its own local procedure, and a worksheet's Rec to Rec.Proc(Rec): the three attributes, Obsolete
//     and TryFunction on the procedure, and for the worksheet also on the page's procedure that makes the call; a CardPart over a system
//     table and over a virtual table
//     (the list's filter stands in group 0, the worksheet's in group 2, the CardPart's in group 4);
//   - a card's record with a ReadIsolation level to the card's own procedure and to its ListPart's; a card over a system table
//     and over a virtual table.
// Facts (observed on a local BC 28.5): in every cell the callee's record has the view of a fresh record (no filter, the primary
//   key, ascending, filter group 0, every row) and the field values of the caller's record.
//   Scope('OnPrem') is measured in tests/al-language-onprem/language/methods/ByValueCallFactsScope.al: a Cloud app may not call
//   such a procedure (AL0296).
// Not measured: a table extension's procedure called from elsewhere, other system tables, a second key on a page's Rec.

table 89523 "BVK Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Item Code"; Code[20]) { }
        field(3; "Company Name"; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByItem; "Item Code") { }
    }

    // Shape 1: a filter. Shape 2: a declared secondary key, no filter. Both stand on entry 1.
    procedure Prepare(var E: Record "BVK Entry"; Shape: Integer)
    begin
        if Shape = 1 then
            E.SetRange("Item Code", 'A')
        else
            E.SetCurrentKey("Item Code");
        E.Get(1);
    end;

    procedure Facts(var E: Record "BVK Entry"): Text
    begin
        exit('id=' + Format(E."Entry No.") + ' f={' + E.GetFilters() + '} n=' + Format(E.Count()) + ' key=' + E.CurrentKey()
            + ' asc=' + Format(E.Ascending()) + ' grp=' + Format(E.FilterGroup()));
    end;

    [NonDebuggable]
    local procedure CalleeNonDebuggable(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeNonDebuggable(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeNonDebuggable(E));
    end;

    [NonDebuggable]
    procedure CallerNonDebuggable(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(Plain(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    local procedure CalleeInherentPermissions(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeInherentPermissions(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeInherentPermissions(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure CallerInherentPermissions(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(Plain(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure CalleeCommitBehavior(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeCommitBehavior(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeCommitBehavior(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure CallerCommitBehavior(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(Plain(E));
    end;

    local procedure Plain(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    local procedure First(E: Record "BVK Entry"; Tag: Text; Amount: Decimal): Text
    begin
        exit(Tag + ' ' + Format(Amount) + ' ' + Facts(E));
    end;

    procedure ToFirst(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(First(E, 'tag', 2));
    end;

    [NonDebuggable]
    procedure RowNonDebuggable(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure RowInherentPermissions(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure RowCommitBehavior(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    procedure RowObsolete(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    [TryFunction]
    procedure RowTryFunction(E: Record "BVK Entry"; var Result: Text)
    begin
        Result := Facts(E);
    end;

    procedure RowPlain(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;
}

tableextension 89524 "BVK Entry Ext" extends "BVK Entry"
{
    [NonDebuggable]
    local procedure CalleeNonDebuggableX(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeNonDebuggableX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeNonDebuggableX(E));
    end;

    [NonDebuggable]
    procedure CallerNonDebuggableX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(PlainX(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    local procedure CalleeInherentPermissionsX(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeInherentPermissionsX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeInherentPermissionsX(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure CallerInherentPermissionsX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(PlainX(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure CalleeCommitBehaviorX(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    procedure ToCalleeCommitBehaviorX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(CalleeCommitBehaviorX(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure CallerCommitBehaviorX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(PlainX(E));
    end;

    local procedure PlainX(E: Record "BVK Entry"): Text
    begin
        exit(Facts(E));
    end;

    local procedure FirstX(E: Record "BVK Entry"; Tag: Text; Amount: Decimal): Text
    begin
        exit(Tag + ' ' + Format(Amount) + ' ' + Facts(E));
    end;

    procedure ToFirstX(Shape: Integer): Text
    var
        E: Record "BVK Entry";
    begin
        Prepare(E, Shape);
        exit(FirstX(E, 'tag', 2));
    end;
}

table 89525 "BVK Buffer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    [NonDebuggable]
    procedure OfNonDebuggable(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure OfInherentPermissions(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure OfCommitBehavior(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    procedure OfPlain(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    procedure OfFirstOfTwo(E: Record "BVK Entry"; Qty: Integer): Text
    begin
        exit(Format(Qty) + ' ' + E.Facts(E));
    end;

    procedure OfFirstOfThree(E: Record "BVK Entry"; var Result: Text; Tag: Code[10])
    begin
        Result := Tag + ' ' + E.Facts(E);
    end;

    procedure OfCompany(C: Record Company): Text
    begin
        exit('named=' + Format(C.Name <> '') + ' f={' + C.GetFilters() + '} empty=' + Format(C.IsEmpty()) + ' key=' + C.CurrentKey()
            + ' asc=' + Format(C.Ascending()) + ' grp=' + Format(C.FilterGroup()));
    end;

    procedure OfField(F: Record Field): Text
    begin
        exit('no=' + Format(F."No.") + ' f={' + F.GetFilters() + '} key=' + F.CurrentKey() + ' asc=' + Format(F.Ascending())
            + ' grp=' + Format(F.FilterGroup()));
    end;

}

table 89526 "BVK Third"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Mode; Integer)
        {
            trigger OnValidate()
            var
                E: Record "BVK Entry";
                Buffer: Record "BVK Buffer";
                Log: Codeunit "BVK Log";
            begin
                E.Prepare(E, Log.GetShape());
                Log.Add(Buffer.OfPlain(E));
            end;
        }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
        Log: Codeunit "BVK Log";
    begin
        E.Prepare(E, Log.GetShape());
        Log.Add(Buffer.OfPlain(E));
    end;

    trigger OnDelete()
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
        Log: Codeunit "BVK Log";
    begin
        E.Prepare(E, Log.GetShape());
        Log.Add(Buffer.OfPlain(E));
    end;

    trigger OnRename()
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
        Log: Codeunit "BVK Log";
    begin
        E.Prepare(E, Log.GetShape());
        Log.Add(Buffer.OfPlain(E));
    end;

    [NonDebuggable]
    procedure FromNonDebuggable(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure FromInherentPermissions(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure FromCommitBehavior(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [TryFunction]
    procedure FromTryFunction(Shape: Integer; var Result: Text)
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        Result := Buffer.OfPlain(E);
    end;
}

codeunit 89527 "BVK Caller"
{
    [NonDebuggable]
    procedure FromNonDebuggable(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    procedure FromInherentPermissions(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure FromCommitBehavior(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    procedure FromObsolete(Shape: Integer): Text
    var
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        E.Prepare(E, Shape);
        exit(Buffer.OfPlain(E));
    end;
}

// What the triggers read, and the shape and mode they take.
codeunit 89528 "BVK Log"
{
    SingleInstance = true;

    var
        Log: Text;
        Shape: Integer;
        Mode: Text;

    procedure Arm(NewShape: Integer; NewMode: Text)
    begin
        Log := '';
        Shape := NewShape;
        Mode := NewMode;
    end;

    procedure GetShape(): Integer
    begin
        exit(Shape);
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure Add(Value: Text)
    begin
        Log := Value;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Log;
        Log := '';
        exit(Result);
    end;
}

page 89529 "BVK List"
{
    PageType = List;
    SourceTable = "BVK Entry";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "BVK Log";

    trigger OnAfterGetRecord()
    begin
        if Rec."Entry No." <> 1 then
            exit;
        case Log.GetMode() of
            'NonDebuggable':
                Log.Add(OwnNonDebuggable(Rec));
            'InherentPermissions':
                Log.Add(OwnInherentPermissions(Rec));
            'CommitBehavior':
                Log.Add(OwnCommitBehavior(Rec));
            'Obsolete':
                Log.Add(OwnObsolete(Rec));
            'TryFunction':
                if OwnTryFunction(Rec) then;
        end;
    end;

    [NonDebuggable]
    local procedure OwnNonDebuggable(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    local procedure OwnInherentPermissions(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure OwnCommitBehavior(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    local procedure OwnObsolete(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;

    [TryFunction]
    local procedure OwnTryFunction(E: Record "BVK Entry")
    begin
        Log.Add(E.Facts(E));
    end;

}

page 89530 "BVK Worksheet"
{
    PageType = Worksheet;
    SourceTable = "BVK Entry";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "BVK Log";

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Entry No.", 1);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Result: Text;
    begin
        case Log.GetMode() of
            'NonDebuggable':
                Log.Add(Rec.RowNonDebuggable(Rec));
            'InherentPermissions':
                Log.Add(Rec.RowInherentPermissions(Rec));
            'CommitBehavior':
                Log.Add(Rec.RowCommitBehavior(Rec));
            'Obsolete':
                Log.Add(Rec.RowObsolete(Rec));
            'TryFunction':
                if Rec.RowTryFunction(Rec, Result) then
                    Log.Add(Result);
            'ViaNonDebuggable':
                ViaNonDebuggable();
            'ViaInherentPermissions':
                ViaInherentPermissions();
            'ViaCommitBehavior':
                ViaCommitBehavior();
            'ViaObsolete':
                ViaObsolete();
            'ViaTryFunction':
                ViaTryFunction();
        end;
    end;

    [NonDebuggable]
    local procedure ViaNonDebuggable()
    begin
        Log.Add(Rec.RowPlain(Rec));
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"BVK Entry", 'r')]
    local procedure ViaInherentPermissions()
    begin
        Log.Add(Rec.RowPlain(Rec));
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure ViaCommitBehavior()
    begin
        Log.Add(Rec.RowPlain(Rec));
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    local procedure ViaObsolete()
    begin
        Log.Add(Rec.RowPlain(Rec));
    end;

    [TryFunction]
    local procedure ViaTryFunction()
    begin
        Log.Add(Rec.RowPlain(Rec));
    end;

}

page 89531 "BVK Company Part"
{
    PageType = CardPart;
    SourceTable = Company;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Key1; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BVK Log";
    begin
        if Log.GetMode() = 'BVK Company Part' then
            Log.Add(OwnLocal(Rec) + ' caller g4 set=' + Format(Group4(Rec) <> ''));
    end;

    local procedure OwnLocal(R: Record Company): Text
    begin
        exit('f={' + R.GetFilters() + '} g4={' + Group4(R) + '} key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()));
    end;

    local procedure Group4(var R: Record Company) Filters: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        R.FilterGroup(4);
        Filters := R.GetFilters();
        R.FilterGroup(Group);
    end;
}

page 89532 "BVK Integer Part"
{
    PageType = CardPart;
    SourceTable = Integer;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Key1; Rec.Number) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BVK Log";
    begin
        if Log.GetMode() = 'BVK Integer Part' then
            Log.Add(OwnLocal(Rec) + ' caller g4 set=' + Format(Group4(Rec) <> ''));
    end;

    local procedure OwnLocal(R: Record Integer): Text
    begin
        exit('f={' + R.GetFilters() + '} g4={' + Group4(R) + '} key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()));
    end;

    local procedure Group4(var R: Record Integer) Filters: Text
    var
        Group: Integer;
    begin
        Group := R.FilterGroup();
        R.FilterGroup(4);
        Filters := R.GetFilters();
        R.FilterGroup(Group);
    end;
}

page 89533 "BVK Lines Part"
{
    PageType = ListPart;
    SourceTable = "BVK Buffer";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure OfItem(E: Record "BVK Entry")
    var
        Log: Codeunit "BVK Log";
    begin
        Log.Add(E.Facts(E));
    end;
}

page 89534 "BVK Card"
{
    PageType = Card;
    SourceTable = "BVK Entry";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            part(Lines; "BVK Lines Part") { ApplicationArea = All; }
            part(CompanyPart; "BVK Company Part")
            {
                ApplicationArea = All;
                SubPageLink = Name = field("Company Name");
            }
            part(IntegerPart; "BVK Integer Part")
            {
                ApplicationArea = All;
                SubPageLink = Number = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LocalToOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    E: Record "BVK Entry";
                    Log: Codeunit "BVK Log";
                begin
                    Isolated(E);
                    Log.Add(Own(E));
                end;
            }
            action(LocalToPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    E: Record "BVK Entry";
                begin
                    Isolated(E);
                    CurrPage.Lines.Page.OfItem(E);
                end;
            }
        }
    }

    local procedure Isolated(var E: Record "BVK Entry")
    begin
        E.ReadIsolation := IsolationLevel::UpdLock;
        E.SetRange("Item Code", 'A');
        E.FindFirst();
    end;

    local procedure Own(E: Record "BVK Entry"): Text
    begin
        exit(E.Facts(E));
    end;
}

page 89535 "BVK Company Card"
{
    PageType = Card;
    SourceTable = Company;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Key1; Rec.Name) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LocalToOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    R: Record Company;
                    Log: Codeunit "BVK Log";
                begin
                    R.SetRange(Name, CompanyName());
                    R.FindFirst();
                    Log.Add(Own(R));
                end;
            }
        }
    }

    local procedure Own(R: Record Company): Text
    begin
        exit('f={' + R.GetFilters() + '} key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()));
    end;
}

page 89536 "BVK Integer Card"
{
    PageType = Card;
    SourceTable = Integer;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(Key1; Rec.Number) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LocalToOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    R: Record Integer;
                    Log: Codeunit "BVK Log";
                begin
                    R.SetRange(Number, 3, 5);
                    R.FindFirst();
                    Log.Add(Own(R));
                end;
            }
        }
    }

    local procedure Own(R: Record Integer): Text
    begin
        exit('f={' + R.GetFilters() + '} key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()));
    end;
}

codeunit 89537 "BVK By Value Call Facts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BVK Log";

    local procedure Initialize()
    var
        E: Record "BVK Entry";
        Third: Record "BVK Third";
        i: Integer;
    begin
        E.DeleteAll();
        Third.DeleteAll();
        for i := 1 to 4 do begin
            E."Entry No." := i;
            E."Item Code" := CopyStr('AABB', i, 1);
            E."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(E."Company Name"));
            E.Insert();
        end;
        Log.Arm(1, '');
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CalleeNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Prepare(E, 1);
        Observer.Observe('filter', Buffer.OfNonDebuggable(E));
        Clear(E);
        E.Prepare(E, 2);
        Observer.Observe('second key', Buffer.OfNonDebuggable(E));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CalleeInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Prepare(E, 1);
        Observer.Observe('filter', Buffer.OfInherentPermissions(E));
        Clear(E);
        E.Prepare(E, 2);
        Observer.Observe('second key', Buffer.OfInherentPermissions(E));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CalleeCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Prepare(E, 1);
        Observer.Observe('filter', Buffer.OfCommitBehavior(E));
        Clear(E);
        E.Prepare(E, 2);
        Observer.Observe('second key', Buffer.OfCommitBehavior(E));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CodeunitCallerNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "BVK Caller";
    begin
        Initialize();
        Observer.Observe('filter', Caller.FromNonDebuggable(1));
        Observer.Observe('second key', Caller.FromNonDebuggable(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CodeunitCallerInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "BVK Caller";
    begin
        Initialize();
        Observer.Observe('filter', Caller.FromInherentPermissions(1));
        Observer.Observe('second key', Caller.FromInherentPermissions(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CodeunitCallerCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "BVK Caller";
    begin
        Initialize();
        Observer.Observe('filter', Caller.FromCommitBehavior(1));
        Observer.Observe('second key', Caller.FromCommitBehavior(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_CodeunitCallerObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "BVK Caller";
    begin
        Initialize();
        Observer.Observe('filter', Caller.FromObsolete(1));
        Observer.Observe('second key', Caller.FromObsolete(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableCallerNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Observer.Observe('filter', Third.FromNonDebuggable(1));
        Observer.Observe('second key', Third.FromNonDebuggable(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableCallerInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Observer.Observe('filter', Third.FromInherentPermissions(1));
        Observer.Observe('second key', Third.FromInherentPermissions(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableCallerCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Observer.Observe('filter', Third.FromCommitBehavior(1));
        Observer.Observe('second key', Third.FromCommitBehavior(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableCallerTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
        Result: Text;
    begin
        Initialize();
        if Third.FromTryFunction(1, Result) then
            Observer.Observe('filter', Result);
        Third.FromTryFunction(2, Result);
        Observer.Observe('second key', Result);
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableOnValidate()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Third."Line No." := 1;
        Third.Insert(false);
        Log.Arm(1, '');
        Third.Validate(Mode, 1);
        Observer.Observe('filter', Log.Take());
        Third."Line No." := 2;
        Third.Insert(false);
        Log.Arm(2, '');
        Third.Validate(Mode, 1);
        Observer.Observe('second key', Log.Take());
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableOnModify()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Third."Line No." := 1;
        Third.Insert(false);
        Log.Arm(1, '');
        Third.Modify(true);
        Observer.Observe('filter', Log.Take());
        Third."Line No." := 2;
        Third.Insert(false);
        Log.Arm(2, '');
        Third.Modify(true);
        Observer.Observe('second key', Log.Take());
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableOnDelete()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Third."Line No." := 1;
        Third.Insert(false);
        Log.Arm(1, '');
        Third.Delete(true);
        Observer.Observe('filter', Log.Take());
        Third."Line No." := 2;
        Third.Insert(false);
        Log.Arm(2, '');
        Third.Delete(true);
        Observer.Observe('second key', Log.Take());
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_ThirdTableOnRename()
    var
        Observer: Codeunit "Probe Observer";
        Third: Record "BVK Third";
    begin
        Initialize();
        Third."Line No." := 1;
        Third.Insert(false);
        Log.Arm(1, '');
        Third.Rename(Third."Line No." + 10);
        Observer.Observe('filter', Log.Take());
        Third."Line No." := 2;
        Third.Insert(false);
        Log.Arm(2, '');
        Third.Rename(Third."Line No." + 10);
        Observer.Observe('second key', Log.Take());
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_FirstOfTwoParameters()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Prepare(E, 1);
        Observer.Observe('filter', Buffer.OfFirstOfTwo(E, 7));
        Clear(E);
        E.Prepare(E, 2);
        Observer.Observe('second key', Buffer.OfFirstOfTwo(E, 7));
        Observer.Expect('filter', '7 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', '7 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_FirstOfThreeParameters()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
        Result: Text;
    begin
        Initialize();
        E.Prepare(E, 1);
        Buffer.OfFirstOfThree(E, Result, 'T');
        Observer.Observe('filter', Result);
        Clear(E);
        E.Prepare(E, 2);
        Buffer.OfFirstOfThree(E, Result, 'T');
        Observer.Observe('second key', Result);
        Observer.Expect('filter', 'T id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'T id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_MarkedOnlyWithoutMark()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Get(1);
        E.MarkedOnly(true);
        Observer.Observe('caller before', Format(E.Count()));
        Observer.Observe('no filter', Buffer.OfPlain(E));
        E.SetRange("Item Code", 'A');
        Observer.Observe('filter', Buffer.OfPlain(E));
        Observer.Expect('caller before', '0');
        Observer.Expect('no filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleMessage')]
    procedure ByValueFacts_OtherTable_TestMethodWithHandler()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        E.Prepare(E, 1);
        Message('handled');
        Observer.Observe('filter', Buffer.OfPlain(E));
        Clear(E);
        E.Prepare(E, 2);
        Observer.Observe('second key', Buffer.OfPlain(E));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_SystemTable()
    var
        Observer: Codeunit "Probe Observer";
        C: Record Company;
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        C.SetRange(Name, CompanyName());
        C.FindFirst();
        Observer.Observe('filter', Buffer.OfCompany(C));
        Observer.Expect('filter', 'named=Yes f={} empty=No key=Name asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_OtherTable_VirtualTable()
    var
        Observer: Codeunit "Probe Observer";
        F: Record Field;
        Buffer: Record "BVK Buffer";
    begin
        Initialize();
        F.SetRange(TableNo, Database::"BVK Entry");
        F.FindFirst();
        Observer.Observe('filter', Buffer.OfField(F));
        Observer.Expect('filter', 'no=1 f={} key=TableNo,No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CalleeNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeNonDebuggable(1));
        Observer.Observe('second key', E.ToCalleeNonDebuggable(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CallerNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerNonDebuggable(1));
        Observer.Observe('second key', E.CallerNonDebuggable(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CalleeInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeInherentPermissions(1));
        Observer.Observe('second key', E.ToCalleeInherentPermissions(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CallerInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerInherentPermissions(1));
        Observer.Observe('second key', E.CallerInherentPermissions(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CalleeCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeCommitBehavior(1));
        Observer.Observe('second key', E.ToCalleeCommitBehavior(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_CallerCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerCommitBehavior(1));
        Observer.Observe('second key', E.CallerCommitBehavior(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Table_FirstOfThreeParameters()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToFirst(1));
        Observer.Observe('second key', E.ToFirst(2));
        Observer.Expect('filter', 'tag 2 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'tag 2 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CalleeNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeNonDebuggableX(1));
        Observer.Observe('second key', E.ToCalleeNonDebuggableX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CallerNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerNonDebuggableX(1));
        Observer.Observe('second key', E.CallerNonDebuggableX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CalleeInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeInherentPermissionsX(1));
        Observer.Observe('second key', E.ToCalleeInherentPermissionsX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CallerInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerInherentPermissionsX(1));
        Observer.Observe('second key', E.CallerInherentPermissionsX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CalleeCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToCalleeCommitBehaviorX(1));
        Observer.Observe('second key', E.ToCalleeCommitBehaviorX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_CallerCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.CallerCommitBehaviorX(1));
        Observer.Observe('second key', E.CallerCommitBehaviorX(2));
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_TableExt_FirstOfThreeParameters()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
    begin
        Initialize();
        Observer.Observe('filter', E.ToFirstX(1));
        Observer.Observe('second key', E.ToFirstX(2));
        Observer.Expect('filter', 'tag 2 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Expect('second key', 'tag 2 id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_List_OwnProcedureNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        List: TestPage "BVK List";
    begin
        Initialize();
        E.SetCurrentKey("Item Code");
        E.SetRange("Entry No.", 1, 2);
        Log.Arm(1, 'NonDebuggable');
        List.Trap();
        Page.Run(Page::"BVK List", E);
        Observer.Observe('filter', Log.Take());
        List.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_List_OwnProcedureInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        List: TestPage "BVK List";
    begin
        Initialize();
        E.SetCurrentKey("Item Code");
        E.SetRange("Entry No.", 1, 2);
        Log.Arm(1, 'InherentPermissions');
        List.Trap();
        Page.Run(Page::"BVK List", E);
        Observer.Observe('filter', Log.Take());
        List.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_List_OwnProcedureCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        List: TestPage "BVK List";
    begin
        Initialize();
        E.SetCurrentKey("Item Code");
        E.SetRange("Entry No.", 1, 2);
        Log.Arm(1, 'CommitBehavior');
        List.Trap();
        Page.Run(Page::"BVK List", E);
        Observer.Observe('filter', Log.Take());
        List.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_List_OwnProcedureObsolete()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        List: TestPage "BVK List";
    begin
        Initialize();
        E.SetCurrentKey("Item Code");
        E.SetRange("Entry No.", 1, 2);
        Log.Arm(1, 'Obsolete');
        List.Trap();
        Page.Run(Page::"BVK List", E);
        Observer.Observe('filter', Log.Take());
        List.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_List_OwnProcedureTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        List: TestPage "BVK List";
    begin
        Initialize();
        E.SetCurrentKey("Item Code");
        E.SetRange("Entry No.", 1, 2);
        Log.Arm(1, 'TryFunction');
        List.Trap();
        Page.Run(Page::"BVK List", E);
        Observer.Observe('filter', Log.Take());
        List.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_RowProcedureNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'NonDebuggable');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_RowProcedureInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'InherentPermissions');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_RowProcedureCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'CommitBehavior');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_RowProcedureObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'Obsolete');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_RowProcedureTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'TryFunction');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_ViaProcedureNonDebuggable()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'ViaNonDebuggable');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_ViaProcedureInherentPermissions()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'ViaInherentPermissions');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_ViaProcedureCommitBehavior()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'ViaCommitBehavior');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_ViaProcedureObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'ViaObsolete');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Worksheet_ViaProcedureTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Worksheet: TestPage "BVK Worksheet";
    begin
        Initialize();
        Log.Arm(1, 'ViaTryFunction');
        Worksheet.OpenEdit();
        Observer.Observe('group 2 filter', Log.Take());
        Worksheet.Close();
        Observer.Expect('group 2 filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_CardPart_Company()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Card: TestPage "BVK Card";
    begin
        Initialize();
        E.Get(1);
        Log.Arm(1, 'BVK Company Part');
        Card.Trap();
        Page.Run(Page::"BVK Card", E);
        Observer.Observe('link filter', Log.Take());
        Card.Close();
        Observer.Expect('link filter', 'f={} g4={} key=Name asc=Yes grp=0 caller g4 set=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_CardPart_Integer()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Card: TestPage "BVK Card";
    begin
        Initialize();
        E.Get(1);
        Log.Arm(1, 'BVK Integer Part');
        Card.Trap();
        Page.Run(Page::"BVK Card", E);
        Observer.Observe('link filter', Log.Take());
        Card.Close();
        Observer.Expect('link filter', 'f={} g4={} key=Number asc=Yes grp=0 caller g4 set=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Card_ReadIsolation_LocalToOwn()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Card: TestPage "BVK Card";
    begin
        Initialize();
        E.Get(1);
        Card.Trap();
        Page.Run(Page::"BVK Card", E);
        Card.LocalToOwn.Invoke();
        Observer.Observe('filter', Log.Take());
        Card.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Card_ReadIsolation_LocalToPart()
    var
        Observer: Codeunit "Probe Observer";
        E: Record "BVK Entry";
        Card: TestPage "BVK Card";
    begin
        Initialize();
        E.Get(1);
        Card.Trap();
        Page.Run(Page::"BVK Card", E);
        Card.LocalToPart.Invoke();
        Observer.Observe('filter', Log.Take());
        Card.Close();
        Observer.Expect('filter', 'id=1 f={} n=4 key=Entry No. asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Card_Company_LocalToOwn()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Company;
        Card: TestPage "BVK Company Card";
    begin
        Initialize();
        R.Get(CompanyName());
        Card.Trap();
        Page.Run(Page::"BVK Company Card", R);
        Card.LocalToOwn.Invoke();
        Observer.Observe('filter', Log.Take());
        Card.Close();
        Observer.Expect('filter', 'f={} key=Name asc=Yes grp=0');
        Observer.Verify();
    end;

    [Test]
    procedure ByValueFacts_Card_Integer_LocalToOwn()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Integer;
        Card: TestPage "BVK Integer Card";
    begin
        Initialize();
        R.Get(4);
        Card.Trap();
        Page.Run(Page::"BVK Integer Card", R);
        Card.LocalToOwn.Invoke();
        Observer.Observe('filter', Log.Take());
        Card.Close();
        Observer.Expect('filter', 'f={} key=Number asc=Yes grp=0');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure HandleMessage(Text: Text[1024])
    begin
    end;
}