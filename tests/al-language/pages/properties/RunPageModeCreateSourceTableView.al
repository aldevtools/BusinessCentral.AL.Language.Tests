// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 53001 "SH Trace", codeunit 60019 ALTFixtureCleanup
// local object: the pages under test (their page type and SourceTableView are what the cells measure), the launcher whose actions run them, and
//   the table they show, whose key starts with the field the views filter.
// Probe (al-runner 11503): an action with RunPageMode = Create whose target page declares SourceTableView and accepts new records, as the
//   "Sales Order" action of the Customer Card. The corpus measures the target with a SourceTableView only with InsertAllowed = false and without a
//   link (RunPageModeCreateInsertDenied.al, PageOpenModesByPageType.al, PageOpenModesPresetsAndCreate.al), and Create with a link, a view or a record only on
//   targets without a SourceTableView (W1RunObject.al, LTPnGRunObjectOptions.Codeunit.al). This file joins the two:
//   <page type><view>_<action>: twelve targets (Card, Document, List; const, one-value filter, two-value filter, sorting, the field of the link, none;
//   FillNew and FillInsert take Cust and Name from the filters in a trigger, as the "Sales Header" does on insert) and
//   five actions (nothing, RunPageOnRec, RunPageLink, RunPageView, RunPageLink with RunPageView). RunPageModeEdit_* is the RunPageLink cell with Edit.
//   The launcher stands on Second, B2, C2. Each test logs the page triggers with the record and the filters of OnOpenPage, reads the controls,
//   types "No." and Name (not with Edit), closes the page and reads the stored row. Where the new row does not match the filters, SetValue on Name
//   raises an error, so those tests run each step in a TryFunction, which does not roll back.
//   Endings: StoresFirst and StoresSecond = Kind of the stored row, AndRaises = SetValue on Name raised, ShowsExistingRow, ShowsEmptyRecord.
//   OnOpenPage also logs what Rec answers there (RecordId, GetPosition, HasFilter, IsTemporary, Count), and the same of a by-value copy (its
//   filters, Count and Get of a row outside the link) and of a RecordRef.GetTable of Rec. QzRunPageLinkOnOpen.al measures the fields and
//   GetFilters of such a copy, R7138RunPageLinkCopyGet.al its Count and Get only after the page has opened.
// Result (72 tests, the same on 27.5, 28.5 and 29.0): Create opens a new record. It takes the value of a view with one value on the first
//   key field (const or filter), not of a view with two values, and no value from RunPageLink, RunPageView or a view on another field. A page
//   gets the value of the link only where its own OnNewRecord or OnInsertRecord takes it from the filter. A row outside the filters is stored
//   and the SetValue that stores it raises "The view is filtered, and the entry is outside the filter"; measured with the error caught by a
//   TryFunction, which keeps the row. What is left after an asserterror is not measured here.
//   OnOpenPage runs before the new record: Rec is empty there, or the record of RunPageOnRec, with the value of the link and of the view of the
//   action in its fields. GetFilters and HasFilter show the link, not a view, and Count counts the rows of all filters. A by-value copy has no
//   filters and counts all rows, RecordRef.GetTable keeps them. With RunPageLink and Edit, OnOpenPage sees the same.
// BC versions: 27-29

table 92225 "LT RCV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Option) { OptionMembers = First,Second,Third; }
        field(2; "No."; Code[10]) { }
        field(3; Cust; Code[10]) { }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Kind, "No.") { Clustered = true; }
    }

    procedure Texts(): Text
    begin
        exit(StrSubstNo('[%1,%2,%3,%4]', Kind, "No.", Cust, Name));
    end;
}

codeunit 92226 "LT RCV Reader"
{
    procedure ByValue(Row: Record "LT RCV Row"): Text
    var
        Found: Boolean;
        Id: Text;
        Filters: Text;
        Rows: Integer;
    begin
        Id := Format(Row.RecordId());
        Filters := Row.GetFilters();
        Rows := Row.Count();
        Found := Row.Get(Row.Kind::First, 'A1');
        exit(StrSubstNo('id=%1 filters=%2 count=%3 get A1=%4', Id, Filters, Rows, Found));
    end;
}

