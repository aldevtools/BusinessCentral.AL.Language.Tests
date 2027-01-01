// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extension, subscriber and log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a filter that OnAfterValidate code sets on the record of a card a Create action opened, from a
//   page extension (X_) and from an event subscriber (S_). SetValue inserts the row first, then validates.
//   Q: no filter change. FL: SetRange to another value. FM: SetRange to the typed value. FN: SetRange on Name.
//   FO: SetRange on Name to the blank value. FT: SetRange on the key field. FC: remove the link filter. FR: Reset.
//   FG: a filter in filter group 2. FCN: a filter on Name and the matching value.
//   Each test asserts the whole log of triggers with the filters, the SetValue result, the rows and the shown values.
// Measured on 28.5.

table 88291 "RPM VF Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 88292 "RPM VF Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; Name; Text[30]) { }
        field(5; Memo; Code[10]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

codeunit 88293 "RPM VF Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Outcome: Text;

    procedure Reset(NewOutcome: Text)
    begin
        Entries := '';
        Outcome := NewOutcome;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' | ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM VF Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5,%6] {%7}', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec.Name, Rec.Memo, Rec.GetFilters()));
    end;

    procedure Act(Step: Text; var Rec: Record "RPM VF Doc")
    begin
        Doc(Step, Rec);
        case Outcome of
            'FL':
                Rec.SetRange("Sell-to No.", 'Q');
            'FM':
                Rec.SetRange("Sell-to No.", Rec."Sell-to No.");
            'FN':
                Rec.SetRange(Name, 'q');
            'FO':
                Rec.SetRange(Name, '');
            'FT':
                Rec.SetRange("Doc Type", Rec."Doc Type"::Quote);
            'FC':
                Rec.SetRange("Sell-to No.");
            'FR':
                Rec.Reset();
            'FG':
                begin
                    Rec.FilterGroup(2);
                    Rec.SetRange(Name, 'q');
                    Rec.FilterGroup(0);
                end;
            'FCN':
                begin
                    Rec.SetRange(Name, 'q');
                    Rec.Name := 'q';
                end;
        end;
    end;

    procedure Rows()
    var
        D: Record "RPM VF Doc";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
    end;
}

page 88291 "RPM VF Ext Card"
{
    PageType = Card;
    SourceTable = "RPM VF Doc";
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
        Log: Codeunit "RPM VF Log";
}

pageextension 88291 "RPM VF Ext" extends "RPM VF Ext Card"
{
    layout
    {
        modify(Sell) { trigger OnAfterValidate() var Log: Codeunit "RPM VF Log"; begin Log.Act('ext', Rec); end; }
        modify(Memo) { trigger OnAfterValidate() var Log: Codeunit "RPM VF Log"; begin Log.Act('ext', Rec); end; }
    }
}

page 88292 "RPM VF Sub Card"
{
    PageType = Card;
    SourceTable = "RPM VF Doc";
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
        Log: Codeunit "RPM VF Log";
}

codeunit 88294 "RPM VF Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"RPM VF Sub Card", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure AfterSell(var Rec: Record "RPM VF Doc")
    var
        Log: Codeunit "RPM VF Log";
    begin
        Log.Act('sub', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPM VF Sub Card", 'OnAfterValidateEvent', 'Memo', false, false)]
    local procedure AfterMemo(var Rec: Record "RPM VF Doc")
    var
        Log: Codeunit "RPM VF Log";
    begin
        Log.Act('sub', Rec);
    end;
}

