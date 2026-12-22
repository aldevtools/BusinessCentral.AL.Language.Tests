// Fixtures of WorksheetListFiltersTests.al: a source table with an enum, boolean and text fields, a log codeunit, three page parts and nine hosts.
// local object: the page shapes are what the tests check.

enum 80717 "WLM Doc"
{
    Extensible = true;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; Mock) { Caption = 'Mock Document'; }
    value(3; "Blanket Order") { Caption = 'Blanket Order'; }
}

table 80718 "WLM Info"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[30]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 80719 "WLM Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "WLM Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
        field(5; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "WLM Doc"; NewHist: Boolean)
    var
        Info: Record "WLM Info";
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.DocType := NewType;
        Rec.IsHist := NewHist;
        Rec.Name := 'R' + Format(NewId);
        Rec.Note := 'N' + Format(NewId);
        Rec.Insert();
        Info.Init();
        Info.Code := Rec.Name;
        Info.Descr := 'I' + Format(NewId);
        Info.Insert();
    end;

    procedure Fill(Count: Integer)
    var
        Info: Record "WLM Info";
        Next: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Info.DeleteAll();
        AddRow(1, "WLM Doc"::Quote, false);
        AddRow(2, "WLM Doc"::"Order", false);
        AddRow(3, "WLM Doc"::Mock, true);
        if Count < 4 then
            exit;
        AddRow(4, "WLM Doc"::Quote, true);
        AddRow(5, "WLM Doc"::"Order", false);
        AddRow(6, "WLM Doc"::"Blanket Order", true);
        for Next := 7 to Count do
            AddRow(Next, Enum::"WLM Doc".FromInteger(Next mod 4), Next mod 2 = 0);
    end;
}

codeunit 80720 "WLM Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        if Result = '' then
            exit('-');
        exit(Result);
    end;

    procedure SetRows(NewCount: Integer)
    begin
        RowCount := NewCount;
    end;

    procedure Rows(): Integer
    begin
        if RowCount = 0 then
            exit(6);
        exit(RowCount);
    end;
}

page 80693 "WLM P L B"
{
    PageType = ListPart;
    SourceTable = "WLM Info";
    Caption = 'WLM P L B';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec.Code) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 80694 "WLM P C B"
{
    PageType = CardPart;
    SourceTable = "WLM Info";
    Caption = 'WLM P C B';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeCtl; Rec.Code) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 80695 "WLM P L M"
{
    PageType = ListPart;
    SourceTable = "WLM Info";
    Caption = 'WLM P L M';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec.Code) { ApplicationArea = All; }
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('F.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 80696 "WLM H xnB"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H xnB';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
            part(InfoPart; "WLM P L B")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80697 "WLM H xnBe"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H xnBe';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
            part(InfoPart; "WLM P L B")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
                Editable = false;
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80698 "WLM H xcB"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H xcB';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
            part(InfoPart; "WLM P C B")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80699 "WLM H lnM"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H lnM';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLM P L M")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80704 "WLM H dlM"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H dlM';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLM P L M")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80705 "WLM H Wfnac"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H Wfnac';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80714 "WLM H Dfnac"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H Dfnac';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80715 "WLM H Lfnac"
{
    PageType = List;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H Lfnac';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLM Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 80716 "WLM H Waa"
{
    PageType = Worksheet;
    SourceTable = "WLM Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLM H Waa';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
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
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(Fill3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLM Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    Rec.Get(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLM Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;
}