page 92225 "LT RCV Card Const"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = const(Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92226 "LT RCV Card Filter"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = filter(Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92227 "LT RCV Card Two"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = filter(First | Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92228 "LT RCV Card Sort"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = order(descending);

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92229 "LT RCV Card Linked"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Cust = const('C1'));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92230 "LT RCV Card None"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92231 "LT RCV Document Const"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = const(Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92232 "LT RCV List Const"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = const(Second));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92233 "LT RCV List Sort"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = order(descending);

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92234 "LT RCV List None"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92236 "LT RCV Card FillNew"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = const(Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
        Rec.Cust := CopyStr(Rec.GetFilter(Cust), 1, MaxStrLen(Rec.Cust));
        Rec.Name := CopyStr(Rec.GetFilter(Name), 1, MaxStrLen(Rec.Name));
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        exit(true);
    end;
}

page 92237 "LT RCV Card FillInsert"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";
    SourceTableView = where(Kind = const(Second));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Kind; Rec.Kind) { }
                field("No."; Rec."No.") { }
                field(Cust; Rec.Cust) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Reader: Codeunit "LT RCV Reader";

    trigger OnOpenPage()
    var
        RecRef: RecordRef;
    begin
        Trace.Add('open ' + Rec.Texts() + ' filters=' + Rec.GetFilters());
        Trace.Add(StrSubstNo('rec id=%1 position=%2 hasfilter=%3 temporary=%4 count=%5', Rec.RecordId(), Rec.GetPosition(false), Rec.HasFilter(), Rec.IsTemporary(), Rec.Count()));
        Trace.Add('copy ' + Reader.ByValue(Rec));
        RecRef.GetTable(Rec);
        Trace.Add(StrSubstNo('ref id=%1 filters=%2 count=%3', RecRef.RecordId(), RecRef.GetFilters(), RecRef.Count()));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('new ' + Rec.Texts());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('agr ' + Rec.Texts());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add('agcr ' + Rec.Texts());
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('insert ' + Rec.Texts());
        Rec.Cust := CopyStr(Rec.GetFilter(Cust), 1, MaxStrLen(Rec.Cust));
        Rec.Name := CopyStr(Rec.GetFilter(Name), 1, MaxStrLen(Rec.Name));
        exit(true);
    end;
}

