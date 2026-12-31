// Objects for TestPageSetValueExprInsert_Tests.al: when TestPage.New's row is inserted around a SetValue on a control bound
// to a page variable. Every page logs what runs; DecH and DecN are header controls, DecR is in the repeater.
codeunit 88013 "SVI Log"
{
    SingleInstance = true;

    var
        Text_: TextBuilder;

    procedure Reset()
    begin
        Text_.Clear();
    end;

    procedure Add(Value: Text)
    begin
        Text_.Append(Value + '; ');
    end;

    procedure Get(): Text
    begin
        exit(Text_.ToText());
    end;

    procedure Seed(var Src: Record "SVI Line" temporary)
    begin
        Src.Init();
        Src."No." := 1;
        Src.Name := 'one';
        Src.Insert();
    end;

    procedure NoteT(Ctl: Text; V: Decimal; var Src: Record "SVI Line" temporary; XNo: Integer; XName: Text)
    var
        Other: Record "SVI Line" temporary;
        Stored: Boolean;
    begin
        Other.Copy(Src, true);
        Other.Reset();
        Stored := Other.Get(Src."No.");
        Add(StrSubstNo('val(%1=%2) stored=%3 count=%4 rec=%5/%6 xrec=%7/%8', Ctl, V, Stored, Other.Count(), Src."No.", Src.Name, XNo, XName));
    end;

    procedure NoteN(Ctl: Text; V: Decimal; No: Integer; Name: Text; XNo: Integer; XName: Text)
    var
        Other: Record "SVI Line";
        Stored: Boolean;
    begin
        Stored := Other.Get(No);
        Add(StrSubstNo('val(%1=%2) stored=%3 count=%4 rec=%5/%6 xrec=%7/%8', Ctl, V, Stored, Other.Count(), No, Name, XNo, XName));
    end;

    procedure RowsT(var Src: Record "SVI Line" temporary)
    var
        Other: Record "SVI Line" temporary;
    begin
        Other.Copy(Src, true);
        Other.Reset();
        Add('qrows:');
        if Other.FindSet() then
            repeat
                Add(StrSubstNo('%1/%2', Other."No.", Other.Name));
            until Other.Next() = 0;
    end;

    procedure RowsN()
    var
        Other: Record "SVI Line";
    begin
        Add('rows:');
        if Other.FindSet() then
            repeat
                Add(StrSubstNo('%1/%2', Other."No.", Other.Name));
            until Other.Next() = 0;
    end;
}

table 88015 "SVI Line"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { } }

    trigger OnInsert()
    var
        Log: Codeunit "SVI Log";
    begin
        Log.Add(StrSubstNo('OnInsert(%1)', Rec."No."));
    end;

    trigger OnModify()
    var
        Log: Codeunit "SVI Log";
    begin
        Log.Add(StrSubstNo('OnModify(%1)', Rec."No."));
    end;
}

table 88016 "SVI Buf"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Dec2; Decimal) { }
        field(4; Dec3; Decimal) { }
    }
    keys { key(PK; "No.") { } }
}

page 88017 "SVI Sheet"
{
    PageType = Worksheet;
    SourceTable = "SVI Line";
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
                field(DecN; Buf.Dec3) { ApplicationArea = All; Editable = false; trigger OnValidate() begin Log.NoteN('N', Buf.Dec3, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('R', Buf.Dec2, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88018 "SVI Sheet Instant"
{
    PageType = Worksheet;
    SourceTable = "SVI Line";
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('R', Buf.Dec2, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88019 "SVI Sheet Temp"
{
    PageType = Worksheet;
    SourceTable = "SVI Line";
    SourceTableTemporary = true;
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteT('H', Buf.Dec, Rec, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteT('R', Buf.Dec2, Rec, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnOpenPage() begin Log.Seed(Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.RowsT(Rec); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

// The shape of Item Tracking Lines: OnInsertRecord stores the temporary row itself and returns false.
page 88020 "SVI Sheet Tracking"
{
    PageType = Worksheet;
    SourceTable = "SVI Line";
    SourceTableTemporary = true;
    DelayedInsert = true;
    PopulateAllFields = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteT('H', Buf.Dec, Rec, xRec."No.", xRec.Name); end; }
                field(DecN; Buf.Dec3) { ApplicationArea = All; Editable = false; trigger OnValidate() begin Log.NoteT('N', Buf.Dec3, Rec, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteT('R', Buf.Dec2, Rec, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnOpenPage() begin Log.Seed(Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); Rec.Insert(); exit(false); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(false); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.RowsT(Rec); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88021 "SVI Plain List"
{
    PageType = List;
    SourceTable = "SVI Line";
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('R', Buf.Dec2, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88022 "SVI Part"
{
    PageType = ListPart;
    SourceTable = "SVI Line";
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('R', Buf.Dec2, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88023 "SVI Part Instant"
{
    PageType = ListPart;
    SourceTable = "SVI Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecR; Buf.Dec2) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('R', Buf.Dec2, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88024 "SVI Host"
{
    PageType = Card;
    layout { area(Content) { part(Lines; "SVI Part") { ApplicationArea = All; } } }
}

page 88025 "SVI Host Instant"
{
    PageType = Card;
    layout { area(Content) { part(Lines; "SVI Part Instant") { ApplicationArea = All; } } }
}

page 88026 "SVI Document"
{
    PageType = Document;
    SourceTable = "SVI Line";
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}

page 88027 "SVI Document Instant"
{
    PageType = Document;
    SourceTable = "SVI Line";
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(DecH; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.NoteN('H', Buf.Dec, Rec."No.", Rec.Name, xRec."No.", xRec.Name); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('OnNewRecord'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('OnInsertRecord'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('OnModifyRecord'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add(StrSubstNo('agr(%1)', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('agcr(%1)', Rec."No.")); end;

    var
        Buf: Record "SVI Buf";
        Log: Codeunit "SVI Log";
}
