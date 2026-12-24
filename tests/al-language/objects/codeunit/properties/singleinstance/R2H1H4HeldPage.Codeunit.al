// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al (IncludeSender)
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: none; own objects "R2 *"
// Probe (values measured on a local BC 28.5; the CI legs of this pull request measure 27.5, 28.5 and 29.0).
// Area: a page left open at the end of a test and held by a SingleInstance codeunit (the sender of an IncludeSender event).
//   H1: the part's page methods (Update, SetRecord, SaveRecord, Close) after TestPage.Close() and after the end of the test, with a
//       hidden part, a ListPart, a List host, a temporary source and a Document with extension close triggers.
//   H2: Clear of the TestPage and of the held Page variable (clean, a changed value, a new key, a raised SetValue).
//   H3: an error in each close and save trigger and subscriber of a Card, a Document and a List.
//   H4: a Document with no, one or both close triggers, with and without a part, with unsaved and new values.
//   The tests run in pairs in declaration order in one session: A_<cell> saves the log in the SingleInstance codeunit "R2 Subs"
//   and asserts nothing by design; B_<cell> reads it. Run alone, a B test fails. The H1_..._close_ tests are single.
// Observed: a.open (log up to the end of A_), a.end (what ran after it), rows (the stored rows), op (the part op after that).
// local object: the page triggers, the page extension and the SingleInstance holder are what the probe checks
// BC versions: 27, 28, 29
// singleinstance-shared-on-purpose: "R2 Subs" holds the pages of the cells; one test codeunit clears what an earlier one held, and Z_Forgot reads that

table 64915 "R2 Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Qty; Integer) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
    trigger OnInsert()
    var
        Subs: Codeunit "R2 Subs";
    begin
        Subs.Hit('t.ins', '');
    end;

    trigger OnModify()
    var
        Subs: Codeunit "R2 Subs";
    begin
        Subs.Hit('t.mod', '');
    end;
}

page 64916 "R2 Part"
{
    PageType = CardPart;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
        }
    }
    var
        Subs: Codeunit "R2 Subs";

    trigger OnOpenPage()
    begin
        Subs.Add('p.open');
    end;

    trigger OnClosePage()
    begin
        Subs.Add('p.close');
    end;

    procedure Op(Which: Integer): Text
    begin
        Subs.Add('p.op' + Format(Which) + '(' + Rec."No." + ',' + Rec.Name + ')');
        case Which of
            1:
                CurrPage.Update(false);
            3:
                CurrPage.SetRecord(Rec);
            4:
                CurrPage.SaveRecord();
            5:
                CurrPage.Close();
        end;
        Subs.Add('p.done' + Format(Which) + '(' + Rec."No." + ',' + Rec.Name + ')');
        exit(Rec."No.");
    end;
}

page 64917 "R2 LPart"
{
    PageType = ListPart;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";

    trigger OnOpenPage()
    begin
        Subs.Add('p.open');
    end;

    trigger OnClosePage()
    begin
        Subs.Add('p.close');
    end;

    procedure Op(Which: Integer): Text
    begin
        Subs.Add('p.op' + Format(Which) + '(' + Rec."No." + ',' + Rec.Name + ')');
        case Which of
            1:
                CurrPage.Update(false);
            3:
                CurrPage.SetRecord(Rec);
            4:
                CurrPage.SaveRecord();
            5:
                CurrPage.Close();
        end;
        Subs.Add('p.done' + Format(Which) + '(' + Rec."No." + ',' + Rec.Name + ')');
        exit(Rec."No.");
    end;
}