page 92235 "LT RCV Launcher"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT RCV Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CardConstPlain) { RunObject = page "LT RCV Card Const"; RunPageMode = Create; }
            action(CardConstOnRec) { RunObject = page "LT RCV Card Const"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardConstLink) { RunObject = page "LT RCV Card Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardConstView) { RunObject = page "LT RCV Card Const"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardConstLinkView) { RunObject = page "LT RCV Card Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardConstEditLink) { RunObject = page "LT RCV Card Const"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardFilterPlain) { RunObject = page "LT RCV Card Filter"; RunPageMode = Create; }
            action(CardFilterOnRec) { RunObject = page "LT RCV Card Filter"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardFilterLink) { RunObject = page "LT RCV Card Filter"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardFilterView) { RunObject = page "LT RCV Card Filter"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardFilterLinkView) { RunObject = page "LT RCV Card Filter"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardFilterEditLink) { RunObject = page "LT RCV Card Filter"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardTwoPlain) { RunObject = page "LT RCV Card Two"; RunPageMode = Create; }
            action(CardTwoOnRec) { RunObject = page "LT RCV Card Two"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardTwoLink) { RunObject = page "LT RCV Card Two"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardTwoView) { RunObject = page "LT RCV Card Two"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardTwoLinkView) { RunObject = page "LT RCV Card Two"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardTwoEditLink) { RunObject = page "LT RCV Card Two"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardSortPlain) { RunObject = page "LT RCV Card Sort"; RunPageMode = Create; }
            action(CardSortOnRec) { RunObject = page "LT RCV Card Sort"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardSortLink) { RunObject = page "LT RCV Card Sort"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardSortView) { RunObject = page "LT RCV Card Sort"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardSortLinkView) { RunObject = page "LT RCV Card Sort"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardSortEditLink) { RunObject = page "LT RCV Card Sort"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardLinkedPlain) { RunObject = page "LT RCV Card Linked"; RunPageMode = Create; }
            action(CardLinkedOnRec) { RunObject = page "LT RCV Card Linked"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardLinkedLink) { RunObject = page "LT RCV Card Linked"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardLinkedView) { RunObject = page "LT RCV Card Linked"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardLinkedLinkView) { RunObject = page "LT RCV Card Linked"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardLinkedEditLink) { RunObject = page "LT RCV Card Linked"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardNonePlain) { RunObject = page "LT RCV Card None"; RunPageMode = Create; }
            action(CardNoneOnRec) { RunObject = page "LT RCV Card None"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardNoneLink) { RunObject = page "LT RCV Card None"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardNoneView) { RunObject = page "LT RCV Card None"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardNoneLinkView) { RunObject = page "LT RCV Card None"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardNoneEditLink) { RunObject = page "LT RCV Card None"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(DocumentConstPlain) { RunObject = page "LT RCV Document Const"; RunPageMode = Create; }
            action(DocumentConstOnRec) { RunObject = page "LT RCV Document Const"; RunPageMode = Create; RunPageOnRec = true; }
            action(DocumentConstLink) { RunObject = page "LT RCV Document Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(DocumentConstView) { RunObject = page "LT RCV Document Const"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(DocumentConstLinkView) { RunObject = page "LT RCV Document Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(DocumentConstEditLink) { RunObject = page "LT RCV Document Const"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(ListConstPlain) { RunObject = page "LT RCV List Const"; RunPageMode = Create; }
            action(ListConstOnRec) { RunObject = page "LT RCV List Const"; RunPageMode = Create; RunPageOnRec = true; }
            action(ListConstLink) { RunObject = page "LT RCV List Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(ListConstView) { RunObject = page "LT RCV List Const"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(ListConstLinkView) { RunObject = page "LT RCV List Const"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(ListConstEditLink) { RunObject = page "LT RCV List Const"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(ListSortPlain) { RunObject = page "LT RCV List Sort"; RunPageMode = Create; }
            action(ListSortOnRec) { RunObject = page "LT RCV List Sort"; RunPageMode = Create; RunPageOnRec = true; }
            action(ListSortLink) { RunObject = page "LT RCV List Sort"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(ListSortView) { RunObject = page "LT RCV List Sort"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(ListSortLinkView) { RunObject = page "LT RCV List Sort"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(ListSortEditLink) { RunObject = page "LT RCV List Sort"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(ListNonePlain) { RunObject = page "LT RCV List None"; RunPageMode = Create; }
            action(ListNoneOnRec) { RunObject = page "LT RCV List None"; RunPageMode = Create; RunPageOnRec = true; }
            action(ListNoneLink) { RunObject = page "LT RCV List None"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(ListNoneView) { RunObject = page "LT RCV List None"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(ListNoneLinkView) { RunObject = page "LT RCV List None"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(ListNoneEditLink) { RunObject = page "LT RCV List None"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardFillNewPlain) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Create; }
            action(CardFillNewOnRec) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardFillNewLink) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardFillNewView) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardFillNewLinkView) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardFillNewEditLink) { RunObject = page "LT RCV Card FillNew"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
            action(CardFillInsertPlain) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Create; }
            action(CardFillInsertOnRec) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Create; RunPageOnRec = true; }
            action(CardFillInsertLink) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Create; RunPageLink = Cust = field(Cust); }
            action(CardFillInsertView) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Create; RunPageView = where(Name = const('view')); }
            action(CardFillInsertLinkView) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Create; RunPageLink = Cust = field(Cust); RunPageView = where(Name = const('view')); }
            action(CardFillInsertEditLink) { RunObject = page "LT RCV Card FillInsert"; RunPageMode = Edit; RunPageLink = Cust = field(Cust); }
        }
    }
}

