// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extension, subscribers and log codeunit are the facts the cells flip.
// Probe (al-runner 12785): validation code of a field on a card a Create action opened changes the filters of the record,
//   from a page extension (X) and from an event subscriber (S). SetValue inserts the row first, then validates.
//   B = the code runs in OnBeforeValidate, A = in OnAfterValidate. M: filter that keeps the row inside, R: Reset,
//   W: writes another table, N: changes Name, F: sets a FlowFilter. Memo is the field that is set.
//   Each test asserts the whole log of triggers with the filters, the rows and the shown values.
// Not measured: pages that are not a Card; values other than a Code field; a host page on another table state.
// Measured on 28.5.

table 90001 "RPM BF Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; Name; Text[30]) { }
        field(5; Memo; Code[10]) { }
        field(6; FF; Code[10]) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

table 90002 "RPM BF Other"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90003 "RPM BF Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 90009 "RPM BF Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        BeforeCode: Text;
        AfterCode: Text;

    procedure Reset(NewBefore: Text; NewAfter: Text)
    begin
        Entries.Clear();
        BeforeCode := NewBefore;
        AfterCode := NewAfter;
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM BF Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5] {%6}', Step, Rec."No.", Rec."Sell-to No.", Rec.Name, Rec.Memo, Rec.GetFilters()));
    end;

    procedure Before(var Rec: Record "RPM BF Doc")
    begin
        Act(BeforeCode, Rec);
    end;

    procedure After(var Rec: Record "RPM BF Doc")
    begin
        Act(AfterCode, Rec);
    end;

    local procedure Act(Code: Text; var Rec: Record "RPM BF Doc")
    var
        Other: Record "RPM BF Other";
    begin
        if Code = '' then
            exit;
        Doc('code', Rec);
        if StrPos(Code, 'M') > 0 then
            Rec.SetRange("Sell-to No.", Rec."Sell-to No.");
        if StrPos(Code, 'R') > 0 then
            Rec.Reset();
        if StrPos(Code, 'F') > 0 then
            Rec.SetRange(FF, 'a');
        if StrPos(Code, 'N') > 0 then
            Rec.Name := 'q';
        if StrPos(Code, 'W') > 0 then begin
            Other."No." := 'W';
            Other.Insert();
        end;
    end;

    procedure Rows()
    var
        D: Record "RPM BF Doc";
        Other: Record "RPM BF Other";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
        Add('other ' + Format(Other.Count()));
    end;
}

page 90000 "RPM BF Ext Card"
{
    PageType = Card;
    SourceTable = "RPM BF Doc";
    SourceTableView = where("Doc Type" = filter(Order));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Name; Rec.Name) { }
            field(Memo; Rec.Memo) { }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM BF Log";
}

pageextension 90000 "RPM BF Ext" extends "RPM BF Ext Card"
{
    layout
    {
        modify(Memo)
        {
            trigger OnBeforeValidate() var Log: Codeunit "RPM BF Log"; begin Log.Before(Rec); end;
            trigger OnAfterValidate() var Log: Codeunit "RPM BF Log"; begin Log.After(Rec); end;
        }
    }
}

page 90001 "RPM BF Sub Card"
{
    PageType = Card;
    SourceTable = "RPM BF Doc";
    SourceTableView = where("Doc Type" = filter(Order));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Name; Rec.Name) { }
            field(Memo; Rec.Memo) { }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM BF Log";
}

codeunit 90010 "RPM BF Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"RPM BF Sub Card", 'OnBeforeValidateEvent', 'Memo', false, false)]
    local procedure BeforeMemo(var Rec: Record "RPM BF Doc")
    var
        Log: Codeunit "RPM BF Log";
    begin
        Log.Before(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPM BF Sub Card", 'OnAfterValidateEvent', 'Memo', false, false)]
    local procedure AfterMemo(var Rec: Record "RPM BF Doc")
    var
        Log: Codeunit "RPM BF Log";
    begin
        Log.After(Rec);
    end;
}

