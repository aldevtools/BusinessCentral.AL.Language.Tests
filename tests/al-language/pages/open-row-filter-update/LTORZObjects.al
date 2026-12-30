// Fixtures of "LT ORZ Tests" (79900): more shapes of the header control that filters and calls CurrPage.Update.
// Same trace as "LT ORW Tests". The log is this test codeunit's own; it also carries what each test case switches on.
// `R4-7` = OnAfterGetRecord of the lines 4 to 7 in turn (`R7-4` downwards), `N` = OnNewRecord, `C3` =
// OnAfterGetCurrRecord on line 3.

table 79900 "LT ORZ Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Integer) { DataClassification = SystemMetadata; }
        field(2; "Document No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Tag; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc Type", "Document No.", "Line No.") { Clustered = true; }
    }
}

table 79901 "LT ORZ LineB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Integer) { DataClassification = SystemMetadata; }
        field(2; "Document No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Tag; Code[20]) { DataClassification = SystemMetadata; }
        field(5; Data; Blob) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc Type", "Document No.", "Line No.") { Clustered = true; }
    }
}

codeunit 79901 "LT ORZ Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunFrom: Integer;
        RunTo: Integer;
        InRun: Boolean;
        Kinds: array[3] of Integer;
        Expr: Text;
        Expr2: Text;
        Flags: List of [Text];
        OpenRow: Integer;
        OpenDoc: Code[20];
        Filters: Text;

    procedure Reset()
    begin
        Entries := '';
        InRun := false;
        Kinds[1] := 0;
        Kinds[2] := 0;
        Kinds[3] := 0;
        Expr := '';
        Expr2 := '';
        Clear(Flags);
        OpenRow := 0;
        Filters := '';
    end;

    // the filter of step n: 0 none, 1 SetFilter(Tag, Expr), 2 SetRange("Document No.", 'D2'), 3 SetRange(Tag, 'B', 'O'),
    // 4 SetFilter(Tag, Expr2), 5 SetRange(Tag)
    procedure SetKind(Step: Integer; Kind: Integer)
    begin
        Kinds[Step] := Kind;
    end;

    procedure Kind(Step: Integer): Integer
    begin
        exit(Kinds[Step]);
    end;

    procedure SetExpr(NewExpr: Text)
    begin
        Expr := NewExpr;
    end;

    procedure FilterExpr(): Text
    begin
        exit(Expr);
    end;

    procedure SetExpr2(NewExpr: Text)
    begin
        Expr2 := NewExpr;
    end;

    procedure FilterExpr2(): Text
    begin
        exit(Expr2);
    end;

    // EDIT, PRE, UPDATE, SAVE, BLOB, DEST
    procedure Switch(Name: Text)
    begin
        Flags.Add(Name);
    end;

    procedure IsOn(Name: Text): Boolean
    begin
        exit(Flags.Contains(Name));
    end;

    procedure SetOpenRow(Doc: Code[20]; Row: Integer)
    begin
        OpenDoc := Doc;
        OpenRow := Row;
    end;

    procedure RowAtOpen(): Integer
    begin
        exit(OpenRow);
    end;

    procedure DocAtOpen(): Code[20]
    begin
        exit(OpenDoc);
    end;

    procedure SetFilters(NewFilters: Text)
    begin
        Filters := NewFilters;
    end;

    procedure GetFiltersSeen(): Text
    begin
        exit(Filters);
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure Row(No: Integer)
    begin
        if InRun then begin
            if (No = RunTo + 1) and (RunTo >= RunFrom) then begin
                RunTo := No;
                exit;
            end;
            if (No = RunTo - 1) and (RunTo <= RunFrom) then begin
                RunTo := No;
                exit;
            end;
        end;
        Flush();
        InRun := true;
        RunFrom := No;
        RunTo := No;
    end;

    local procedure Flush()
    begin
        if not InRun then
            exit;
        Entries += 'R' + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        InRun := false;
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;
}

page 79900 "LT ORZ Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT ORZ Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        case Log.Kind(Sel) of
                            1:
                                Rec.SetFilter(Tag, Log.FilterExpr());
                            2:
                                Rec.SetRange("Document No.", 'D2');
                            3:
                                Rec.SetRange(Tag, 'B', 'O');
                            4:
                                Rec.SetFilter(Tag, Log.FilterExpr2());
                            5:
                                Rec.SetRange(Tag);
                        end;
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    TempAll: Record "LT ORZ Line" temporary;
                    TempSelected: Record "LT ORZ Line" temporary;
                    See: Text;
                    Marked: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                    TempAll.Copy(Rec, true);
                    if TempAll.FindSet() then
                        repeat
                            See += Format(TempAll."Line No.") + ',';
                        until TempAll.Next() = 0;
                    TempSelected.Copy(Rec, true);
                    TempSelected.Reset();
                    CurrPage.SetSelectionFilter(TempSelected);
                    if Log.IsOn('DEST') then
                        Log.Add('d=' + TempSelected.GetFilters() + '/' + Format(TempSelected.MarkedOnly()) + '/' + Format(TempSelected.Count()));
                    if TempSelected.FindSet() then
                        repeat
                            Marked += Format(TempSelected."Line No.") + ',';
                        until TempSelected.Next() = 0;
                    Log.Add('see=' + See);
                    Log.Add('sel=' + Marked);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    procedure Share(var TempLine: Record "LT ORZ Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79901 "LT ORZ List"
{
    PageType = List;
    SourceTable = "LT ORZ Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        case Log.Kind(Sel) of
                            1:
                                Rec.SetFilter(Tag, Log.FilterExpr());
                            2:
                                Rec.SetRange("Document No.", 'D2');
                            3:
                                Rec.SetRange(Tag, 'B', 'O');
                            4:
                                Rec.SetFilter(Tag, Log.FilterExpr2());
                            5:
                                Rec.SetRange(Tag);
                        end;
                        if Log.IsOn('SAVE') then
                            CurrPage.SaveRecord();
                        CurrPage.Update(Log.IsOn('UPDATE'));
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    AllLine: Record "LT ORZ Line";
                    SelectedLine: Record "LT ORZ Line";
                    See: Text;
                    Marked: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                    AllLine.Copy(Rec);
                    if AllLine.FindSet() then
                        repeat
                            See += Format(AllLine."Line No.") + ',';
                        until AllLine.Next() = 0;
                    CurrPage.SetSelectionFilter(SelectedLine);
                    if Log.IsOn('DEST') then
                        Log.Add('d=' + SelectedLine.GetFilters() + '/' + Format(SelectedLine.MarkedOnly()) + '/' + Format(SelectedLine.Count()));
                    if SelectedLine.FindSet() then
                        repeat
                            Marked += Format(SelectedLine."Line No.") + ',';
                        until SelectedLine.Next() = 0;
                    Log.Add('see=' + See);
                    Log.Add('sel=' + Marked);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.IsOn('PRE') then
            Rec.SetFilter("Line No.", '1..99');
        if Log.RowAtOpen() <> 0 then
            Rec.Get(1, Log.DocAtOpen(), Log.RowAtOpen());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}