page 64918 "R2 CardT"
{
    PageType = Card;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Subs.Hit('c.insert', '(' + Rec."No." + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Subs.Hit('c.modify', '(' + Rec."No." + ',' + Rec.Name + ')');
        exit(true);
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64919 "R2 DocT"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Subs.Hit('c.insert', '(' + Rec."No." + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Subs.Hit('c.modify', '(' + Rec."No." + ',' + Rec.Name + ')');
        exit(true);
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64920 "R2 ListT"
{
    PageType = List;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Subs.Hit('c.insert', '(' + Rec."No." + ')');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Subs.Hit('c.modify', '(' + Rec."No." + ',' + Rec.Name + ')');
        exit(true);
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64921 "R2 CardN"
{
    PageType = Card;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64922 "R2 DocN"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64923 "R2 ListN"
{
    PageType = List;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64924 "R2 DocQ"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64925 "R2 DocC"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64926 "R2 DocNP"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64927 "R2 CardHid"
{
    PageType = Card;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
                Visible = ShowFact;
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64928 "R2 CardLP"
{
    PageType = Card;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 LPart")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64929 "R2 CardTmp"
{
    PageType = Card;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Rec."No." := 'T1';
        Rec.Name := 'tmp';
        Rec.Insert();
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Subs.Hit('c.qc', '(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Subs.Hit('c.close', '(' + Rec."No." + ',' + Rec.Name + ')');
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

page 64930 "R2 DocX"
{
    PageType = Document;
    SourceTable = "R2 Doc";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Rec.Qty < 0 then
                            Error('neg');
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "R2 Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
    var
        Subs: Codeunit "R2 Subs";
        ShowFact: Boolean;

    trigger OnOpenPage()
    begin
        Subs.Add('c.open');
        OnHostGotRecord();
    end;

    procedure PartOp(Which: Integer)
    begin
        Subs.Add('c.partop(' + Format(Which) + ')');
        Subs.SetResult(CurrPage.Fact.Page.Op(Which));
    end;

    [IntegrationEvent(true, false)]
    local procedure OnHostGotRecord()
    begin
    end;
}

pageextension 64931 "R2 DocX Ext" extends "R2 DocX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Subs: Codeunit "R2 Subs";
    begin
        Subs.Add('x.qc');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Subs: Codeunit "R2 Subs";
    begin
        Subs.Add('x.close');
    end;
}

codeunit 64932 "R2 Subs"
{
    SingleInstance = true;

    var
        H1: Page "R2 CardT";
        H2: Page "R2 DocT";
        H3: Page "R2 ListT";
        H4: Page "R2 CardN";
        H5: Page "R2 DocN";
        H6: Page "R2 ListN";
        H7: Page "R2 DocQ";
        H8: Page "R2 DocC";
        H9: Page "R2 DocNP";
        H10: Page "R2 CardHid";
        H11: Page "R2 CardLP";
        H12: Page "R2 CardTmp";
        H13: Page "R2 DocX";
        ErrAt: Text;
        Result: Text;
        Log: Text;
        LastKey: Text;
        Forgot: Text;
        Saved: Dictionary of [Text, Text];
        Tails: Dictionary of [Text, Text];

    procedure Setup(NewErrAt: Text)
    begin
        ErrAt := '';
        if LastKey <> '' then
            Tails.Set(LastKey, Log);
        Log := '';
        ForgetAll();
        if Log <> '' then
            Forgot += LastKey + '{' + Log + '}';
        Log := '';
        LastKey := '';
        Result := '';
        ErrAt := NewErrAt;
    end;

    procedure TakeForgot(): Text
    begin
        exit(Forgot);
    end;

    local procedure ForgetAll()
    begin
        Clear(H1);
        Clear(H2);
        Clear(H3);
        Clear(H4);
        Clear(H5);
        Clear(H6);
        Clear(H7);
        Clear(H8);
        Clear(H9);
        Clear(H10);
        Clear(H11);
        Clear(H12);
        Clear(H13);
    end;

    procedure Forget(Kind: Integer)
    begin
        case Kind of
            1:
                Clear(H1);
            2:
                Clear(H2);
            3:
                Clear(H3);
            4:
                Clear(H4);
            5:
                Clear(H5);
            6:
                Clear(H6);
            7:
                Clear(H7);
            8:
                Clear(H8);
            9:
                Clear(H9);
            10:
                Clear(H10);
            11:
                Clear(H11);
            12:
                Clear(H12);
            13:
                Clear(H13);
        end;
    end;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Hit(Name: Text; Detail: Text)
    begin
        Log += Name + Detail + ';';
        if Name = ErrAt then
            Error('err-' + Name);
    end;

    procedure Save(NewKey: Text)
    begin
        Saved.Set(NewKey, Log);
        LastKey := NewKey;
        Log := '';
    end;

    procedure TakeSaved(K: Text): Text
    begin
        if Saved.ContainsKey(K) then
            exit(Saved.Get(K));
        exit('<none>');
    end;

    procedure TakeEnd(K: Text): Text
    var
        R: Text;
    begin
        if Tails.ContainsKey(K) then
            exit(Tails.Get(K));
        R := Log;
        Log := '';
        exit(R);
    end;

    procedure TakeLog(): Text
    var
        R: Text;
    begin
        R := Log;
        Log := '';
        exit(R);
    end;

    procedure SetResult(T: Text)
    begin
        Result := T;
    end;

    procedure GetResult(): Text
    begin
        exit(Result);
    end;

    procedure RunOp(Kind: Integer; Which: Integer)
    begin
        case Kind of
            1:
                H1.PartOp(Which);
            2:
                H2.PartOp(Which);
            3:
                H3.PartOp(Which);
            9:
                H9.PartOp(Which);
            10:
                H10.PartOp(Which);
            11:
                H11.PartOp(Which);
            12:
                H12.PartOp(Which);
            13:
                H13.PartOp(Which);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardT", OnHostGotRecord, '', false, false)]
    local procedure Hold1(sender: Page "R2 CardT")
    begin
        H1 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardT", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc1()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardT", OnClosePageEvent, '', false, false)]
    local procedure Close1()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocT", OnHostGotRecord, '', false, false)]
    local procedure Hold2(sender: Page "R2 DocT")
    begin
        H2 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocT", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc2()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocT", OnClosePageEvent, '', false, false)]
    local procedure Close2()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListT", OnHostGotRecord, '', false, false)]
    local procedure Hold3(sender: Page "R2 ListT")
    begin
        H3 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListT", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc3()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListT", OnClosePageEvent, '', false, false)]
    local procedure Close3()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardN", OnHostGotRecord, '', false, false)]
    local procedure Hold4(sender: Page "R2 CardN")
    begin
        H4 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardN", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc4()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardN", OnClosePageEvent, '', false, false)]
    local procedure Close4()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocN", OnHostGotRecord, '', false, false)]
    local procedure Hold5(sender: Page "R2 DocN")
    begin
        H5 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocN", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc5()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocN", OnClosePageEvent, '', false, false)]
    local procedure Close5()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListN", OnHostGotRecord, '', false, false)]
    local procedure Hold6(sender: Page "R2 ListN")
    begin
        H6 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListN", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc6()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 ListN", OnClosePageEvent, '', false, false)]
    local procedure Close6()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocQ", OnHostGotRecord, '', false, false)]
    local procedure Hold7(sender: Page "R2 DocQ")
    begin
        H7 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocQ", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc7()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocQ", OnClosePageEvent, '', false, false)]
    local procedure Close7()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocC", OnHostGotRecord, '', false, false)]
    local procedure Hold8(sender: Page "R2 DocC")
    begin
        H8 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocC", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc8()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocC", OnClosePageEvent, '', false, false)]
    local procedure Close8()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocNP", OnHostGotRecord, '', false, false)]
    local procedure Hold9(sender: Page "R2 DocNP")
    begin
        H9 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocNP", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc9()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocNP", OnClosePageEvent, '', false, false)]
    local procedure Close9()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardHid", OnHostGotRecord, '', false, false)]
    local procedure Hold10(sender: Page "R2 CardHid")
    begin
        H10 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardHid", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc10()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardHid", OnClosePageEvent, '', false, false)]
    local procedure Close10()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardLP", OnHostGotRecord, '', false, false)]
    local procedure Hold11(sender: Page "R2 CardLP")
    begin
        H11 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardLP", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc11()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardLP", OnClosePageEvent, '', false, false)]
    local procedure Close11()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardTmp", OnHostGotRecord, '', false, false)]
    local procedure Hold12(sender: Page "R2 CardTmp")
    begin
        H12 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardTmp", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc12()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 CardTmp", OnClosePageEvent, '', false, false)]
    local procedure Close12()
    begin
        Hit('sub.close', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocX", OnHostGotRecord, '', false, false)]
    local procedure Hold13(sender: Page "R2 DocX")
    begin
        H13 := sender;
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocX", OnQueryClosePageEvent, '', false, false)]
    local procedure Qc13()
    begin
        Add('sub.qclose');
    end;

    [EventSubscriber(ObjectType::Page, Page::"R2 DocX", OnClosePageEvent, '', false, false)]
    local procedure Close13()
    begin
        Hit('sub.close', '');
    end;
}

