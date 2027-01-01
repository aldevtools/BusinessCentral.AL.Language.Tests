// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-additionalsearchterms-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the host and target pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a Create action with a RunPageLink, with AdditionalSearchTerms (Terms), AdditionalSearchTermsML (ML)
//   or neither (Plain) on the host and on the target. Card_Order adds the other page properties of the reporter's pages.
//   Every test asserts the same whole log of triggers, values, filters and stored rows.
// Measured on 28.5.

table 88299 "RPM ST Host"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 88300 "RPM ST Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; Kind; Option) { OptionMembers = Quote,Order; }
        field(4; Note; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 88309 "RPM ST Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' | ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM ST Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5] {%6}', Step, Rec."No.", Rec."Sell-to No.", Format(Rec.Kind, 0, 2), Rec.Note, Rec.GetFilters()));
    end;

    procedure Rows()
    var
        D: Record "RPM ST Doc";
        T: Text;
    begin
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3,%4]', D."No.", D."Sell-to No.", Format(D.Kind, 0, 2), D.Note);
            until D.Next() = 0;
        Add('rows ' + T);
    end;
}

page 88301 "RPM ST Plain"
{
    PageType = Document;
    SourceTable = "RPM ST Doc";
    SourceTableView = where(Kind = filter(Order));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Note; Rec.Note) { }
        }
    }

    trigger OnOpenPage() begin Log.Doc('open', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); Rec."Sell-to No." := 'H1'; Rec.Kind := Rec.Kind::Order; end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM ST Log";
}

page 88302 "RPM ST Terms"
{
    PageType = Document;
    SourceTable = "RPM ST Doc";
    SourceTableView = where(Kind = filter(Order));
    ApplicationArea = All;
    AdditionalSearchTerms = 'Sales Commitment, Sale Order, Client Order';

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Note; Rec.Note) { }
        }
    }

    trigger OnOpenPage() begin Log.Doc('open', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); Rec."Sell-to No." := 'H1'; Rec.Kind := Rec.Kind::Order; end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM ST Log";
}

page 88303 "RPM ST TermsML"
{
    PageType = Document;
    SourceTable = "RPM ST Doc";
    SourceTableView = where(Kind = filter(Order));
    ApplicationArea = All;
    AdditionalSearchTermsML = ENU = 'Sales Commitment, Sale Order', DEU = 'Auftrag';

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Note; Rec.Note) { }
        }
    }

    trigger OnOpenPage() begin Log.Doc('open', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); Rec."Sell-to No." := 'H1'; Rec.Kind := Rec.Kind::Order; end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM ST Log";
}

page 88304 "RPM ST Order"
{
    Caption = 'RPM ST Order';
    PageType = Document;
    RefreshOnActivate = true;
    SourceTable = "RPM ST Doc";
    SourceTableView = where(Kind = filter(Order));
    AdditionalSearchTerms = 'Sales Commitment, Sale Order, Client Order';
    AboutTitle = 'About this order';
    AboutText = 'Fill in the order.';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Sell; Rec."Sell-to No.") { }
            field(Note; Rec.Note) { }
        }
    }

    trigger OnOpenPage() begin Log.Doc('open', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); Rec."Sell-to No." := 'H1'; Rec.Kind := Rec.Kind::Order; end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM ST Log";
}

