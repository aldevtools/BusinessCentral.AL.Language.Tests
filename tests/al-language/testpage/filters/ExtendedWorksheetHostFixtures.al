// Objects of ExtendedWorksheetHostTests.al.

namespace AlLanguage.TestPage;

enum 93920 "XA HXT Doc"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; "Return Order") { Caption = 'Return Order'; }
}

codeunit 93920 "XA HXT Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Skipped: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure SkipRow(NewSkipped: Integer)
    begin
        Skipped := NewSkipped;
    end;

    procedure SkippedRow(): Integer
    begin
        exit(Skipped);
    end;
}

table 93920 "XA HXT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "XA HXT Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Kind; Integer) { }
        field(5; "Doc Filter"; Enum "XA HXT Doc") { FieldClass = FlowFilter; }
        field(6; Qty; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("XA HXT Entry".Amount where("Line Id" = field(Id), DocType = field("Doc Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93921 "XA HXT Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Line Id"; Integer) { }
        field(3; DocType; Enum "XA HXT Doc") { }
        field(4; Amount; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 93920 "XA HXT Part"
{
    PageType = CardPart;
    SourceTable = "XA HXT Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(DocCtl; Rec.DocType) { ApplicationArea = All; }
            field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('P:' + Format(Rec.Id));
    end;
}

page 93921 "XA HXT Second"
{
    PageType = CardPart;
    SourceTable = "XA HXT Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(DocCtl; Rec.DocType) { ApplicationArea = All; }
            field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('Q:' + Format(Rec.Id));
    end;
}

page 93922 "XA HXT List"
{
    PageType = ListPart;
    SourceTable = "XA HXT Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('L:' + Format(Rec.Id));
    end;
}

page 93923 "XA HXT List NoIns"
{
    PageType = ListPart;
    SourceTable = "XA HXT Line";
    InsertAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('L:' + Format(Rec.Id));
    end;
}

page 93930 "XA HXT Plain"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93931 "XA HXT RowOwn"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;
}

page 93932 "XA HXT CurrOwn"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;
}

page 93933 "XA HXT Both"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;
}

page 93934 "XA HXT Find"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('F:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 93935 "XA HXT FindNext"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('F:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "XA HXT Log";
    begin
        Log.Add('N:' + Format(Steps));
        exit(Rec.Next(Steps));
    end;
}

page 93936 "XA HXT Const"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), Kind = const(0);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93937 "XA HXT ConstMiss"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), DocType = const(Order);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93938 "XA HXT Term"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), Kind = filter(0 .. 5);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93939 "XA HXT Prov"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            part(SecondPart; "XA HXT Second")
            {
                ApplicationArea = All;
                Provider = InfoPart;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93940 "XA HXT ListC"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
            part(InfoPart; "XA HXT List")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93941 "XA HXT ListCN"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
            part(InfoPart; "XA HXT List NoIns")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93942 "XA HXT CardC"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 93943 "XA HXT Flow"
{
    PageType = Worksheet;
    SourceTable = "XA HXT Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXT Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Doc Filter" = field("Doc Filter");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXT Line";
                    Log: Codeunit "XA HXT Log";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXT Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        if I <> Log.SkippedRow() then
                            Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
