// Fixtures of "LT ORW Tests" (79760): a header control filters on the second field of a three field key, or on a date
// outside the key, and calls CurrPage.Update(false). The pages: a modal Worksheet over a temporary table (without and
// with a Blob field) and a List over a database table. The log is this test codeunit's own. `R4-7` =
// OnAfterGetRecord of the lines 4 to 7 in turn.

table 79760 "LT ORW Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Integer) { DataClassification = SystemMetadata; }
        field(2; "Document No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; "Rcpt Date"; Date) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc Type", "Document No.", "Line No.") { Clustered = true; }
    }
}

table 79761 "LT ORW LineB"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Integer) { DataClassification = SystemMetadata; }
        field(2; "Document No."; Code[20]) { DataClassification = SystemMetadata; }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; "Rcpt Date"; Date) { DataClassification = SystemMetadata; }
        field(5; Data; Blob) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Doc Type", "Document No.", "Line No.") { Clustered = true; }
    }
}

codeunit 79761 "LT ORW Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunFrom: Integer;
        RunTo: Integer;
        InRun: Boolean;
        OpenMode: Integer;

    // 0 = OnOpenPage leaves Editable alone, 1 = := true, 2 = := a function that returns true, 3 = := false
    procedure SetMode(NewMode: Integer)
    begin
        OpenMode := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(OpenMode);
    end;

    procedure ReturnTrue(): Boolean
    begin
        exit(true);
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure Row(No: Integer)
    begin
        if InRun and (No = RunTo + 1) then begin
            RunTo := No;
            exit;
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

    // the value of the header control: 1 and 3 filter Document No. (a value with rows, one without), 2 and 4 the date
    procedure DocValue(Sel: Integer): Code[20]
    begin
        if Sel = 3 then
            exit('D9');
        exit('D2');
    end;

    procedure DateLimit(Sel: Integer): Date
    begin
        if Sel = 4 then
            exit(DMY2Date(1, 1, 2025));
        exit(DMY2Date(15, 1, 2026));
    end;
}

page 79760 "LT ORW Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT ORW Line";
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
                        case Sel of
                            1, 3:
                                Rec.SetRange("Document No.", Log.DocValue(Sel));
                            2, 4:
                                Rec.SetFilter("Rcpt Date", '%1..%2', 0D, Log.DateLimit(Sel));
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
                field(DateCtl; Rec."Rcpt Date") { ApplicationArea = All; }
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
                    TempAll: Record "LT ORW Line" temporary;
                    TempSelected: Record "LT ORW Line" temporary;
                    See: Text;
                    Marked: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    TempAll.Copy(Rec, true);
                    if TempAll.FindSet() then
                        repeat
                            See += Format(TempAll."Line No.") + ',';
                        until TempAll.Next() = 0;
                    TempSelected.Copy(Rec, true);
                    TempSelected.Reset();
                    CurrPage.SetSelectionFilter(TempSelected);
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
        Log: Codeunit "LT ORW Log";
        Sel: Integer;

    procedure Share(var TempLine: Record "LT ORW Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        case Log.Mode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := Log.ReturnTrue();
            3:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79761 "LT ORW SheetB"
{
    PageType = Worksheet;
    SourceTable = "LT ORW LineB";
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
                        case Sel of
                            1, 3:
                                Rec.SetRange("Document No.", Log.DocValue(Sel));
                            2, 4:
                                Rec.SetFilter("Rcpt Date", '%1..%2', 0D, Log.DateLimit(Sel));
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
                field(DateCtl; Rec."Rcpt Date") { ApplicationArea = All; }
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
                    TempAll: Record "LT ORW LineB" temporary;
                    TempSelected: Record "LT ORW LineB" temporary;
                    See: Text;
                    Marked: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    TempAll.Copy(Rec, true);
                    if TempAll.FindSet() then
                        repeat
                            See += Format(TempAll."Line No.") + ',';
                        until TempAll.Next() = 0;
                    TempSelected.Copy(Rec, true);
                    TempSelected.Reset();
                    CurrPage.SetSelectionFilter(TempSelected);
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
        Log: Codeunit "LT ORW Log";
        Sel: Integer;

    procedure Share(var TempLine: Record "LT ORW LineB" temporary)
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

page 79762 "LT ORW List"
{
    PageType = List;
    SourceTable = "LT ORW Line";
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
                        case Sel of
                            1, 3:
                                Rec.SetRange("Document No.", Log.DocValue(Sel));
                            2, 4:
                                Rec.SetFilter("Rcpt Date", '%1..%2', 0D, Log.DateLimit(Sel));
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
                field(DateCtl; Rec."Rcpt Date") { ApplicationArea = All; }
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
                    AllLine: Record "LT ORW Line";
                    SelectedLine: Record "LT ORW Line";
                    See: Text;
                    Marked: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    AllLine.Copy(Rec);
                    if AllLine.FindSet() then
                        repeat
                            See += Format(AllLine."Line No.") + ',';
                        until AllLine.Next() = 0;
                    CurrPage.SetSelectionFilter(SelectedLine);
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
        Log: Codeunit "LT ORW Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        case Log.Mode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := Log.ReturnTrue();
            3:
                CurrPage.Editable := false;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}
