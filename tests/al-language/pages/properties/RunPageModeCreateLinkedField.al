// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a page action with RunPageMode = Create and a RunPageLink on a key or a non-key field. Each test asserts the
//   whole log of triggers, the values shown on the new record and the stored rows.
// Cells <type><view><link><read>[suffix]: type L = List, W = Worksheet, D = Document, P = ListPlus; view N = none, C = const, F = filter;
//   link K = key field, N = non-key field; R = a field read before the first SetValue, X = none; E = no row matches the link,
//   O = closed with the other of Close and OK (L and W close with Close, D and P with OK, unless flipped).
// Measured on 28.5: a RunPageLink on a non-key field does not fill the new record, so the first SetValue fails on the filter. A key
//   field link fills it. The view fills no non-key field. A Worksheet page rejects the Create mode.
// Not measured: two link fields, a composite key, PopulateAllFields, temporary table, RunModal; OK on a List page that stores a row.

table 94399 "RPM LF Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94424 "RPM LF Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; Memo; Text[30]) { }
        field(4; "Doc Type"; Option) { OptionMembers = Quote,Order; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94425 "RPM LF Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 94419 "RPM LF Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Reset()
    begin
        Entries.Clear();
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

    procedure Doc(Step: Text; var Rec: Record "RPM LF Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5]', Step, Rec."No.", Rec."Sell-to No.", Rec.Memo, Rec."Doc Type"));
    end;

    procedure Rows()
    var
        D: Record "RPM LF Doc";
    begin
        if D.FindSet() then
            repeat
                Doc('row', D);
            until D.Next() = 0;
    end;
}

page 94468 "RPM LF Info"
{
    PageType = CardPart;
    SourceTable = "RPM LF Row";

    layout { area(Content) { field(Name; Rec.Name) { ApplicationArea = All; } } }

    trigger OnAfterGetRecord() begin Log.Add('info.get ' + Rec.Name); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94469 "RPM LF LN"
{
    PageType = List;
    SourceTable = "RPM LF Doc";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94470 "RPM LF LC"
{
    PageType = List;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = const(Order));

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94471 "RPM LF LF"
{
    PageType = List;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94472 "RPM LF WN"
{
    PageType = Worksheet;
    SourceTable = "RPM LF Doc";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94473 "RPM LF WC"
{
    PageType = Worksheet;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = const(Order));

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94474 "RPM LF WF"
{
    PageType = Worksheet;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94475 "RPM LF DN"
{
    PageType = Document;
    SourceTable = "RPM LF Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94476 "RPM LF DC"
{
    PageType = Document;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = const(Order));

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94477 "RPM LF DF"
{
    PageType = Document;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94478 "RPM LF PN"
{
    PageType = ListPlus;
    SourceTable = "RPM LF Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94479 "RPM LF PC"
{
    PageType = ListPlus;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = const(Order));

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94480 "RPM LF PF"
{
    PageType = ListPlus;
    SourceTable = "RPM LF Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(DocType; Rec."Doc Type") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM LF Info") { ApplicationArea = All; SubPageLink = "No." = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM LF Log";
}

page 94486 "RPM LF H"
{
    PageType = Card;
    SourceTable = "RPM LF Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(ALNK) { ApplicationArea = All; RunObject = page "RPM LF LN"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ALNN) { ApplicationArea = All; RunObject = page "RPM LF LN"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ALCK) { ApplicationArea = All; RunObject = page "RPM LF LC"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ALCN) { ApplicationArea = All; RunObject = page "RPM LF LC"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ALFK) { ApplicationArea = All; RunObject = page "RPM LF LF"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ALFN) { ApplicationArea = All; RunObject = page "RPM LF LF"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AWNK) { ApplicationArea = All; RunObject = page "RPM LF WN"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(AWNN) { ApplicationArea = All; RunObject = page "RPM LF WN"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AWCK) { ApplicationArea = All; RunObject = page "RPM LF WC"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(AWCN) { ApplicationArea = All; RunObject = page "RPM LF WC"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AWFK) { ApplicationArea = All; RunObject = page "RPM LF WF"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(AWFN) { ApplicationArea = All; RunObject = page "RPM LF WF"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ADNK) { ApplicationArea = All; RunObject = page "RPM LF DN"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ADNN) { ApplicationArea = All; RunObject = page "RPM LF DN"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ADCK) { ApplicationArea = All; RunObject = page "RPM LF DC"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ADCN) { ApplicationArea = All; RunObject = page "RPM LF DC"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ADFK) { ApplicationArea = All; RunObject = page "RPM LF DF"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(ADFN) { ApplicationArea = All; RunObject = page "RPM LF DF"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(APNK) { ApplicationArea = All; RunObject = page "RPM LF PN"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(APNN) { ApplicationArea = All; RunObject = page "RPM LF PN"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(APCK) { ApplicationArea = All; RunObject = page "RPM LF PC"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(APCN) { ApplicationArea = All; RunObject = page "RPM LF PC"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(APFK) { ApplicationArea = All; RunObject = page "RPM LF PF"; RunPageLink = "No." = field("No."); RunPageMode = Create; }
            action(APFN) { ApplicationArea = All; RunObject = page "RPM LF PF"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 94420 "RPM Create Linked Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM LF Log";

    local procedure Seed(NoRows: Boolean)
    var
        H: Record "RPM LF Host";
        D: Record "RPM LF Doc";
        I: Record "RPM LF Row";
    begin
        H.DeleteAll();
        D.DeleteAll();
        I.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        if not NoRows then begin
            D."No." := 'D1';
            D."Sell-to No." := 'H1';
            D.Memo := 'existing';
            D."Doc Type" := D."Doc Type"::Order;
            D.Insert();
        end;
        I.Name := 'blank-row';
        I.Insert();
        I."No." := 'H1';
        I.Name := 'h1-row';
        I.Insert();
    end;

    local procedure Go_LN(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF LN";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ALNK.Invoke() else H.ALNN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_LC(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF LC";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ALCK.Invoke() else H.ALCN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_LF(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF LF";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ALFK.Invoke() else H.ALFN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_WN(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF WN";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.AWNK.Invoke() else H.AWNN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_WC(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF WC";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.AWCK.Invoke() else H.AWCN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_WF(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF WF";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := false;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.AWFK.Invoke() else H.AWFN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_DN(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF DN";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ADNK.Invoke() else H.ADNN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_DC(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF DC";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ADCK.Invoke() else H.ADCN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_DF(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF DF";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.ADFK.Invoke() else H.ADFN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_PN(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF PN";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.APNK.Invoke() else H.APNN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_PC(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF PC";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.APCK.Invoke() else H.APCN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_PF(K: Text; R: Text; S: Text; Expected: Text)
    var
        T: TestPage "RPM LF PF";
        H: TestPage "RPM LF H";
        UseOK: Boolean;
    begin
        Log.Reset();
        Seed(S = 'E');
        UseOK := true;
        if S = 'O' then
            UseOK := not UseOK;
        asserterror begin
            H.OpenEdit();
            T.Trap();
            if K = 'K' then H.APFK.Invoke() else H.APFN.Invoke();
            Log.Add('OPENED');
            if R = 'R' then
                Log.Add(StrSubstNo('read no=%1 sell=%2 type=%3', T."No.".Value, T.Sell.Value, T.DocType.Value));
            T.Memo.SetValue('m');
            Log.Add('SET');
            Log.Add(StrSubstNo('shown no=%1 sell=%2 memo=%3 type=%4', T."No.".Value, T.Sell.Value, T.Memo.Value, T.DocType.Value));
            Log.Add(StrSubstNo('info=%1', T.Info.Name.Value));
            if UseOK then T.OK().Invoke() else T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    [Test]
    procedure LNKR()
    begin
        Go_LN('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure LNKX()
    begin
        Go_LN('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure LNNR()
    begin
        Go_LN('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LNNX()
    begin
        Go_LN('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LCKR()
    begin
        Go_LC('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LCKX()
    begin
        Go_LC('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LCNR()
    begin
        Go_LC('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LCNX()
    begin
        Go_LC('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFKR()
    begin
        Go_LF('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFKX()
    begin
        Go_LF('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFNR()
    begin
        Go_LF('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFNX()
    begin
        Go_LF('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure WNKR()
    begin
        Go_WN('K', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94472''. | ');
    end;

    [Test]
    procedure WNKX()
    begin
        Go_WN('K', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94472''. | ');
    end;

    [Test]
    procedure WNNR()
    begin
        Go_WN('N', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94472''. | ');
    end;

    [Test]
    procedure WNNX()
    begin
        Go_WN('N', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94472''. | ');
    end;

    [Test]
    procedure WCKR()
    begin
        Go_WC('K', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94473''. | ');
    end;

    [Test]
    procedure WCKX()
    begin
        Go_WC('K', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94473''. | ');
    end;

    [Test]
    procedure WCNR()
    begin
        Go_WC('N', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94473''. | ');
    end;

    [Test]
    procedure WCNX()
    begin
        Go_WC('N', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94473''. | ');
    end;

    [Test]
    procedure WFKR()
    begin
        Go_WF('K', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure WFKX()
    begin
        Go_WF('K', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure WFNR()
    begin
        Go_WF('N', 'R', '', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure WFNX()
    begin
        Go_WF('N', 'X', '', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure DNKR()
    begin
        Go_DN('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure DNKX()
    begin
        Go_DN('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure DNNR()
    begin
        Go_DN('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DNNX()
    begin
        Go_DN('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DCKR()
    begin
        Go_DC('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DCKX()
    begin
        Go_DC('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DCNR()
    begin
        Go_DC('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DCNX()
    begin
        Go_DC('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DFKR()
    begin
        Go_DF('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DFKX()
    begin
        Go_DF('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DFNR()
    begin
        Go_DF('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DFNX()
    begin
        Go_DF('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PNKR()
    begin
        Go_PN('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure PNKX()
    begin
        Go_PN('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | SET | shown no=H1 sell= memo=m type=Quote | info=blank-row | mod [H1,,m,Quote] | CLOSED | row [D1,H1,existing,Order] | row [H1,,m,Quote] | END=PBSTOP | ');
    end;

    [Test]
    procedure PNNR()
    begin
        Go_PN('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PNNX()
    begin
        Go_PN('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PCKR()
    begin
        Go_PC('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PCKX()
    begin
        Go_PC('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PCNR()
    begin
        Go_PC('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PCNX()
    begin
        Go_PC('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFKR()
    begin
        Go_PF('K', 'R', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | read no=H1 sell= type=Quote | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFKX()
    begin
        Go_PF('K', 'X', '', 'new [H1,,,Quote] | cur [H1,,,Quote] | info.get blank-row | OPENED | ins [H1,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFNR()
    begin
        Go_PF('N', 'R', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | read no= sell= type=Quote | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFNX()
    begin
        Go_PF('N', 'X', '', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFNXE()
    begin
        Go_LF('N', 'X', 'E', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure WFNXE()
    begin
        Go_WF('N', 'X', 'E', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure DFNXE()
    begin
        Go_DF('N', 'X', 'E', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFNXE()
    begin
        Go_PF('N', 'X', 'E', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LFNXO()
    begin
        Go_LF('N', 'X', 'O', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure WFNXO()
    begin
        Go_WF('N', 'X', 'O', 'END=The view mode ''Create'' is not supported by the page ID ''94474''. | ');
    end;

    [Test]
    procedure DFNXO()
    begin
        Go_DF('N', 'X', 'O', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure PFNXO()
    begin
        Go_PF('N', 'X', 'O', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure LNNXO()
    begin
        Go_LN('N', 'X', 'O', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

    [Test]
    procedure DNNXO()
    begin
        Go_DN('N', 'X', 'O', 'new [,,,Quote] | cur [,,,Quote] | info.get blank-row | OPENED | ins [,,,Quote] | info.get blank-row | info.get blank-row | END=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ');
    end;

}