codeunit 92225 "LT RCV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Trace: Codeunit "SH Trace";

    local procedure Initialize(var Launcher: TestPage "LT RCV Launcher")
    var
        Row: Record "LT RCV Row";
    begin
        FixtureCleanup.Initialize();
        Trace.Reset();
        Row.DeleteAll();
        Add(Row.Kind::First, 'A1', 'C1');
        Add(Row.Kind::First, 'A2', 'C2');
        Add(Row.Kind::Second, 'B1', 'C1');
        Add(Row.Kind::Second, 'B2', 'C2');
        Add(Row.Kind::Second, 'B3', 'C2');
        Launcher.OpenEdit();
        Launcher.GoToKey(Row.Kind::Second, 'B2');
        Trace.Take();
        ClearLastError();
    end;

    local procedure Add(Kind: Option; No: Code[10]; Cust: Code[10])
    var
        Row: Record "LT RCV Row";
    begin
        Row.Kind := Kind;
        Row."No." := No;
        Row.Cust := Cust;
        Row.Insert();
    end;

    // The rows the test added: every row that Initialize did not insert.
    local procedure Added() Result: Text
    var
        Row: Record "LT RCV Row";
    begin
        Row.SetFilter("No.", '<>A1&<>A2&<>B1&<>B2&<>B3');
        if Row.FindSet() then
            repeat
                Result += Row.Texts();
            until Row.Next() = 0;
        Row.Reset();
        exit(Result + ' of ' + Format(Row.Count()));
    end;

    [Test]
    procedure RunPageModeCreate_CardConst_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Kind = const(Second)) opens a new
    //   record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardConst_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardConst_Link_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardConst_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardConst_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Kind = const(Second)) opens a new
    //   record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the
    //   new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count
    //   is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardConst_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Kind = const(Second)) shows the row
    //   [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardConstEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFilter_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Kind = filter(Second)) opens a new
    //   record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFilter_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Kind = filter(Second)) opens a new record that
    //   shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFilter_Link_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Kind = filter(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFilter(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFilter(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFilter(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFilter_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Kind = filter(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFilter(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFilter(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFilter(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFilter_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Kind = filter(Second)) opens a
    //   new record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has
    //   the new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and
    //   Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFilter(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFilter(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFilter(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardFilter_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Kind = filter(Second)) shows the row
    //   [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Filter";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFilterEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardTwo_Plain_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Kind = filter(First | Second)) opens
    //   a new record that shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is
    //   5; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=5;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardTwo_OnRec_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Kind = filter(First | Second)) opens a new
    //   record that shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and
    //   Count is 5; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=5;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardTwo_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Kind = filter(First | Second)) opens a new record
    //   that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new
    //   rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value
    //   copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardTwo(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardTwo(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardTwo(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardTwo_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Kind = filter(First | Second)) opens a new record
    //   that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new
    //   rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardTwo(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardTwo(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardTwo(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardTwo_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Kind = filter(First | Second))
    //   opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table
    //   then has the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust:
    //   C2 and Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count
    //   of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardTwo(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardTwo(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardTwo(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardTwo_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Kind = filter(First | Second)) shows the row
    //   [First,A2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Two";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardTwoEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;agr [First,A2,C2,];agcr [First,A2,C2,];');
        Observer.Expect('shown', '[First,A2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardSort_Plain_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with order(descending) opens a new record that
    //   shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 5; a by-value
    //   copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=5;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardSort_OnRec_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with order(descending) opens a new record that shows
    //   [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=5;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardSort_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with order(descending) opens a new record that shows
    //   [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardSort_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with order(descending) opens a new record that shows
    //   [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has no
    //   filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardSort_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with order(descending) opens a new record
    //   that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new
    //   rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count is
    //   0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardSort_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with order(descending) shows the row [Second,B3,C2,]. In
    //   OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy has no filters, counts
    //   all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardSortEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;agr [Second,B3,C2,];agcr [Second,B3,C2,];');
        Observer.Expect('shown', '[Second,B3,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardLinked_Plain_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Cust = const('C1')), the field the
    //   link names opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation;
    //   the table then has the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 2; a by-value
    //   copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardLinked(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardLinked(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardLinked(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=2;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardLinked_OnRec_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Cust = const('C1')), the field the link names
    //   opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table
    //   then has the new rows [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 2; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardLinked(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardLinked(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardLinked(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=2;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=2;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardLinked_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Cust = const('C1')), the field the link names
    //   opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table
    //   then has the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count
    //   is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardLinked(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardLinked(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardLinked(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardLinked_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Cust = const('C1')), the field the link names
    //   opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table
    //   then has the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardLinked(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardLinked(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardLinked(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardLinked_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Cust = const('C1')), the field
    //   the link names opens a new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with
    //   TestValidation; the table then has the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name
    //   view, GetFilters is Cust: C2 and Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable
    //   keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardLinked(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardLinked(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardLinked(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardLinked_Link_ShowsEmptyRecord()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Cust = const('C1')), the field the link names shows
    //   an empty new record. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 0; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card Linked";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardLinkedEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[,,,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardNone_Plain_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card without SourceTableView (control) opens a new
    //   record that shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNonePlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=5;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardNone_OnRec_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card without SourceTableView (control) opens a new record that
    //   shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNoneOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=5;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardNone_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card without SourceTableView (control) opens a new record that
    //   shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNoneLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardNone_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card without SourceTableView (control) opens a new record that
    //   shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has no
    //   filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNoneView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardNone_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card without SourceTableView (control) opens a
    //   new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has
    //   the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and
    //   Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNoneLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardNone_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card without SourceTableView (control) shows the row
    //   [First,A2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardNoneEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;agr [First,A2,C2,];agcr [First,A2,C2,];');
        Observer.Expect('shown', '[First,A2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_DocumentConst_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Document with where(Kind = const(Second)) opens a new
    //   record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_DocumentConst_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Document with where(Kind = const(Second)) opens a new record
    //   that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count
    //   is 3; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_DocumentConst_Link_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Document with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryDocumentConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryDocumentConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryDocumentConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_DocumentConst_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Document with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryDocumentConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryDocumentConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryDocumentConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_DocumentConst_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Document with where(Kind = const(Second)) opens a
    //   new record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has
    //   the new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and
    //   Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryDocumentConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryDocumentConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryDocumentConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_DocumentConst_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Document with where(Kind = const(Second)) shows the row
    //   [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Document Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.DocumentConstEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListConst_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a List with where(Kind = const(Second)) opens a new
    //   record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListConst_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a List with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 3;
    //   a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('typed', 'insert [Second,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListConst_Link_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a List with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListConst_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a List with where(Kind = const(Second)) opens a new record that
    //   shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListConst_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a List with where(Kind = const(Second)) opens a new
    //   record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the
    //   new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count
    //   is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListConst(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListConst(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListConst(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_ListConst_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a List with where(Kind = const(Second)) shows the row
    //   [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Const";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListConstEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agr [Second,B3,C2,];agr [Second,B2,C2,];agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListSort_Plain_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a List with order(descending) opens a new record that
    //   shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 5; a by-value
    //   copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=5;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListSort_OnRec_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a List with order(descending) opens a new record that shows
    //   [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=5;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListSort_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a List with order(descending) opens a new record that shows
    //   [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListSort_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a List with order(descending) opens a new record that shows
    //   [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has no
    //   filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListSort_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a List with order(descending) opens a new record
    //   that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new
    //   rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count is
    //   0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListSort(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListSort(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListSort(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_ListSort_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a List with order(descending) shows the row [Second,B3,C2,]. In
    //   OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy has no filters, counts
    //   all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List Sort";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListSortEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;agr [Second,B3,C2,];agr [Second,B2,C2,];agr [First,A2,C2,];agr [Second,B3,C2,];agr [Second,B3,C2,];agcr [Second,B3,C2,];');
        Observer.Expect('shown', '[Second,B3,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListNone_Plain_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a List without SourceTableView (control) opens a new
    //   record that shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec has an empty key, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNonePlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=5;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListNone_OnRec_StoresFirst()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a List without SourceTableView (control) opens a new record that
    //   shows [First,,,] and stores [First,N1,,typed]. In OnOpenPage Rec is the row B2 of RunPageOnRec, HasFilter is No and Count is 5; a
    //   by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNoneOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target."No.".SetValue('N1');
        Target.Name.SetValue('typed');
        Observer.Observe('typed', Trace.Take());
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=5;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=5;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('typed', 'insert [First,N1,,];');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListNone_Link_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a List without SourceTableView (control) opens a new record that
    //   shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy
    //   has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNoneLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListNone_View_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a List without SourceTableView (control) opens a new record that
    //   shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has the new rows
    //   [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view, HasFilter is No and Count is 0; a by-value copy has no
    //   filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNoneView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_ListNone_LinkView_StoresFirstAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a List without SourceTableView (control) opens a
    //   new record that shows [First,,,]; typing No. returns, typing Name in a TryFunction fails with TestValidation; the table then has
    //   the new rows [First,N1,,typed]. In OnOpenPage Rec has an empty key and holds Cust C2 and Name view, GetFilters is Cust: C2 and
    //   Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNoneLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryListNone(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryListNone(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryListNone(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [First,,,];agcr [First,,,];');
        Observer.Expect('shown', '[First,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[First,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [First,N1,,];');
        Observer.Expect('Name shown', '[First,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[First,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_ListNone_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a List without SourceTableView (control) shows the row
    //   [First,A2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 3; a by-value copy has
    //   no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV List None";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.ListNoneEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=3;agr [First,A2,C2,];agr [Second,B2,C2,];agr [Second,B3,C2,];agr [First,A2,C2,];agr [First,A2,C2,];agcr [First,A2,C2,];');
        Observer.Expect('shown', '[First,A2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillNew_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Kind = const(Second)) whose
    //   OnNewRecord takes Cust and Name from the filters opens a new record that shows [Second,,,] and stores [Second,N1,,typed]. In
    //   OnOpenPage Rec has an empty key, HasFilter is No and Count is 3; a by-value copy has no filters, counts all 5 rows and gets A1;
    //   RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillNew(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillNew(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillNew(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillNew_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Kind = const(Second)) whose OnNewRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the
    //   row B2 of RunPageOnRec, HasFilter is No and Count is 3; a by-value copy has no filters, counts all 5 rows and gets A1;
    //   RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillNew(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillNew(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillNew(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillNew_Link_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Kind = const(Second)) whose OnNewRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,C2,] and stores [Second,N1,C2,typed]. In OnOpenPage Rec has
    //   an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has no filters, counts all 5 rows and gets
    //   A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillNew(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillNew(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillNew(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,C2,];');
        Observer.Expect('shown', '[Second,,C2,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,C2,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,C2,];');
        Observer.Expect('Name shown', '[Second,N1,C2,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,C2,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillNew_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Kind = const(Second)) whose OnNewRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails
    //   with TestValidation; the table then has the new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view,
    //   HasFilter is No and Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the
    //   filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillNew(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillNew(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillNew(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillNew_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Kind = const(Second)) whose
    //   OnNewRecord takes Cust and Name from the filters opens a new record that shows [Second,,C2,]; typing No. returns, typing Name in
    //   a TryFunction fails with TestValidation; the table then has the new rows [Second,N1,C2,typed]. In OnOpenPage Rec has an empty key
    //   and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count is 0; a by-value copy has no filters, counts all 5 rows and
    //   gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillNew(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillNew(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillNew(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,C2,];');
        Observer.Expect('shown', '[Second,,C2,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,C2,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,C2,];');
        Observer.Expect('Name shown', '[Second,N1,C2,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,C2,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardFillNew_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Kind = const(Second)) whose OnNewRecord takes Cust
    //   and Name from the filters shows the row [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is
    //   Cust: C2 and Count is 2; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and
    //   Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillNew";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillNewEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillInsert_Plain_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and no link, view or record onto a Card with where(Kind = const(Second)) whose
    //   OnInsertRecord takes Cust and Name from the filters opens a new record that shows [Second,,,] and stores [Second,N1,,typed]. In
    //   OnOpenPage Rec has an empty key, HasFilter is No and Count is 3; a by-value copy has no filters, counts all 5 rows and gets A1;
    //   RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertPlain.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillInsert(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillInsert(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillInsert(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=3;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillInsert_OnRec_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageOnRec onto a Card with where(Kind = const(Second)) whose OnInsertRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,,] and stores [Second,N1,,typed]. In OnOpenPage Rec is the
    //   row B2 of RunPageOnRec, HasFilter is No and Count is 3; a by-value copy has no filters, counts all 5 rows and gets A1;
    //   RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertOnRec.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillInsert(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillInsert(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillInsert(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [Second,B2,C2,] filters=;rec id=LT RCV Row: Second,B2 position=Field1=0(1),Field2=0(B2) hasfilter=No temporary=No count=3;copy id=LT RCV Row: Second,B2 filters= count=5 get A1=Yes;ref id=LT RCV Row: Second,B2 filters= count=3;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillInsert_Link_StoresSecond()
    // CLAIM: an action with RunPageMode = Create and RunPageLink onto a Card with where(Kind = const(Second)) whose OnInsertRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,,] and stores [Second,N1,C2,typed]. In OnOpenPage Rec has
    //   an empty key and holds Cust C2, GetFilters is Cust: C2 and Count is 2; a by-value copy has no filters, counts all 5 rows and gets
    //   A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillInsert(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillInsert(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillInsert(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'returned');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,C2,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,C2,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillInsert_View_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageView onto a Card with where(Kind = const(Second)) whose OnInsertRecord takes
    //   Cust and Name from the filters opens a new record that shows [Second,,,]; typing No. returns, typing Name in a TryFunction fails
    //   with TestValidation; the table then has the new rows [Second,N1,,typed]. In OnOpenPage Rec has an empty key and holds Name view,
    //   HasFilter is No and Count is 0; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the
    //   filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillInsert(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillInsert(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillInsert(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,,view] filters=;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=No temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters= count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeCreate_CardFillInsert_LinkView_StoresSecondAndRaises()
    // CLAIM: an action with RunPageMode = Create and RunPageLink and RunPageView onto a Card with where(Kind = const(Second)) whose
    //   OnInsertRecord takes Cust and Name from the filters opens a new record that shows [Second,,,]; typing No. returns, typing Name in
    //   a TryFunction fails with TestValidation; the table then has the new rows [Second,N1,C2,typed]. In OnOpenPage Rec has an empty key
    //   and holds Cust C2 and Name view, GetFilters is Cust: C2 and Count is 0; a by-value copy has no filters, counts all 5 rows and
    //   gets A1; RecordRef.GetTable keeps the filters and Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertLinkView.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('No', Answer(TryCardFillInsert(Target, 'No')));
        Observer.Observe('No triggers', Trace.Take());
        Observer.Observe('No shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Name', Answer(TryCardFillInsert(Target, 'Name')));
        Observer.Observe('Name triggers', Trace.Take());
        Observer.Observe('Name shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Observer.Observe('Close', Answer(TryCardFillInsert(Target, 'Close')));
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,view] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=0;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=0;new [Second,,,];agcr [Second,,,];');
        Observer.Expect('shown', '[Second,,,] editable=Yes');
        Observer.Expect('No', 'returned');
        Observer.Expect('No triggers', '');
        Observer.Expect('No shown', '[Second,N1,,] editable=Yes');
        Observer.Expect('Name', 'raised TestValidation|Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('Name triggers', 'insert [Second,N1,,];');
        Observer.Expect('Name shown', '[Second,N1,C2,typed] editable=Yes');
        Observer.Expect('Close', 'returned');
        Observer.Expect('closed', '');
        Observer.Expect('added', '[Second,N1,C2,typed] of 6');
        Observer.Verify();
    end;

    [Test]
    procedure RunPageModeEdit_CardFillInsert_Link_ShowsExistingRow()
    // CLAIM: an action with RunPageMode = Edit and RunPageLink onto a Card with where(Kind = const(Second)) whose OnInsertRecord takes
    //   Cust and Name from the filters shows the row [Second,B2,C2,]. In OnOpenPage Rec has an empty key and holds Cust C2, GetFilters is
    //   Cust: C2 and Count is 2; a by-value copy has no filters, counts all 5 rows and gets A1; RecordRef.GetTable keeps the filters and
    //   Count of Rec.
    var
        Observer: Codeunit "Probe Observer";
        Launcher: TestPage "LT RCV Launcher";
        Target: TestPage "LT RCV Card FillInsert";
    begin
        Initialize(Launcher);
        Target.Trap();
        Launcher.CardFillInsertEditLink.Invoke();
        Observer.Observe('open', Trace.Take());
        Observer.Observe('shown', StrSubstNo('[%1,%2,%3,%4] editable=%5', Target.Kind.Value(), Target."No.".Value(), Target.Cust.Value(), Target.Name.Value(), Target.Editable()));
        Target.Close();
        Observer.Observe('closed', Trace.Take());
        Observer.Observe('added', Added());
        Launcher.Close();
        Observer.Expect('open', 'open [First,,C2,] filters=Cust: C2;rec id=LT RCV Row: First,"" position=Field1=0(0),Field2=0() hasfilter=Yes temporary=No count=2;copy id=LT RCV Row: First,"" filters= count=5 get A1=Yes;ref id=LT RCV Row: First,"" filters=Cust: C2 count=2;agr [Second,B2,C2,];agcr [Second,B2,C2,];');
        Observer.Expect('shown', '[Second,B2,C2,] editable=Yes');
        Observer.Expect('closed', '');
        Observer.Expect('added', ' of 5');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCardConst(var Target: TestPage "LT RCV Card Const"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardFilter(var Target: TestPage "LT RCV Card Filter"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardTwo(var Target: TestPage "LT RCV Card Two"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardSort(var Target: TestPage "LT RCV Card Sort"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardLinked(var Target: TestPage "LT RCV Card Linked"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardNone(var Target: TestPage "LT RCV Card None"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDocumentConst(var Target: TestPage "LT RCV Document Const"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryListConst(var Target: TestPage "LT RCV List Const"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryListSort(var Target: TestPage "LT RCV List Sort"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryListNone(var Target: TestPage "LT RCV List None"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardFillNew(var Target: TestPage "LT RCV Card FillNew"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCardFillInsert(var Target: TestPage "LT RCV Card FillInsert"; Step: Text)
    begin
        case Step of
            'No':
                Target."No.".SetValue('N1');
            'Name':
                Target.Name.SetValue('typed');
            'Close':
                Target.Close();
        end;
    end;

    local procedure Answer(Returned: Boolean) Result: Text
    begin
        Result := 'returned';
        if not Returned then
            Result := 'raised ' + GetLastErrorCode() + '|' + GetLastErrorText();
        ClearLastError();
    end;
}