page 90002 "RPM BF Launcher"
{
    PageType = Card;
    SourceTable = "RPM BF Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(X) { RunObject = page "RPM BF Ext Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(S) { RunObject = page "RPM BF Sub Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 90011 "RPM Create BefValidate Filter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM BF Log";

    local procedure Seed()
    var
        H: Record "RPM BF Host";
        D: Record "RPM BF Doc";
        Other: Record "RPM BF Other";
    begin
        H.DeleteAll();
        D.DeleteAll();
        Other.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        Commit();
    end;

    // Every cell: SetValue returns, and the row holds no value until the page modifies it.
    local procedure Go(Source: Text; Before: Text; After: Text; Rest: Text)
    var
        H: TestPage "RPM BF Launcher";
        X: TestPage "RPM BF Ext Card";
        S: TestPage "RPM BF Sub Card";
    begin
        Log.Reset(Before, After);
        Seed();
        H.OpenEdit();
        if Source = 'X' then begin
            X.Trap();
            H.X.Invoke();
        end else begin
            S.Trap();
            H.S.Invoke();
        end;
        Log.Add('OPENED');
        Commit();
        asserterror begin
            if Source = 'X' then
                X.Memo.SetValue('M1')
            else
                S.Memo.SetValue('M1');
            Log.Add('SET-RETURNED');
            Log.Rows();
            if Source = 'X' then begin
                Log.Add('shown ' + X.Name.Value + ',' + X.Memo.Value);
                X.Close();
            end else begin
                Log.Add('shown ' + S.Name.Value + ',' + S.Memo.Value);
                S.Close();
            end;
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(
            'new [,,,] {Sell-to No.: H1} | cur [,,,] {Sell-to No.: H1} | OPENED | ins [,,,] {Sell-to No.: H1} | ' +
            'code [,,,M1] {Sell-to No.: H1} | SET-RETURNED | docrow [,,,] {} | ' + Rest, Log.Get(), 'log');
    end;

    [Test] procedure X_Before_M() begin Go('X', 'M', '', 'other 0 | shown ,M1 | mod [,,,M1] {Sell-to No.: ''''} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure X_Before_R() begin Go('X', 'R', '', 'other 0 | shown ,M1 | mod [,,,M1] {} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure S_Before_M() begin Go('S', 'M', '', 'other 0 | shown ,M1 | mod [,,,M1] {Sell-to No.: ''''} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure S_Before_R() begin Go('S', 'R', '', 'other 0 | shown ,M1 | mod [,,,M1] {} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure X_After_RW() begin Go('X', '', 'RW', 'other 1 | shown ,M1 | mod [,,,M1] {} | CLOSED | docrow [,,,M1] {} | other 1 | END=PBSTOP | '); end;
    [Test] procedure X_After_RN() begin Go('X', '', 'RN', 'other 0 | shown q,M1 | mod [,,q,M1] {} | CLOSED | docrow [,,q,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure X_After_MF() begin Go('X', '', 'MF', 'other 0 | shown ,M1 | mod [,,,M1] {Sell-to No.: '''', FF: A} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure S_After_RW() begin Go('S', '', 'RW', 'other 1 | shown ,M1 | mod [,,,M1] {} | CLOSED | docrow [,,,M1] {} | other 1 | END=PBSTOP | '); end;
    [Test] procedure S_After_RN() begin Go('S', '', 'RN', 'other 0 | shown q,M1 | mod [,,q,M1] {} | CLOSED | docrow [,,q,M1] {} | other 0 | END=PBSTOP | '); end;
    [Test] procedure S_After_MF() begin Go('S', '', 'MF', 'other 0 | shown ,M1 | mod [,,,M1] {Sell-to No.: '''', FF: A} | CLOSED | docrow [,,,M1] {} | other 0 | END=PBSTOP | '); end;
}