page 88293 "RPM VF Launcher"
{
    PageType = Card;
    SourceTable = "RPM VF Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewExt) { RunObject = page "RPM VF Ext Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewSub) { RunObject = page "RPM VF Sub Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 88295 "RPM Create Validate Filter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM VF Log";
        FilteredOut: Label 'SET=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''', Locked = true;

    local procedure Seed()
    var
        H: Record "RPM VF Host";
        D: Record "RPM VF Doc";
    begin
        H.DeleteAll();
        D.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TrySet(var X: TestPage "RPM VF Ext Card"; var S: TestPage "RPM VF Sub Card"; Source: Text; Control: Text)
    begin
        case Source + Control of
            'XSell':
                X.Sell.SetValue('Z9');
            'XMemo':
                X.Memo.SetValue('M1');
            'SSell':
                S.Sell.SetValue('Z9');
            'SMemo':
                S.Memo.SetValue('M1');
        end;
    end;

    local procedure Go(Source: Text; Control: Text; Outcome: Text): Text
    var
        H: TestPage "RPM VF Launcher";
        X: TestPage "RPM VF Ext Card";
        S: TestPage "RPM VF Sub Card";
    begin
        Log.Reset(Outcome);
        Seed();
        H.OpenEdit();
        if Source = 'X' then begin
            X.Trap();
            H.NewExt.Invoke();
        end else begin
            S.Trap();
            H.NewSub.Invoke();
        end;
        Log.Add('OPENED');
        if TrySet(X, S, Source, Control) then
            Log.Add('SET-RETURNED')
        else
            Log.Add('SET=' + GetLastErrorText());
        Log.Rows();
        Commit();
        asserterror begin
            if Source = 'X' then begin
                Log.Add('shown ' + X.Sell.Value + ',' + X.Name.Value + ',' + X.Memo.Value + ' ' + Format(X.Memo.Editable()));
                Log.Add('CLOSING');
                X.Close();
            end else begin
                Log.Add('shown ' + S.Sell.Value + ',' + S.Name.Value + ',' + S.Memo.Value + ' ' + Format(S.Memo.Editable()));
                Log.Add('CLOSING');
                S.Close();
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        exit(Log.Get());
    end;

    local procedure Check(Source: Text; Control: Text; Outcome: Text; SetResult: Text; ModFilters: Text)
    var
        Step: Text;
        Values: Text;
        Shown: Text;
        Stored: Text;
        Head: Text;
    begin
        if Source = 'X' then
            Step := 'ext'
        else
            Step := 'sub';
        if Control = 'Sell' then begin
            Values := 'Z9,,';
            Shown := 'Z9,,';
        end else begin
            Values := ',,M1';
            Shown := ',,M1';
        end;
        Stored := Values;
        if Outcome = 'FCN' then begin
            Shown := 'Z9,q,';
            Stored := 'Z9,q,';
        end;
        Head := 'new [Order,,,,] {Sell-to No.: H1} | cur [Order,,,,] {Sell-to No.: H1} | OPENED | ins [Order,,,,] {Sell-to No.: H1} | ';
        Assert.AreEqual(
            Head + Step + ' [Order,,' + Values + '] {Sell-to No.: H1} | ' + SetResult + ' | docrow [Order,,,,] {} | shown ' + Shown +
            ' Yes | CLOSING | mod [Order,,' + Stored + '] {' + ModFilters + '} | docrow [Order,,' + Stored + '] {} | END=PBSTOP | ',
            Go(Source, Control, Outcome), 'log');
    end;

    [Test] procedure X_Sell_Q() begin Check('X', 'Sell', 'Q', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure X_Sell_FL() begin Check('X', 'Sell', 'FL', FilteredOut, 'Sell-to No.: Q'); end;
    [Test] procedure X_Sell_FM() begin Check('X', 'Sell', 'FM', FilteredOut, 'Sell-to No.: Z9'); end;
    [Test] procedure X_Sell_FN() begin Check('X', 'Sell', 'FN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure X_Sell_FO() begin Check('X', 'Sell', 'FO', FilteredOut, 'Sell-to No.: H1, Name: '''''); end;
    [Test] procedure X_Sell_FT() begin Check('X', 'Sell', 'FT', FilteredOut, 'Doc Type: Quote, Sell-to No.: H1'); end;
    [Test] procedure X_Sell_FC() begin Check('X', 'Sell', 'FC', 'SET-RETURNED', ''); end;
    [Test] procedure X_Sell_FR() begin Check('X', 'Sell', 'FR', 'SET-RETURNED', ''); end;
    [Test] procedure X_Sell_FG() begin Check('X', 'Sell', 'FG', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure X_Sell_FCN() begin Check('X', 'Sell', 'FCN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure X_Memo_Q() begin Check('X', 'Memo', 'Q', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure X_Memo_FL() begin Check('X', 'Memo', 'FL', FilteredOut, 'Sell-to No.: Q'); end;
    [Test] procedure X_Memo_FM() begin Check('X', 'Memo', 'FM', 'SET-RETURNED', 'Sell-to No.: '''''); end;
    [Test] procedure X_Memo_FN() begin Check('X', 'Memo', 'FN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure X_Memo_FC() begin Check('X', 'Memo', 'FC', 'SET-RETURNED', ''); end;
    [Test] procedure X_Memo_FR() begin Check('X', 'Memo', 'FR', 'SET-RETURNED', ''); end;
    [Test] procedure S_Sell_Q() begin Check('S', 'Sell', 'Q', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure S_Sell_FL() begin Check('S', 'Sell', 'FL', FilteredOut, 'Sell-to No.: Q'); end;
    [Test] procedure S_Sell_FM() begin Check('S', 'Sell', 'FM', FilteredOut, 'Sell-to No.: Z9'); end;
    [Test] procedure S_Sell_FN() begin Check('S', 'Sell', 'FN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure S_Sell_FO() begin Check('S', 'Sell', 'FO', FilteredOut, 'Sell-to No.: H1, Name: '''''); end;
    [Test] procedure S_Sell_FT() begin Check('S', 'Sell', 'FT', FilteredOut, 'Doc Type: Quote, Sell-to No.: H1'); end;
    [Test] procedure S_Sell_FC() begin Check('S', 'Sell', 'FC', 'SET-RETURNED', ''); end;
    [Test] procedure S_Sell_FR() begin Check('S', 'Sell', 'FR', 'SET-RETURNED', ''); end;
    [Test] procedure S_Sell_FG() begin Check('S', 'Sell', 'FG', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure S_Sell_FCN() begin Check('S', 'Sell', 'FCN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure S_Memo_Q() begin Check('S', 'Memo', 'Q', FilteredOut, 'Sell-to No.: H1'); end;
    [Test] procedure S_Memo_FL() begin Check('S', 'Memo', 'FL', FilteredOut, 'Sell-to No.: Q'); end;
    [Test] procedure S_Memo_FM() begin Check('S', 'Memo', 'FM', 'SET-RETURNED', 'Sell-to No.: '''''); end;
    [Test] procedure S_Memo_FN() begin Check('S', 'Memo', 'FN', FilteredOut, 'Sell-to No.: H1, Name: q'); end;
    [Test] procedure S_Memo_FC() begin Check('S', 'Memo', 'FC', 'SET-RETURNED', ''); end;
    [Test] procedure S_Memo_FR() begin Check('S', 'Memo', 'FR', 'SET-RETURNED', ''); end;
}
