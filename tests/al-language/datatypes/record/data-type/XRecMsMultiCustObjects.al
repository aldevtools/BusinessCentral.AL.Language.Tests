// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XRecMsMultiCustTests.al (al-runner issues 6924, 9180, 9206): a table extension of Base Application's Customer.
// local object: the extension's triggers that read xRec are the thing under test; Customer itself is only written inside the
// tests (the test runner rolls the rows back).
// - "LT XRM Cust Ext" (81760): every insert and delete trigger logs Rec and xRec ("No."/Name/"Invoice Disc. Code"), the same
//   read in a local procedure (lp) and Rec.ReadXRec(), a procedure of this extension (rp). It writes in its OnBeforeInsert and
//   OnBeforeDelete in the modes extwrite (Rec.Name), assign (xRec := Rec) and xwrite (xRec.Name).
// - "LT XRM Cust Card" (81763): a card page on Customer for TestPage.OpenNew.
// - "LT XRM Cust Log" (81761, SingleInstance): used only by test codeunit "LT XRM Cust Tests".
// - "LT XRM Cust Subs" (81762): OnBefore/OnAfter InsertEvent and DeleteEvent subscribers, and a subscriber of Customer's
//   OnAfterOnInsert(var Customer; xCustomer), raised at the end of Customer's own OnInsert with the table trigger's xRec.

tableextension 81760 "LT XRM Cust Ext" extends Customer
{
    trigger OnBeforeInsert()
    begin
        WriteStep();
        LogTrigger('E.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('E.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('E.AI');
    end;

    trigger OnBeforeDelete()
    begin
        WriteStep();
        LogTrigger('E.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('E.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('E.AD');
    end;

    local procedure WriteStep()
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        case Log.GetMode() of
            'extwrite':
                Name := 'EXTW';
            'assign':
                xRec := Rec;
            'xwrite':
                xRec.Name := 'XW';
        end;
    end;

    local procedure LocalXRec(): Text
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        exit(Log.Fmt(xRec."No.", xRec.Name, xRec."Invoice Disc. Code"));
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Cust Log";
        Line: Text;
        Group: Integer;
    begin
        Line := TriggerName + ' r=' + Log.Fmt("No.", Name, "Invoice Disc. Code") + ' x=' + Log.Fmt(xRec."No.", xRec.Name, xRec."Invoice Disc. Code") + ' lp=' + LocalXRec() + ' rp=' + ReadXRec();
        case Log.GetMode() of
            'sid', 'assign':
                Line += ' xs0=' + Format(IsNullGuid(xRec.SystemId)) + ' rs0=' + Format(IsNullGuid(SystemId)) + ' se=' + Format(xRec.SystemId = SystemId) +
                    ' sref=' + Format(xRec.SystemId = Log.GetRef());
            'filters':
                begin
                    Line += ' xf=[' + xRec.GetFilters() + '] rf=[' + GetFilters() + '] xk=' + xRec.CurrentKey() + ' rk=' + CurrentKey() +
                        ' xa=' + Format(xRec.Ascending()) + ' ra=' + Format(Ascending()) + ' xg=' + Format(xRec.FilterGroup()) + ' rg=' + Format(FilterGroup());
                    Group := xRec.FilterGroup();
                    xRec.FilterGroup(2);
                    Line += ' x2=[' + xRec.GetFilters() + ']';
                    xRec.FilterGroup(Group);
                end;
            'count':
                Line += ' xc=' + Format(xRec.Count()) + ' rc=' + Format(Count());
        end;
        Log.Add(Line);
    end;

    procedure ReadXRec(): Text
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        exit(Log.Fmt(xRec."No.", xRec.Name, xRec."Invoice Disc. Code"));
    end;
}

page 81763 "LT XRM Cust Card"
{
    PageType = Card;
    SourceTable = Customer;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field("Invoice Disc. Code"; Rec."Invoice Disc. Code") { ApplicationArea = All; }
        }
    }
}

codeunit 81761 "LT XRM Cust Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;
        SubsOn: Boolean;
        Ref: Guid;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        if Index > Lines.Count() then
            exit('<none>');
        exit(Lines.Get(Index));
    end;

    procedure Reset()
    begin
        Clear(Lines);
        Mode := '';
        SubsOn := false;
        Clear(Ref);
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure SetSubs(On: Boolean)
    begin
        SubsOn := On;
    end;

    procedure GetSubs(): Boolean
    begin
        exit(SubsOn);
    end;

    procedure SetRef(NewRef: Guid)
    begin
        Ref := NewRef;
    end;

    procedure GetRef(): Guid
    begin
        exit(Ref);
    end;

    procedure Fmt(A: Text; B: Text; C: Text): Text
    begin
        exit(A + '/' + B + '/' + C);
    end;
}

codeunit 81762 "LT XRM Cust Subs"
{
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeInsertEvent', '', false, false)]
    local procedure SBI(var Rec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.BI r=' + Log.Fmt(Rec."No.", Rec.Name, Rec."Invoice Disc. Code") + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterInsertEvent', '', false, false)]
    local procedure SAI(var Rec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.AI r=' + Log.Fmt(Rec."No.", Rec.Name, Rec."Invoice Disc. Code") + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SBD(var Rec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.BD r=' + Log.Fmt(Rec."No.", Rec.Name, Rec."Invoice Disc. Code") + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterDeleteEvent', '', false, false)]
    local procedure SAD(var Rec: Record Customer; RunTrigger: Boolean)
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        if Log.GetSubs() then
            Log.Add('S.AD r=' + Log.Fmt(Rec."No.", Rec.Name, Rec."Invoice Disc. Code") + ' rt=' + Format(RunTrigger) + ' rp=' + Rec.ReadXRec());
    end;

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterOnInsert', '', false, false)]
    local procedure CustAfterOnInsert(var Customer: Record Customer; xCustomer: Record Customer)
    var
        Log: Codeunit "LT XRM Cust Log";
    begin
        if Log.GetSubs() then
            Log.Add('T.AfterOnInsert r=' + Log.Fmt(Customer."No.", Customer.Name, Customer."Invoice Disc. Code") + ' x=' +
                Log.Fmt(xCustomer."No.", xCustomer.Name, xCustomer."Invoice Disc. Code") + ' xs0=' + Format(IsNullGuid(xCustomer.SystemId)));
    end;
}