page 88311 "RPM ST Host Plain"
{
    PageType = Card;
    SourceTable = "RPM ST Host";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewPlain) { RunObject = page "RPM ST Plain"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewTerms) { RunObject = page "RPM ST Terms"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewML) { RunObject = page "RPM ST TermsML"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 88312 "RPM ST Host Terms"
{
    PageType = Card;
    SourceTable = "RPM ST Host";
    ApplicationArea = All;
    AdditionalSearchTerms = 'Customer Profile, Client Details';

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewPlain) { RunObject = page "RPM ST Plain"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewTerms) { RunObject = page "RPM ST Terms"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewML) { RunObject = page "RPM ST TermsML"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 88313 "RPM ST Host ML"
{
    PageType = Card;
    SourceTable = "RPM ST Host";
    ApplicationArea = All;
    AdditionalSearchTermsML = ENU = 'Customer Profile, Client Details', DEU = 'Debitor';

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewPlain) { RunObject = page "RPM ST Plain"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewTerms) { RunObject = page "RPM ST Terms"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(NewML) { RunObject = page "RPM ST TermsML"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 88308 "RPM ST Host Card"
{
    Caption = 'RPM ST Host Card';
    PageType = Card;
    RefreshOnActivate = true;
    SourceTable = "RPM ST Host";
    AdditionalSearchTerms = 'Customer Profile, Client Details';
    AboutTitle = 'About the host';
    AboutText = 'Manage the host.';
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }

    actions
    {
        area(Processing)
        {
            action(NewOrder) { RunObject = page "RPM ST Order"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 88310 "RPM Create Search Terms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM ST Log";

    local procedure Seed()
    var
        Host: Record "RPM ST Host";
        Doc: Record "RPM ST Doc";
    begin
        Doc.DeleteAll();
        Host.DeleteAll();
        Host."No." := 'H1';
        Host.Insert();
        Commit();
        Log.Reset();
    end;

    local procedure Check(Got: Text)
    var
        Same: Label 'open [,H1,0,] {Sell-to No.: H1} | new [,,0,] {Sell-to No.: H1} | cur [,H1,1,] {Sell-to No.: H1} | value ,H1, | ins [,H1,1,] {Sell-to No.: H1} | > close | mod [,H1,1,N1] {Sell-to No.: H1} | rows [,H1,1,N1] | ', Locked = true;
    begin
        Assert.AreEqual(Same, Got, 'log');
    end;

    local procedure Plain(var P: TestPage "RPM ST Plain"): Text
    begin
        Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Note.Value);
        P.Note.SetValue('N1');
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    local procedure Terms(var P: TestPage "RPM ST Terms"): Text
    begin
        Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Note.Value);
        P.Note.SetValue('N1');
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    local procedure TermsML(var P: TestPage "RPM ST TermsML"): Text
    begin
        Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Note.Value);
        P.Note.SetValue('N1');
        Log.Add('> close');
        P.Close();
        Log.Rows();
        exit(Log.Get());
    end;

    [Test]
    procedure Plain_Plain()
    var
        H: TestPage "RPM ST Host Plain";
        P: TestPage "RPM ST Plain";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewPlain.Invoke(); Check(Plain(P));
    end;

    [Test]
    procedure Plain_Terms()
    var
        H: TestPage "RPM ST Host Plain";
        P: TestPage "RPM ST Terms";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewTerms.Invoke(); Check(Terms(P));
    end;

    [Test]
    procedure Plain_ML()
    var
        H: TestPage "RPM ST Host Plain";
        P: TestPage "RPM ST TermsML";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewML.Invoke(); Check(TermsML(P));
    end;

    [Test]
    procedure Terms_Plain()
    var
        H: TestPage "RPM ST Host Terms";
        P: TestPage "RPM ST Plain";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewPlain.Invoke(); Check(Plain(P));
    end;

    [Test]
    procedure Terms_Terms()
    var
        H: TestPage "RPM ST Host Terms";
        P: TestPage "RPM ST Terms";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewTerms.Invoke(); Check(Terms(P));
    end;

    [Test]
    procedure Terms_ML()
    var
        H: TestPage "RPM ST Host Terms";
        P: TestPage "RPM ST TermsML";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewML.Invoke(); Check(TermsML(P));
    end;

    [Test]
    procedure ML_Plain()
    var
        H: TestPage "RPM ST Host ML";
        P: TestPage "RPM ST Plain";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewPlain.Invoke(); Check(Plain(P));
    end;

    [Test]
    procedure ML_Terms()
    var
        H: TestPage "RPM ST Host ML";
        P: TestPage "RPM ST Terms";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewTerms.Invoke(); Check(Terms(P));
    end;

    [Test]
    procedure ML_ML()
    var
        H: TestPage "RPM ST Host ML";
        P: TestPage "RPM ST TermsML";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewML.Invoke(); Check(TermsML(P));
    end;

    [Test]
    procedure Card_Order()
    var
        H: TestPage "RPM ST Host Card";
        P: TestPage "RPM ST Order";
    begin
        Seed(); H.OpenEdit(); P.Trap(); H.NewOrder.Invoke();
        Log.Add('value ' + P."No.".Value + ',' + P.Sell.Value + ',' + P.Note.Value);
        P.Note.SetValue('N1');
        Log.Add('> close');
        P.Close();
        Log.Rows();
        Check(Log.Get());
    end;
}