codeunit 64933 "R2 H1 Ops After Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Subs: Codeunit "R2 Subs";
        Assert: Codeunit Assert;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardHid_close_Upd()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(10, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardHid_end_Upd()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardHid_end_Upd');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardHid_end_Upd()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardHid_end_Upd'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardHid_end_Upd'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(10, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardHid_close_SetRec()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(10, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardHid_end_SetRec()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardHid_end_SetRec');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardHid_end_SetRec()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardHid_end_SetRec'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardHid_end_SetRec'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(10, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardHid_close_Save()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(10, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardHid_end_Save()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardHid_end_Save');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardHid_end_Save()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardHid_end_Save'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardHid_end_Save'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(10, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardHid_close_Close()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(10, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardHid_end_Close()
    var
        Host: TestPage "R2 CardHid";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardHid_end_Close');
    end;

    // CLAIM: a Card with close triggers and a hidden CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardHid_end_Close()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardHid_end_Close'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardHid_end_Close'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(10, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardLP_close_Upd()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(11, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardLP_end_Upd()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardLP_end_Upd');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardLP_end_Upd()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardLP_end_Upd'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardLP_end_Upd'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(11, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardLP_close_SetRec()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(11, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardLP_end_SetRec()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardLP_end_SetRec');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardLP_end_SetRec()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardLP_end_SetRec'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardLP_end_SetRec'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(11, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardLP_close_Save()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(11, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardLP_end_Save()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardLP_end_Save');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardLP_end_Save()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardLP_end_Save'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardLP_end_Save'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(11, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardLP_close_Close()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(11, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardLP_end_Close()
    var
        Host: TestPage "R2 CardLP";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardLP_end_Close');
    end;

    // CLAIM: a Card with close triggers and a ListPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardLP_end_Close()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardLP_end_Close'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_CardLP_end_Close'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(11, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_ListT_close_Upd()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(3, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_ListT_end_Upd()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_ListT_end_Upd');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_ListT_end_Upd()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_ListT_end_Upd'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_ListT_end_Upd'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(3, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_ListT_close_SetRec()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(3, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_ListT_end_SetRec()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_ListT_end_SetRec');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_ListT_end_SetRec()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_ListT_end_SetRec'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_ListT_end_SetRec'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(3, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_ListT_close_Save()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(3, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_ListT_end_Save()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_ListT_end_Save');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_ListT_end_Save()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_ListT_end_Save'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_ListT_end_Save'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(3, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_ListT_close_Close()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(3, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_ListT_end_Close()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_ListT_end_Close');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_ListT_end_Close()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_ListT_end_Close'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H1_ListT_end_Close'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(3, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns T1 and runs "c.partop(1);p.op1(T1,);p.done1(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardTmp_close_Upd()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(12, 1, 'ok:T1', 'c.partop(1);p.op1(T1,);p.done1(T1,);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardTmp_end_Upd()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardTmp_end_Upd');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.Update(false) returns T1 and runs "c.partop(1);p.op1(T1,);p.done1(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardTmp_end_Upd()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardTmp_end_Upd'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeEnd('H1_CardTmp_end_Upd'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(12, 1, 'ok:T1', 'c.partop(1);p.op1(T1,);p.done1(T1,);');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns T1 and runs "c.partop(3);p.op3(T1,);p.done3(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardTmp_close_SetRec()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(12, 3, 'ok:T1', 'c.partop(3);p.op3(T1,);p.done3(T1,);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardTmp_end_SetRec()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardTmp_end_SetRec');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.SetRecord returns T1 and runs "c.partop(3);p.op3(T1,);p.done3(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardTmp_end_SetRec()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardTmp_end_SetRec'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeEnd('H1_CardTmp_end_SetRec'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(12, 3, 'ok:T1', 'c.partop(3);p.op3(T1,);p.done3(T1,);');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns T1 and runs "c.partop(4);p.op4(T1,);p.done4(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardTmp_close_Save()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(12, 4, 'ok:T1', 'c.partop(4);p.op4(T1,);p.done4(T1,);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardTmp_end_Save()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardTmp_end_Save');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns T1 and runs "c.partop(4);p.op4(T1,);p.done4(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardTmp_end_Save()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardTmp_end_Save'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeEnd('H1_CardTmp_end_Save'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(12, 4, 'ok:T1', 'c.partop(4);p.op4(T1,);p.done4(T1,);');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.Close returns T1 and runs "c.partop(5);p.op5(T1,);p.done5(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_CardTmp_close_Close()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeLog(), 'log');
        AssertOp(12, 5, 'ok:T1', 'c.partop(5);p.op5(T1,);p.done5(T1,);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_CardTmp_end_Close()
    var
        Host: TestPage "R2 CardTmp";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_CardTmp_end_Close');
    end;

    // CLAIM: a Card with close triggers, a temporary source and a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;"; then a part procedure that runs CurrPage.Close returns T1 and runs "c.partop(5);p.op5(T1,);p.done5(T1,);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_CardTmp_end_Close()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_CardTmp_end_Close'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(T1,tmp);sub.close;', Subs.TakeEnd('H1_CardTmp_end_Close'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(12, 5, 'ok:T1', 'c.partop(5);p.op5(T1,);p.done5(T1,);');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_DocX_close_Upd()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeLog(), 'log');
        AssertOp(13, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_DocX_end_Upd()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_DocX_end_Upd');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_DocX_end_Upd()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_DocX_end_Upd'), 'a.open');
        Assert.AreEqual('x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeEnd('H1_DocX_end_Upd'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(13, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_DocX_close_SetRec()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeLog(), 'log');
        AssertOp(13, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_DocX_end_SetRec()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_DocX_end_SetRec');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.SetRecord returns H1 and runs "c.partop(3);p.op3(H1,one);p.done3(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_DocX_end_SetRec()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_DocX_end_SetRec'), 'a.open');
        Assert.AreEqual('x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeEnd('H1_DocX_end_SetRec'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(13, 3, 'ok:H1', 'c.partop(3);p.op3(H1,one);p.done3(H1,one);');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_DocX_close_Save()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeLog(), 'log');
        AssertOp(13, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_DocX_end_Save()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_DocX_end_Save');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.SaveRecord returns H1 and runs "c.partop(4);p.op4(H1,one);p.done4(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_DocX_end_Save()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_DocX_end_Save'), 'a.open');
        Assert.AreEqual('x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeEnd('H1_DocX_end_Save'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(13, 4, 'ok:H1', 'c.partop(4);p.op4(H1,one);p.done4(H1,one);');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: OpenView and TestPage.Close() run "c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure H1_DocX_close_Close()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Host.Close();
        Assert.AreEqual('c.open;p.open;x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeLog(), 'log');
        AssertOp(13, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H1_DocX_end_Close()
    var
        Host: TestPage "R2 DocX";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H1_DocX_end_Close');
    end;

    // CLAIM: a Document whose close triggers come from a page extension, with a CardPart, one stored row: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "x.qc;sub.qclose;p.close;x.close;sub.close;"; then a part procedure that runs CurrPage.Close returns H1 and runs "c.partop(5);p.op5(H1,one);p.done5(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H1_DocX_end_Close()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H1_DocX_end_Close'), 'a.open');
        Assert.AreEqual('x.qc;sub.qclose;p.close;x.close;sub.close;', Subs.TakeEnd('H1_DocX_end_Close'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(13, 5, 'ok:H1', 'c.partop(5);p.op5(H1,one);p.done5(H1,one);');
    end;

    [TryFunction]
    local procedure TryOp(Kind: Integer; Which: Integer)
    begin
        Subs.RunOp(Kind, Which);
    end;

    local procedure AssertOp(Kind: Integer; Which: Integer; Expected: Text; ExpectedLog: Text)
    begin
        Subs.SetResult('');
        if not TryOp(Kind, Which) then
            Error('op failed: %1', GetLastErrorText());
        Assert.AreEqual(Expected, 'ok:' + Subs.GetResult(), 'op');
        Assert.AreEqual(ExpectedLog, Subs.TakeLog(), 'op.log');
    end;

    local procedure Rows() R: Text
    var
        Doc: Record "R2 Doc";
    begin
        if Doc.FindSet() then
            repeat
                R += Doc."No." + '=' + Doc.Name + ';';
            until Doc.Next() = 0;
    end;

    local procedure Seed(WithRow: Boolean; ErrAt: Text)
    var
        Doc: Record "R2 Doc";
    begin
        Doc.DeleteAll();
        if WithRow then begin
            Doc.Init();
            Doc."No." := 'H1';
            Doc.Name := 'one';
            Doc.Qty := 1;
            Doc.Insert();
        end;
        Subs.Setup(ErrAt);
    end;
}

codeunit 64934 "R2 H2 Clear"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Subs: Codeunit "R2 Subs";
        Assert: Codeunit Assert;

    [Test]
    procedure A_H2_CardT_ClearTP_view()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenView();
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearTP_view');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView(); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;T:cleared;T:end;" and the end of the test ran ""; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H2_CardT_ClearTP_view()
    begin
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardT_ClearTP_view'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearTP_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
        AssertOp(1, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    [Test]
    procedure A_H2_CardT_ClearPg_view()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Forget(1);
        Subs.Add('T:cleared');
        if not TryReadCardT(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearPg_view');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenView(); Subs.Forget(1); Subs.Add('T:cleared'); if not TryReadCardT(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;T:cleared;tp.err=The TestPage is not open.;T:end;" and the end of the test ran ""; the stored rows are "H1=one;".
    [Test]
    procedure B_H2_CardT_ClearPg_view()
    begin
        Assert.AreEqual('c.open;p.open;c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;T:cleared;tp.err=The TestPage is not open.;T:end;', Subs.TakeSaved('H2_CardT_ClearPg_view'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearPg_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardT_ClearTP_val()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearTP_val');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;p.open;c.modify(H1,two);t.mod;c.qc(OK);sub.qclose;p.close;c.close(H1,two);sub.close;T:cleared;T:end;" and the end of the test ran ""; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardT_ClearTP_val()
    begin
        Assert.AreEqual('c.open;p.open;c.modify(H1,two);t.mod;c.qc(OK);sub.qclose;p.close;c.close(H1,two);sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardT_ClearTP_val'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearTP_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
        AssertOp(1, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    [Test]
    procedure A_H2_CardT_ClearPg_val()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Forget(1);
        Subs.Add('T:cleared');
        if not TryReadCardT(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearPg_val');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two'); Subs.Forget(1); Subs.Add('T:cleared'); if not TryReadCardT(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;p.open;c.modify(H1,two);t.mod;T:cleared;tp.name=two;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,two);sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardT_ClearPg_val()
    begin
        Assert.AreEqual('c.open;p.open;c.modify(H1,two);t.mod;T:cleared;tp.name=two;T:end;', Subs.TakeSaved('H2_CardT_ClearPg_val'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,two);sub.close;', Subs.TakeEnd('H2_CardT_ClearPg_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardT_ClearTP_raise()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenEdit();
        asserterror Host.Qty.SetValue(-1);
        Subs.Add('T:raised');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearTP_raise');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenEdit(); asserterror Host.Qty.SetValue(-1); Subs.Add('T:raised'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;p.open;T:raised;T:cleared;T:end;" and the end of the test ran ""; then a part procedure that runs CurrPage.Update(false) returns H1 and runs "c.partop(1);p.op1(H1,one);p.done1(H1,one);"; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardT_ClearTP_raise()
    begin
        Assert.AreEqual('c.open;p.open;T:raised;T:cleared;T:end;', Subs.TakeSaved('H2_CardT_ClearTP_raise'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearTP_raise'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
        AssertOp(1, 1, 'ok:H1', 'c.partop(1);p.op1(H1,one);p.done1(H1,one);');
    end;

    [Test]
    procedure A_H2_CardT_ClearPg_raise()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenEdit();
        asserterror Host.Qty.SetValue(-1);
        Subs.Add('T:raised');
        Subs.Forget(1);
        Subs.Add('T:cleared');
        if not TryReadCardT(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearPg_raise');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenEdit(); asserterror Host.Qty.SetValue(-1); Subs.Add('T:raised'); Subs.Forget(1); Subs.Add('T:cleared'); if not TryReadCardT(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;p.open;T:raised;T:cleared;tp.name=one;T:end;" and the end of the test ran ""; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardT_ClearPg_raise()
    begin
        Assert.AreEqual('c.open;p.open;T:raised;T:cleared;tp.name=one;T:end;', Subs.TakeSaved('H2_CardT_ClearPg_raise'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearPg_raise'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardT_ClearTP_key()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearTP_key');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;p.open;c.insert(N1);t.ins;c.qc(OK);sub.qclose;p.close;c.close(N1,);sub.close;T:cleared;T:end;" and the end of the test ran ""; then a part procedure that runs CurrPage.Update(false) returns  and runs "c.partop(1);p.op1(,);p.done1(,);"; the stored rows are "H1=one;N1=;".
    [Test]
    procedure B_H2_CardT_ClearTP_key()
    begin
        Assert.AreEqual('c.open;p.open;c.insert(N1);t.ins;c.qc(OK);sub.qclose;p.close;c.close(N1,);sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardT_ClearTP_key'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardT_ClearTP_key'), 'a.end');
        Assert.AreEqual('H1=one;N1=;', Rows(), 'rows');
        AssertOp(1, 1, 'ok:', 'c.partop(1);p.op1(,);p.done1(,);');
    end;

    [Test]
    procedure A_H2_CardT_ClearPg_key()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Forget(1);
        Subs.Add('T:cleared');
        if not TryReadCardT(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardT_ClearPg_key');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Subs.Forget(1); Subs.Add('T:cleared'); if not TryReadCardT(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;p.open;c.insert(N1);t.ins;T:cleared;tp.name=;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(N1,);sub.close;"; the stored rows are "H1=one;N1=;".
    [Test]
    procedure B_H2_CardT_ClearPg_key()
    begin
        Assert.AreEqual('c.open;p.open;c.insert(N1);t.ins;T:cleared;tp.name=;T:end;', Subs.TakeSaved('H2_CardT_ClearPg_key'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(N1,);sub.close;', Subs.TakeEnd('H2_CardT_ClearPg_key'), 'a.end');
        Assert.AreEqual('H1=one;N1=;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearTP_view()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenView();
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearTP_view');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenView(); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;sub.qclose;sub.close;T:cleared;T:end;" and the end of the test ran ""; the stored rows are "H1=one;".
    [Test]
    procedure B_H2_CardN_ClearTP_view()
    begin
        Assert.AreEqual('c.open;sub.qclose;sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardN_ClearTP_view'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearTP_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearPg_view()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Forget(4);
        Subs.Add('T:cleared');
        if not TryReadCardN(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearPg_view');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenView(); Subs.Forget(4); Subs.Add('T:cleared'); if not TryReadCardN(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;sub.qclose;sub.close;T:cleared;tp.err=The TestPage is not open.;T:end;" and the end of the test ran ""; the stored rows are "H1=one;".
    [Test]
    procedure B_H2_CardN_ClearPg_view()
    begin
        Assert.AreEqual('c.open;sub.qclose;sub.close;T:cleared;tp.err=The TestPage is not open.;T:end;', Subs.TakeSaved('H2_CardN_ClearPg_view'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearPg_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearTP_val()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearTP_val');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;t.mod;sub.qclose;sub.close;T:cleared;T:end;" and the end of the test ran ""; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardN_ClearTP_val()
    begin
        Assert.AreEqual('c.open;t.mod;sub.qclose;sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardN_ClearTP_val'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearTP_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearPg_val()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Forget(4);
        Subs.Add('T:cleared');
        if not TryReadCardN(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearPg_val');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two'); Subs.Forget(4); Subs.Add('T:cleared'); if not TryReadCardN(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;t.mod;T:cleared;tp.name=two;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardN_ClearPg_val()
    begin
        Assert.AreEqual('c.open;t.mod;T:cleared;tp.name=two;T:end;', Subs.TakeSaved('H2_CardN_ClearPg_val'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H2_CardN_ClearPg_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearTP_raise()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenEdit();
        asserterror Host.Qty.SetValue(-1);
        Subs.Add('T:raised');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearTP_raise');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenEdit(); asserterror Host.Qty.SetValue(-1); Subs.Add('T:raised'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;T:raised;T:cleared;T:end;" and the end of the test ran ""; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardN_ClearTP_raise()
    begin
        Assert.AreEqual('c.open;T:raised;T:cleared;T:end;', Subs.TakeSaved('H2_CardN_ClearTP_raise'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearTP_raise'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearPg_raise()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenEdit();
        asserterror Host.Qty.SetValue(-1);
        Subs.Add('T:raised');
        Subs.Forget(4);
        Subs.Add('T:cleared');
        if not TryReadCardN(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearPg_raise');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenEdit(); asserterror Host.Qty.SetValue(-1); Subs.Add('T:raised'); Subs.Forget(4); Subs.Add('T:cleared'); if not TryReadCardN(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;T:raised;T:cleared;tp.name=one;T:end;" and the end of the test ran ""; the stored rows are "H1=two;".
    [Test]
    procedure B_H2_CardN_ClearPg_raise()
    begin
        Assert.AreEqual('c.open;T:raised;T:cleared;tp.name=one;T:end;', Subs.TakeSaved('H2_CardN_ClearPg_raise'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearPg_raise'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearTP_key()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Clear(Host);
        Subs.Add('T:cleared');
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearTP_key');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Clear(Host); Subs.Add('T:cleared');" the test itself ran "c.open;t.ins;sub.qclose;sub.close;T:cleared;T:end;" and the end of the test ran ""; the stored rows are "H1=one;N1=;".
    [Test]
    procedure B_H2_CardN_ClearTP_key()
    begin
        Assert.AreEqual('c.open;t.ins;sub.qclose;sub.close;T:cleared;T:end;', Subs.TakeSaved('H2_CardN_ClearTP_key'), 'a.open');
        Assert.AreEqual('', Subs.TakeEnd('H2_CardN_ClearTP_key'), 'a.end');
        Assert.AreEqual('H1=one;N1=;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H2_CardN_ClearPg_key()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Forget(4);
        Subs.Add('T:cleared');
        if not TryReadCardN(Host) then
            Subs.Add('tp.err=' + GetLastErrorText());
        Subs.Add('T:end');
        Subs.Save('H2_CardN_ClearPg_key');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Subs.Forget(4); Subs.Add('T:cleared'); if not TryReadCardN(Host) then Subs.Add('tp.err=' + GetLastErrorText());" the test itself ran "c.open;t.ins;T:cleared;tp.name=;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=one;N1=;".
    [Test]
    procedure B_H2_CardN_ClearPg_key()
    begin
        Assert.AreEqual('c.open;t.ins;T:cleared;tp.name=;T:end;', Subs.TakeSaved('H2_CardN_ClearPg_key'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H2_CardN_ClearPg_key'), 'a.end');
        Assert.AreEqual('H1=one;N1=;', Rows(), 'rows');
    end;

    [TryFunction]
    local procedure TryReadCardT(var P: TestPage "R2 CardT")
    begin
        Subs.Add('tp.name=' + P.Name.Value);
    end;

    [TryFunction]
    local procedure TryReadCardN(var P: TestPage "R2 CardN")
    begin
        Subs.Add('tp.name=' + P.Name.Value);
    end;

    [TryFunction]
    local procedure TryOp(Kind: Integer; Which: Integer)
    begin
        Subs.RunOp(Kind, Which);
    end;

    local procedure AssertOp(Kind: Integer; Which: Integer; Expected: Text; ExpectedLog: Text)
    begin
        Subs.SetResult('');
        if not TryOp(Kind, Which) then
            Error('op failed: %1', GetLastErrorText());
        Assert.AreEqual(Expected, 'ok:' + Subs.GetResult(), 'op');
        Assert.AreEqual(ExpectedLog, Subs.TakeLog(), 'op.log');
    end;

    local procedure Rows() R: Text
    var
        Doc: Record "R2 Doc";
    begin
        if Doc.FindSet() then
            repeat
                R += Doc."No." + '=' + Doc.Name + ';';
            until Doc.Next() = 0;
    end;

    local procedure Seed(WithRow: Boolean; ErrAt: Text)
    var
        Doc: Record "R2 Doc";
    begin
        Doc.DeleteAll();
        if WithRow then begin
            Doc.Init();
            Doc."No." := 'H1';
            Doc.Name := 'one';
            Doc.Qty := 1;
            Doc.Insert();
        end;
        Subs.Setup(ErrAt);
    end;
}

codeunit 64935 "R2 H3 Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Subs: Codeunit "R2 Subs";
        Assert: Codeunit Assert;

    [Test]
    procedure A_H3_CardT_new_ErrClose()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(false, 'c.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_CardT_new_ErrClose');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.close: after "Host.OpenNew();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(,);"; the stored rows are "".
    [Test]
    procedure B_H3_CardT_new_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_CardT_new_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(,);', Subs.TakeEnd('H3_CardT_new_ErrClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardT_view_ErrClose()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, 'c.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_CardT_view_ErrClose');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_CardT_view_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_CardT_view_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);', Subs.TakeEnd('H3_CardT_view_ErrClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardT_view_ErrSubClose()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_CardT_view_ErrSubClose');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_CardT_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_CardT_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H3_CardT_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardN_view_ErrSubClose()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_CardN_view_ErrSubClose');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_CardN_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_CardN_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_CardN_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardN_empty_ErrSubClose()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(false, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_CardN_empty_ErrSubClose');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, no stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_CardN_empty_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_CardN_empty_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_CardN_empty_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardN_new_ErrSubClose()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(false, 'sub.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_CardN_new_ErrSubClose');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, no stored row, an Error armed in sub.close: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_CardN_new_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_CardN_new_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_CardN_new_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardT_key_ErrInsert()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(false, 'c.insert');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_CardT_key_ErrInsert');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.insert: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.insert(N1);"; the stored rows are "".
    [Test]
    procedure B_H3_CardT_key_ErrInsert()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_CardT_key_ErrInsert'), 'a.open');
        Assert.AreEqual('c.insert(N1);', Subs.TakeEnd('H3_CardT_key_ErrInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardN_key_ErrTabInsert()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(false, 't.ins');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_CardN_key_ErrTabInsert');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, no stored row, an Error armed in t.ins: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;T:end;" and the end of the test ran "t.ins;"; the stored rows are "".
    [Test]
    procedure B_H3_CardN_key_ErrTabInsert()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_CardN_key_ErrTabInsert'), 'a.open');
        Assert.AreEqual('t.ins;', Subs.TakeEnd('H3_CardN_key_ErrTabInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardT_val_ErrModify()
    var
        Host: TestPage "R2 CardT";
    begin
        Seed(true, 'c.modify');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_CardT_val_ErrModify');
    end;

    // CLAIM: a Card with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.modify: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.modify(H1,two);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_CardT_val_ErrModify()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_CardT_val_ErrModify'), 'a.open');
        Assert.AreEqual('c.modify(H1,two);', Subs.TakeEnd('H3_CardT_val_ErrModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_CardN_val_ErrTabModify()
    var
        Host: TestPage "R2 CardN";
    begin
        Seed(true, 't.mod');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_CardN_val_ErrTabModify');
    end;

    // CLAIM: a Card without page triggers for close or save and without a part, one stored row, an Error armed in t.mod: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_CardN_val_ErrTabModify()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_CardN_val_ErrTabModify'), 'a.open');
        Assert.AreEqual('t.mod;', Subs.TakeEnd('H3_CardN_val_ErrTabModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocT_new_ErrClose()
    var
        Host: TestPage "R2 DocT";
    begin
        Seed(false, 'c.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_DocT_new_ErrClose');
    end;

    // CLAIM: a Document with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.close: after "Host.OpenNew();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(,);"; the stored rows are "".
    [Test]
    procedure B_H3_DocT_new_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_DocT_new_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(,);', Subs.TakeEnd('H3_DocT_new_ErrClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocT_view_ErrClose()
    var
        Host: TestPage "R2 DocT";
    begin
        Seed(true, 'c.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_DocT_view_ErrClose');
    end;

    // CLAIM: a Document with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_DocT_view_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_DocT_view_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);', Subs.TakeEnd('H3_DocT_view_ErrClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocT_view_ErrSubClose()
    var
        Host: TestPage "R2 DocT";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_DocT_view_ErrSubClose');
    end;

    // CLAIM: a Document with close, insert and modify triggers and a CardPart, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_DocT_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_DocT_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H3_DocT_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocN_view_ErrSubClose()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_DocN_view_ErrSubClose');
    end;

    // CLAIM: a Document without close triggers and without a part, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_DocN_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_DocN_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_DocN_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocN_empty_ErrSubClose()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(false, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_DocN_empty_ErrSubClose');
    end;

    // CLAIM: a Document without close triggers and without a part, no stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_DocN_empty_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_DocN_empty_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_DocN_empty_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocN_new_ErrSubClose()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(false, 'sub.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_DocN_new_ErrSubClose');
    end;

    // CLAIM: a Document without close triggers and without a part, no stored row, an Error armed in sub.close: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_DocN_new_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_DocN_new_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_DocN_new_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocT_key_ErrInsert()
    var
        Host: TestPage "R2 DocT";
    begin
        Seed(false, 'c.insert');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_DocT_key_ErrInsert');
    end;

    // CLAIM: a Document with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.insert: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.insert(N1);"; the stored rows are "".
    [Test]
    procedure B_H3_DocT_key_ErrInsert()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_DocT_key_ErrInsert'), 'a.open');
        Assert.AreEqual('c.insert(N1);', Subs.TakeEnd('H3_DocT_key_ErrInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocN_key_ErrTabInsert()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(false, 't.ins');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_DocN_key_ErrTabInsert');
    end;

    // CLAIM: a Document without close triggers and without a part, no stored row, an Error armed in t.ins: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;T:end;" and the end of the test ran "t.ins;"; the stored rows are "".
    [Test]
    procedure B_H3_DocN_key_ErrTabInsert()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_DocN_key_ErrTabInsert'), 'a.open');
        Assert.AreEqual('t.ins;', Subs.TakeEnd('H3_DocN_key_ErrTabInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocT_val_ErrModify()
    var
        Host: TestPage "R2 DocT";
    begin
        Seed(true, 'c.modify');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_DocT_val_ErrModify');
    end;

    // CLAIM: a Document with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.modify: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.modify(H1,two);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_DocT_val_ErrModify()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_DocT_val_ErrModify'), 'a.open');
        Assert.AreEqual('c.modify(H1,two);', Subs.TakeEnd('H3_DocT_val_ErrModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_DocN_val_ErrTabModify()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(true, 't.mod');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_DocN_val_ErrTabModify');
    end;

    // CLAIM: a Document without close triggers and without a part, one stored row, an Error armed in t.mod: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_DocN_val_ErrTabModify()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_DocN_val_ErrTabModify'), 'a.open');
        Assert.AreEqual('t.mod;', Subs.TakeEnd('H3_DocN_val_ErrTabModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListT_new_ErrClose()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(false, 'c.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_ListT_new_ErrClose');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.close: after "Host.OpenNew();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(,);"; the stored rows are "".
    [Test]
    procedure B_H3_ListT_new_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_ListT_new_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(,);', Subs.TakeEnd('H3_ListT_new_ErrClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListT_view_ErrClose()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, 'c.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_ListT_view_ErrClose');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_ListT_view_ErrClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_ListT_view_ErrClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);', Subs.TakeEnd('H3_ListT_view_ErrClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListT_view_ErrSubClose()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_ListT_view_ErrSubClose');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_ListT_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_ListT_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;p.close;c.close(H1,one);sub.close;', Subs.TakeEnd('H3_ListT_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListN_view_ErrSubClose()
    var
        Host: TestPage "R2 ListN";
    begin
        Seed(true, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_ListN_view_ErrSubClose');
    end;

    // CLAIM: a List without close triggers and without a part, one stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_ListN_view_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_ListN_view_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_ListN_view_ErrSubClose'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListN_empty_ErrSubClose()
    var
        Host: TestPage "R2 ListN";
    begin
        Seed(false, 'sub.close');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H3_ListN_empty_ErrSubClose');
    end;

    // CLAIM: a List without close triggers and without a part, no stored row, an Error armed in sub.close: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_ListN_empty_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_ListN_empty_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_ListN_empty_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListN_new_ErrSubClose()
    var
        Host: TestPage "R2 ListN";
    begin
        Seed(false, 'sub.close');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H3_ListN_new_ErrSubClose');
    end;

    // CLAIM: a List without close triggers and without a part, no stored row, an Error armed in sub.close: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H3_ListN_new_ErrSubClose()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_ListN_new_ErrSubClose'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H3_ListN_new_ErrSubClose'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListT_key_ErrInsert()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(false, 'c.insert');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_ListT_key_ErrInsert');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, no stored row, an Error armed in c.insert: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.insert(N1);"; the stored rows are "".
    [Test]
    procedure B_H3_ListT_key_ErrInsert()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_ListT_key_ErrInsert'), 'a.open');
        Assert.AreEqual('c.insert(N1);', Subs.TakeEnd('H3_ListT_key_ErrInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListN_key_ErrTabInsert()
    var
        Host: TestPage "R2 ListN";
    begin
        Seed(false, 't.ins');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Subs.Add('T:end');
        Subs.Save('H3_ListN_key_ErrTabInsert');
    end;

    // CLAIM: a List without close triggers and without a part, no stored row, an Error armed in t.ins: after "Host.OpenNew(); Host."No.".SetValue('N1');" the test itself ran "c.open;T:end;" and the end of the test ran "t.ins;"; the stored rows are "".
    [Test]
    procedure B_H3_ListN_key_ErrTabInsert()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_ListN_key_ErrTabInsert'), 'a.open');
        Assert.AreEqual('t.ins;', Subs.TakeEnd('H3_ListN_key_ErrTabInsert'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListT_val_ErrModify()
    var
        Host: TestPage "R2 ListT";
    begin
        Seed(true, 'c.modify');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_ListT_val_ErrModify');
    end;

    // CLAIM: a List with close, insert and modify triggers and a CardPart, one stored row, an Error armed in c.modify: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "c.modify(H1,two);"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_ListT_val_ErrModify()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H3_ListT_val_ErrModify'), 'a.open');
        Assert.AreEqual('c.modify(H1,two);', Subs.TakeEnd('H3_ListT_val_ErrModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H3_ListN_val_ErrTabModify()
    var
        Host: TestPage "R2 ListN";
    begin
        Seed(true, 't.mod');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H3_ListN_val_ErrTabModify');
    end;

    // CLAIM: a List without close triggers and without a part, one stored row, an Error armed in t.mod: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H3_ListN_val_ErrTabModify()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H3_ListN_val_ErrTabModify'), 'a.open');
        Assert.AreEqual('t.mod;', Subs.TakeEnd('H3_ListN_val_ErrTabModify'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [TryFunction]
    local procedure TryOp(Kind: Integer; Which: Integer)
    begin
        Subs.RunOp(Kind, Which);
    end;

    local procedure AssertOp(Kind: Integer; Which: Integer; Expected: Text; ExpectedLog: Text)
    begin
        Subs.SetResult('');
        if not TryOp(Kind, Which) then
            Error('op failed: %1', GetLastErrorText());
        Assert.AreEqual(Expected, 'ok:' + Subs.GetResult(), 'op');
        Assert.AreEqual(ExpectedLog, Subs.TakeLog(), 'op.log');
    end;

    local procedure Rows() R: Text
    var
        Doc: Record "R2 Doc";
    begin
        if Doc.FindSet() then
            repeat
                R += Doc."No." + '=' + Doc.Name + ';';
            until Doc.Next() = 0;
    end;

    local procedure Seed(WithRow: Boolean; ErrAt: Text)
    var
        Doc: Record "R2 Doc";
    begin
        Doc.DeleteAll();
        if WithRow then begin
            Doc.Init();
            Doc."No." := 'H1';
            Doc.Name := 'one';
            Doc.Qty := 1;
            Doc.Insert();
        end;
        Subs.Setup(ErrAt);
    end;
}

codeunit 64936 "R2 H4 Documents"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Subs: Codeunit "R2 Subs";
        Assert: Codeunit Assert;

    [Test]
    procedure A_H4_DocN_val()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocN_val');
    end;

    // CLAIM: a Document without close triggers and without a part, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;sub.qclose;sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H4_DocN_val()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocN_val'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;sub.close;', Subs.TakeEnd('H4_DocN_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocN_keyval()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(false, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocN_keyval');
    end;

    // CLAIM: a Document without close triggers and without a part, no stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Host.Name.SetValue('two');" the test itself ran "c.open;t.ins;T:end;" and the end of the test ran "t.mod;sub.qclose;sub.close;"; the stored rows are "N1=two;".
    [Test]
    procedure B_H4_DocN_keyval()
    begin
        Assert.AreEqual('c.open;t.ins;T:end;', Subs.TakeSaved('H4_DocN_keyval'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;sub.close;', Subs.TakeEnd('H4_DocN_keyval'), 'a.end');
        Assert.AreEqual('N1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocN_view()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H4_DocN_view');
    end;

    // CLAIM: a Document without close triggers and without a part, one stored row: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H4_DocN_view()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocN_view'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H4_DocN_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocN_new()
    var
        Host: TestPage "R2 DocN";
    begin
        Seed(false, '');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H4_DocN_new');
    end;

    // CLAIM: a Document without close triggers and without a part, no stored row: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H4_DocN_new()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocN_new'), 'a.open');
        Assert.AreEqual('sub.qclose;sub.close;', Subs.TakeEnd('H4_DocN_new'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocQ_val()
    var
        Host: TestPage "R2 DocQ";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocQ_val');
    end;

    // CLAIM: a Document with only OnQueryClosePage and without a part, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;c.qc(OK);sub.qclose;sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H4_DocQ_val()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocQ_val'), 'a.open');
        Assert.AreEqual('t.mod;c.qc(OK);sub.qclose;sub.close;', Subs.TakeEnd('H4_DocQ_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocQ_keyval()
    var
        Host: TestPage "R2 DocQ";
    begin
        Seed(false, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocQ_keyval');
    end;

    // CLAIM: a Document with only OnQueryClosePage and without a part, no stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Host.Name.SetValue('two');" the test itself ran "c.open;t.ins;T:end;" and the end of the test ran "t.mod;c.qc(OK);sub.qclose;sub.close;"; the stored rows are "N1=two;".
    [Test]
    procedure B_H4_DocQ_keyval()
    begin
        Assert.AreEqual('c.open;t.ins;T:end;', Subs.TakeSaved('H4_DocQ_keyval'), 'a.open');
        Assert.AreEqual('t.mod;c.qc(OK);sub.qclose;sub.close;', Subs.TakeEnd('H4_DocQ_keyval'), 'a.end');
        Assert.AreEqual('N1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocQ_view()
    var
        Host: TestPage "R2 DocQ";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H4_DocQ_view');
    end;

    // CLAIM: a Document with only OnQueryClosePage and without a part, one stored row: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H4_DocQ_view()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocQ_view'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;sub.close;', Subs.TakeEnd('H4_DocQ_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocQ_new()
    var
        Host: TestPage "R2 DocQ";
    begin
        Seed(false, '');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H4_DocQ_new');
    end;

    // CLAIM: a Document with only OnQueryClosePage and without a part, no stored row: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "c.qc(OK);sub.qclose;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H4_DocQ_new()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocQ_new'), 'a.open');
        Assert.AreEqual('c.qc(OK);sub.qclose;sub.close;', Subs.TakeEnd('H4_DocQ_new'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocC_val()
    var
        Host: TestPage "R2 DocC";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocC_val');
    end;

    // CLAIM: a Document with only OnClosePage and without a part, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;T:end;" and the end of the test ran "t.mod;sub.qclose;c.close(H1,two);sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H4_DocC_val()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocC_val'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;c.close(H1,two);sub.close;', Subs.TakeEnd('H4_DocC_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocC_keyval()
    var
        Host: TestPage "R2 DocC";
    begin
        Seed(false, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocC_keyval');
    end;

    // CLAIM: a Document with only OnClosePage and without a part, no stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Host.Name.SetValue('two');" the test itself ran "c.open;t.ins;T:end;" and the end of the test ran "t.mod;sub.qclose;c.close(N1,two);sub.close;"; the stored rows are "N1=two;".
    [Test]
    procedure B_H4_DocC_keyval()
    begin
        Assert.AreEqual('c.open;t.ins;T:end;', Subs.TakeSaved('H4_DocC_keyval'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;c.close(N1,two);sub.close;', Subs.TakeEnd('H4_DocC_keyval'), 'a.end');
        Assert.AreEqual('N1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocC_view()
    var
        Host: TestPage "R2 DocC";
    begin
        Seed(true, '');
        Host.OpenView();
        Subs.Add('T:end');
        Subs.Save('H4_DocC_view');
    end;

    // CLAIM: a Document with only OnClosePage and without a part, one stored row: after "Host.OpenView();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;c.close(H1,one);sub.close;"; the stored rows are "H1=one;".
    [Test]
    procedure B_H4_DocC_view()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocC_view'), 'a.open');
        Assert.AreEqual('sub.qclose;c.close(H1,one);sub.close;', Subs.TakeEnd('H4_DocC_view'), 'a.end');
        Assert.AreEqual('H1=one;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocC_new()
    var
        Host: TestPage "R2 DocC";
    begin
        Seed(false, '');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H4_DocC_new');
    end;

    // CLAIM: a Document with only OnClosePage and without a part, no stored row: after "Host.OpenNew();" the test itself ran "c.open;T:end;" and the end of the test ran "sub.qclose;c.close(,);sub.close;"; the stored rows are "".
    [Test]
    procedure B_H4_DocC_new()
    begin
        Assert.AreEqual('c.open;T:end;', Subs.TakeSaved('H4_DocC_new'), 'a.open');
        Assert.AreEqual('sub.qclose;c.close(,);sub.close;', Subs.TakeEnd('H4_DocC_new'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocNP_val()
    var
        Host: TestPage "R2 DocNP";
    begin
        Seed(true, '');
        Host.OpenEdit();
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocNP_val');
    end;

    // CLAIM: a Document without close triggers with a CardPart, one stored row: after "Host.OpenEdit(); Host.Name.SetValue('two');" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "t.mod;sub.qclose;p.close;sub.close;"; the stored rows are "H1=two;".
    [Test]
    procedure B_H4_DocNP_val()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H4_DocNP_val'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;p.close;sub.close;', Subs.TakeEnd('H4_DocNP_val'), 'a.end');
        Assert.AreEqual('H1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocNP_keyval()
    var
        Host: TestPage "R2 DocNP";
    begin
        Seed(false, '');
        Host.OpenNew();
        Host."No.".SetValue('N1');
        Host.Name.SetValue('two');
        Subs.Add('T:end');
        Subs.Save('H4_DocNP_keyval');
    end;

    // CLAIM: a Document without close triggers with a CardPart, no stored row: after "Host.OpenNew(); Host."No.".SetValue('N1'); Host.Name.SetValue('two');" the test itself ran "c.open;p.open;t.ins;T:end;" and the end of the test ran "t.mod;sub.qclose;p.close;sub.close;"; the stored rows are "N1=two;".
    [Test]
    procedure B_H4_DocNP_keyval()
    begin
        Assert.AreEqual('c.open;p.open;t.ins;T:end;', Subs.TakeSaved('H4_DocNP_keyval'), 'a.open');
        Assert.AreEqual('t.mod;sub.qclose;p.close;sub.close;', Subs.TakeEnd('H4_DocNP_keyval'), 'a.end');
        Assert.AreEqual('N1=two;', Rows(), 'rows');
    end;

    [Test]
    procedure A_H4_DocNP_new()
    var
        Host: TestPage "R2 DocNP";
    begin
        Seed(false, '');
        Host.OpenNew();
        Subs.Add('T:end');
        Subs.Save('H4_DocNP_new');
    end;

    // CLAIM: a Document without close triggers with a CardPart, no stored row: after "Host.OpenNew();" the test itself ran "c.open;p.open;T:end;" and the end of the test ran "sub.qclose;p.close;sub.close;"; the stored rows are "".
    [Test]
    procedure B_H4_DocNP_new()
    begin
        Assert.AreEqual('c.open;p.open;T:end;', Subs.TakeSaved('H4_DocNP_new'), 'a.open');
        Assert.AreEqual('sub.qclose;p.close;sub.close;', Subs.TakeEnd('H4_DocNP_new'), 'a.end');
        Assert.AreEqual('', Rows(), 'rows');
    end;

    // CLAIM: clearing the held Page variables of the earlier cells of this file runs no page code.
    [Test]
    procedure Z_Forgot()
    begin
        Subs.Setup('');
        Assert.AreEqual('', Subs.TakeForgot(), 'forgot');
    end;

    [TryFunction]
    local procedure TryOp(Kind: Integer; Which: Integer)
    begin
        Subs.RunOp(Kind, Which);
    end;

    local procedure AssertOp(Kind: Integer; Which: Integer; Expected: Text; ExpectedLog: Text)
    begin
        Subs.SetResult('');
        if not TryOp(Kind, Which) then
            Error('op failed: %1', GetLastErrorText());
        Assert.AreEqual(Expected, 'ok:' + Subs.GetResult(), 'op');
        Assert.AreEqual(ExpectedLog, Subs.TakeLog(), 'op.log');
    end;

    local procedure Rows() R: Text
    var
        Doc: Record "R2 Doc";
    begin
        if Doc.FindSet() then
            repeat
                R += Doc."No." + '=' + Doc.Name + ';';
            until Doc.Next() = 0;
    end;

    local procedure Seed(WithRow: Boolean; ErrAt: Text)
    var
        Doc: Record "R2 Doc";
    begin
        Doc.DeleteAll();
        if WithRow then begin
            Doc.Init();
            Doc."No." := 'H1';
            Doc.Name := 'one';
            Doc.Qty := 1;
            Doc.Insert();
        end;
        Subs.Setup(ErrAt);
    end;
}
