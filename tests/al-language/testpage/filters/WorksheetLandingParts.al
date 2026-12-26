// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects (enum WLP Doc, tables WLP Line and WLP Info, pages WLP P (parts) and WLP H (hosts), WLP Log, WLP Tests)
// Probe: from al-runner issue 8230 (a search page whose test filters a Boolean or Enum field with a text that starts with '='). The file measures a dropped "=" text on a temporary Worksheet with one part: CardPart in the FactBoxes area, ListPart in the FactBoxes area and ListPart in the content area; the part linked from a field, not linked, linked by a constant; the part with OnAfterGetRecord and OnAfterGetCurrRecord, with OnFindRecord, with OnFindRecord and OnNextRecord, and with all four. And a write into the host row before the drop, with a visible part, a part hidden by Visible = false and by a Visible variable. A write into the part row followed by a drop is measured for the visible, linked CardPart only (cells cnW pw_drop and pw_unch); the other pw_real cells write the part row and then set a real filter ('<>Order').
// local object: the page shapes and the enums are what the tests check.
// What BC did: see the assertions (measured on a local BC sandbox; every assertion passed on each version below).
// BC versions: 27.5, 28.5, 29.0

enum 85037 "WLP Doc"
{
    Extensible = true;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; Mock) { Caption = 'Mock Document'; }
    value(3; "Blanket Order") { Caption = 'Blanket Order'; }
}

table 85038 "WLP Info"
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

table 85039 "WLP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "WLP Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
        field(5; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "WLP Doc"; NewHist: Boolean)
    var
        Info: Record "WLP Info";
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
        Info: Record "WLP Info";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Info.DeleteAll();
        AddRow(1, "WLP Doc"::Quote, false);
        AddRow(2, "WLP Doc"::"Order", false);
        AddRow(3, "WLP Doc"::Mock, true);
        if Count < 4 then
            exit;
        AddRow(4, "WLP Doc"::Quote, true);
        AddRow(5, "WLP Doc"::"Order", false);
        AddRow(6, "WLP Doc"::"Blanket Order", true);
    end;
}

page 85040 "WLP P C B"
{
    PageType = CardPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P C B';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 85041 "WLP P C F"
{
    PageType = CardPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P C F';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85042 "WLP P C N"
{
    PageType = CardPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P C N';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('F.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85043 "WLP P C M"
{
    PageType = CardPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P C M';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('F.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 85044 "WLP P C W"
{
    PageType = CardPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P C W';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Mod:' + Rec.Code);
        exit(true);
    end;
}

page 85045 "WLP P L B"
{
    PageType = ListPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P L B';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 85046 "WLP P L F"
{
    PageType = ListPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P L F';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85047 "WLP P L N"
{
    PageType = ListPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P L N';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('F.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85048 "WLP P L M"
{
    PageType = ListPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P L M';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('F.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 85049 "WLP P L W"
{
    PageType = ListPart;
    SourceTable = "WLP Info";
    Caption = 'WLP P L W';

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
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('F.Mod:' + Rec.Code);
        exit(true);
    end;
}

page 85050 "WLP H cnB"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H cnB';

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
            part(InfoPart; "WLP P C B")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85051 "WLP H cnF"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H cnF';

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
            part(InfoPart; "WLP P C F")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85052 "WLP H cnN"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H cnN';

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
            part(InfoPart; "WLP P C N")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85053 "WLP H cnM"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H cnM';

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
            part(InfoPart; "WLP P C M")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85057 "WLP H c0M"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H c0M';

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
            part(InfoPart; "WLP P C M")
            {
                ApplicationArea = All;
                
                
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85066 "WLP H ckM"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H ckM';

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
            part(InfoPart; "WLP P C M")
            {
                ApplicationArea = All;
                SubPageLink = Code = const('R2');
                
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85067 "WLP H lnB"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lnB';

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
            part(InfoPart; "WLP P L B")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85068 "WLP H lnF"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lnF';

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
            part(InfoPart; "WLP P L F")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85069 "WLP H lnN"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lnN';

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
            part(InfoPart; "WLP P L N")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85070 "WLP H lnM"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lnM';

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
            part(InfoPart; "WLP P L M")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85076 "WLP H lkF"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lkF';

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
            part(InfoPart; "WLP P L F")
            {
                ApplicationArea = All;
                SubPageLink = Code = const('R2');
                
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85079 "WLP H xnB"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H xnB';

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
            part(InfoPart; "WLP P L B")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85090 "WLP H xnM"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H xnM';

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
            part(InfoPart; "WLP P L M")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85091 "WLP H x0B"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H x0B';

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
            part(InfoPart; "WLP P L B")
            {
                ApplicationArea = All;
                
                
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85099 "WLP H cnW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H cnW';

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
            part(InfoPart; "WLP P C W")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

page 85180 "WLP H lnW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H lnW';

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
            part(InfoPart; "WLP P L W")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

page 85101 "WLP H xnW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H xnW';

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
            part(InfoPart; "WLP P L W")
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

page 85102 "WLP H hsW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H hsW';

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
            part(InfoPart; "WLP P C W")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
                Visible = false;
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

page 85103 "WLP H heW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H heW';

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
            part(InfoPart; "WLP P C W")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
                Visible = ShowPart;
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;

    var
        ShowPart: Boolean;
}

page 85104 "WLP H htW"
{
    PageType = Worksheet;
    SourceTable = "WLP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLP H htW';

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
            part(InfoPart; "WLP P C W")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
                Visible = ShowPart;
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
                    Log: Codeunit "WLP Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLP Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLP Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;

    trigger OnOpenPage()
    begin
        ShowPart := true;
    end;

    var
        ShowPart: Boolean;
}

codeunit 85266 "WLP Log"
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

codeunit 85268 "WLP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLP Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "WLP Line";
        Info: Record "WLP Info";
    begin
        Line.DeleteAll();
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;
    [TryFunction]
    local procedure TrySet_cnB(var P: TestPage "WLP H cnB"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_cnB(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H cnB";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnB(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_cnB_drop()
    begin
        Log.SetRows(0);
        Run_cnB('Edit', 'drop', Observer);
        Run_cnB('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_cnF(var P: TestPage "WLP H cnF"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_cnF(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H cnF";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnF(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_cnF_drop()
    begin
        Log.SetRows(0);
        Run_cnF('Edit', 'drop', Observer);
        Run_cnF('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_cnN(var P: TestPage "WLP H cnN"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_cnN(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H cnN";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnN(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_cnN_drop()
    begin
        Log.SetRows(0);
        Run_cnN('Edit', 'drop', Observer);
        Run_cnN('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_cnM(var P: TestPage "WLP H cnM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_cnM(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H cnM";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnM(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnM(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_cnM(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_cnM_nocall()
    begin
        Log.SetRows(0);
        Run_cnM('Edit', 'nocall', Observer);
        Run_cnM('View', 'nocall', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.nocall.next', 'Yes:4');
        Observer.Expect('Edit.nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.nocall.first', 'Yes:1');
        Observer.Expect('Edit.nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.nocall.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.nocall.closedb', 'Yes|I3');
        Observer.Expect('View.nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.nocall.next', 'Yes:4');
        Observer.Expect('View.nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.nocall.first', 'Yes:1');
        Observer.Expect('View.nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.nocall.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.nocall.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_cnM_drop()
    begin
        Log.SetRows(0);
        Run_cnM('Edit', 'drop', Observer);
        Run_cnM('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_cnM_drop_unch()
    begin
        Log.SetRows(0);
        Run_cnM('Edit', 'drop_unch', Observer);
        Run_cnM('View', 'drop_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.next', 'Yes:4');
        Observer.Expect('Edit.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.drop_unch.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.drop_unch.ids', '3,4,6,0');
        Observer.Expect('Edit.drop_unch.closedb', 'Yes|I3');
        Observer.Expect('View.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.s3', 'Yes||3');
        Observer.Expect('View.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.next', 'Yes:4');
        Observer.Expect('View.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.drop_unch.first', 'Yes:3');
        Observer.Expect('View.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.drop_unch.ids', '3,4,6,0');
        Observer.Expect('View.drop_unch.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_c0M(var P: TestPage "WLP H c0M"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_c0M(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H c0M";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_c0M(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_c0M_drop()
    begin
        Log.SetRows(0);
        Run_c0M('Edit', 'drop', Observer);
        Run_c0M('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.AGCR:R1;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_ckM(var P: TestPage "WLP H ckM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_ckM(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H ckM";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_ckM(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_ckM_drop()
    begin
        Log.SetRows(0);
        Run_ckM('Edit', 'drop', Observer);
        Run_ckM('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:R2;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R2;F.AGCR:R2;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:R2;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R2;F.AGCR:R2;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_lnB(var P: TestPage "WLP H lnB"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lnB(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lnB";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnB(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lnB_drop()
    begin
        Log.SetRows(0);
        Run_lnB('Edit', 'drop', Observer);
        Run_lnB('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_lnF(var P: TestPage "WLP H lnF"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lnF(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lnF";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnF(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lnF_drop()
    begin
        Log.SetRows(0);
        Run_lnF('Edit', 'drop', Observer);
        Run_lnF('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=>;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=>;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_lnN(var P: TestPage "WLP H lnN"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lnN(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lnN";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnN(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnN(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_lnN(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lnN_drop()
    begin
        Log.SetRows(0);
        Run_lnN('Edit', 'drop', Observer);
        Run_lnN('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;F.Find:=>;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;F.Find:=>;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_lnN_drop_unch()
    begin
        Log.SetRows(0);
        Run_lnN('Edit', 'drop_unch', Observer);
        Run_lnN('View', 'drop_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;F.Find:=>;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.next', 'Yes:4');
        Observer.Expect('Edit.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop_unch.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('Edit.drop_unch.ids', '3,4,6,0');
        Observer.Expect('Edit.drop_unch.closedb', 'Yes|I3');
        Observer.Expect('View.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Next:1>0;F.Next:-1>0;F.Find:=>;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.s3', 'Yes||3');
        Observer.Expect('View.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.next', 'Yes:4');
        Observer.Expect('View.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop_unch.first', 'Yes:3');
        Observer.Expect('View.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:=><;F.Next:1>0;F.Next:-1>0;');
        Observer.Expect('View.drop_unch.ids', '3,4,6,0');
        Observer.Expect('View.drop_unch.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_lnM(var P: TestPage "WLP H lnM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lnM(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lnM";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnM(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lnM_drop()
    begin
        Log.SetRows(0);
        Run_lnM('Edit', 'drop', Observer);
        Run_lnM('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_lkF(var P: TestPage "WLP H lkF"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lkF(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lkF";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lkF(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lkF_drop()
    begin
        Log.SetRows(0);
        Run_lkF('Edit', 'drop', Observer);
        Run_lkF('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=>;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=>;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_xnB(var P: TestPage "WLP H xnB"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_xnB(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H xnB";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_xnB(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_xnB_drop()
    begin
        Log.SetRows(0);
        Run_xnB('Edit', 'drop', Observer);
        Run_xnB('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_xnM(var P: TestPage "WLP H xnM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_xnM(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H xnM";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_xnM(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_xnM_drop()
    begin
        Log.SetRows(0);
        Run_xnM('Edit', 'drop', Observer);
        Run_xnM('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_x0B(var P: TestPage "WLP H x0B"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_x0B(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H x0B";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_x0B(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_x0B_drop()
    begin
        Log.SetRows(0);
        Run_x0B('Edit', 'drop', Observer);
        Run_x0B('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R2;F.AGR:R3;F.AGR:R4;F.AGR:R5;F.AGR:R6;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R2;F.AGR:R3;F.AGR:R4;F.AGR:R5;F.AGR:R6;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_cnW(var P: TestPage "WLP H cnW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_cnW(var P: TestPage "WLP H cnW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_cnW(var P: TestPage "WLP H cnW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_cnW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H cnW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_cnW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_cnW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi3', Format(Ok) + '|' + Info.Descr);
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's4', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err4');
                    O.Observe(Pfx + 'log4', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi5', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look6', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog6', Log.Take());
                end;
            'pw_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnW(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TryW_cnW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w3', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr3');
                    Ok := TryV_cnW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv3', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr3');
                    O.Observe(Pfx + 'wlog3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's5', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err5');
                    O.Observe(Pfx + 'log5', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi6', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look7', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog7', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_cnW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_cnW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_cnW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_note_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_cnW(P, 'NoteCtl', 'N3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_cnW(P, 'NoteCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
            'hw_note_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_cnW(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TryW_cnW(P, 'NoteCtl', 'N3x');
                    O.Observe(Pfx + 'w3', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr3');
                    Ok := TryV_cnW(P, 'NoteCtl', Val);
                    O.Observe(Pfx + 'wv3', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr3');
                    O.Observe(Pfx + 'wlog3', Log.Take());
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's4', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err4');
                    O.Observe(Pfx + 'log4', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_cnW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_cnW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_cnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_cnW_drop()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'drop', Observer);
        Run_cnW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_cnW_pw_drop()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'pw_drop', Observer);
        Run_cnW('View', 'pw_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_drop.w2', 'Yes');
        Observer.Expect('Edit.pw_drop.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_drop.wlog2', '-');
        Observer.Expect('Edit.pw_drop.dbi3', 'Yes|I3');
        Observer.Expect('Edit.pw_drop.s4', 'Yes||1');
        Observer.Expect('Edit.pw_drop.log4', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_drop.dbi5', 'Yes|I3');
        Observer.Expect('Edit.pw_drop.look6', '3|R3|N3');
        Observer.Expect('Edit.pw_drop.looklog6', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_drop.next', 'Yes:4');
        Observer.Expect('Edit.pw_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_drop.first', 'Yes:1');
        Observer.Expect('Edit.pw_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.pw_drop.closedb', 'Yes|I3');
        Observer.Expect('View.pw_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_drop.w2', 'Yes');
        Observer.Expect('View.pw_drop.wv2', 'Yes|X3');
        Observer.Expect('View.pw_drop.wlog2', '-');
        Observer.Expect('View.pw_drop.dbi3', 'Yes|I3');
        Observer.Expect('View.pw_drop.s4', 'Yes||1');
        Observer.Expect('View.pw_drop.log4', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_drop.dbi5', 'Yes|I3');
        Observer.Expect('View.pw_drop.look6', '3|R3|N3');
        Observer.Expect('View.pw_drop.looklog6', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_drop.next', 'Yes:4');
        Observer.Expect('View.pw_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_drop.first', 'Yes:1');
        Observer.Expect('View.pw_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.pw_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_cnW_pw_unch()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'pw_unch', Observer);
        Run_cnW('View', 'pw_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.pw_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.pw_unch.w3', 'Yes');
        Observer.Expect('Edit.pw_unch.wv3', 'Yes|X3');
        Observer.Expect('Edit.pw_unch.wlog3', '-');
        Observer.Expect('Edit.pw_unch.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_unch.s5', 'Yes||3');
        Observer.Expect('Edit.pw_unch.log5', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.pw_unch.dbi6', 'Yes|I3');
        Observer.Expect('Edit.pw_unch.look7', '3|R3|N3');
        Observer.Expect('Edit.pw_unch.looklog7', '-');
        Observer.Expect('Edit.pw_unch.next', 'Yes:4');
        Observer.Expect('Edit.pw_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_unch.first', 'Yes:3');
        Observer.Expect('Edit.pw_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_unch.ids', '3,4,6,0');
        Observer.Expect('Edit.pw_unch.closedb', 'Yes|I3');
        Observer.Expect('View.pw_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.pw_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.pw_unch.w3', 'Yes');
        Observer.Expect('View.pw_unch.wv3', 'Yes|X3');
        Observer.Expect('View.pw_unch.wlog3', '-');
        Observer.Expect('View.pw_unch.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_unch.s5', 'Yes||3');
        Observer.Expect('View.pw_unch.log5', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.pw_unch.dbi6', 'Yes|I3');
        Observer.Expect('View.pw_unch.look7', '3|R3|N3');
        Observer.Expect('View.pw_unch.looklog7', '-');
        Observer.Expect('View.pw_unch.next', 'Yes:4');
        Observer.Expect('View.pw_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_unch.first', 'Yes:3');
        Observer.Expect('View.pw_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_unch.ids', '3,4,6,0');
        Observer.Expect('View.pw_unch.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_cnW_pw_real()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'pw_real', Observer);
        Run_cnW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.w2', 'Yes');
        Observer.Expect('Edit.pw_real.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|I3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.w2', 'Yes');
        Observer.Expect('View.pw_real.wv2', 'Yes|X3');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_cnW_hw_note_drop()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'hw_note_drop', Observer);
        Run_cnW('View', 'hw_note_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('Edit.hw_note_drop.wlog2', '-');
        Observer.Expect('Edit.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('Edit.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.hw_note_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_note_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_note_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.w2', 'Yes');
        Observer.Expect('View.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('View.hw_note_drop.wlog2', '-');
        Observer.Expect('View.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('View.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.hw_note_drop.next', 'Yes:4');
        Observer.Expect('View.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_note_drop.first', 'Yes:1');
        Observer.Expect('View.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_note_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_cnW_hw_note_unch()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'hw_note_unch', Observer);
        Run_cnW('View', 'hw_note_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_note_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_note_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.hw_note_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.hw_note_unch.w3', 'Yes');
        Observer.Expect('Edit.hw_note_unch.wv3', 'Yes|N3x');
        Observer.Expect('Edit.hw_note_unch.wlog3', '-');
        Observer.Expect('Edit.hw_note_unch.s4', 'Yes||3');
        Observer.Expect('Edit.hw_note_unch.log4', 'H.Mod:3;H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.hw_note_unch.look5', '3|R3|N3x');
        Observer.Expect('Edit.hw_note_unch.looklog5', '-');
        Observer.Expect('Edit.hw_note_unch.next', 'Yes:4');
        Observer.Expect('Edit.hw_note_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_note_unch.first', 'Yes:3');
        Observer.Expect('Edit.hw_note_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.hw_note_unch.ids', '3,4,6,0');
        Observer.Expect('Edit.hw_note_unch.closedb', 'Yes|I3');
        Observer.Expect('View.hw_note_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_note_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.hw_note_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.hw_note_unch.w3', 'Yes');
        Observer.Expect('View.hw_note_unch.wv3', 'Yes|N3x');
        Observer.Expect('View.hw_note_unch.wlog3', '-');
        Observer.Expect('View.hw_note_unch.s4', 'Yes||3');
        Observer.Expect('View.hw_note_unch.log4', 'H.Mod:3;H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.hw_note_unch.look5', '3|R3|N3x');
        Observer.Expect('View.hw_note_unch.looklog5', '-');
        Observer.Expect('View.hw_note_unch.next', 'Yes:4');
        Observer.Expect('View.hw_note_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_note_unch.first', 'Yes:3');
        Observer.Expect('View.hw_note_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.hw_note_unch.ids', '3,4,6,0');
        Observer.Expect('View.hw_note_unch.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_cnW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_cnW('Edit', 'hw_name_drop', Observer);
        Run_cnW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_lnW(var P: TestPage "WLP H lnW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_lnW(var P: TestPage "WLP H lnW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_lnW(var P: TestPage "WLP H lnW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_lnW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H lnW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_lnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_lnW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_lnW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_lnW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_note_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_lnW(P, 'NoteCtl', 'N3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_lnW(P, 'NoteCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_lnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_lnW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_lnW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_lnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_lnW_drop()
    begin
        Log.SetRows(0);
        Run_lnW('Edit', 'drop', Observer);
        Run_lnW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_lnW_pw_real()
    begin
        Log.SetRows(0);
        Run_lnW('Edit', 'pw_real', Observer);
        Run_lnW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.w2', 'Yes');
        Observer.Expect('Edit.pw_real.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|I3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.w2', 'Yes');
        Observer.Expect('View.pw_real.wv2', 'Yes|X3');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_lnW_hw_note_drop()
    begin
        Log.SetRows(0);
        Run_lnW('Edit', 'hw_note_drop', Observer);
        Run_lnW('View', 'hw_note_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('Edit.hw_note_drop.wlog2', '-');
        Observer.Expect('Edit.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('Edit.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.hw_note_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_note_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_note_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.w2', 'Yes');
        Observer.Expect('View.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('View.hw_note_drop.wlog2', '-');
        Observer.Expect('View.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('View.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.hw_note_drop.next', 'Yes:4');
        Observer.Expect('View.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_note_drop.first', 'Yes:1');
        Observer.Expect('View.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_note_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_lnW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_lnW('Edit', 'hw_name_drop', Observer);
        Run_lnW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_xnW(var P: TestPage "WLP H xnW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_xnW(var P: TestPage "WLP H xnW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_xnW(var P: TestPage "WLP H xnW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_xnW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H xnW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_xnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_xnW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_xnW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_xnW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_note_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_xnW(P, 'NoteCtl', 'N3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_xnW(P, 'NoteCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_xnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_xnW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_xnW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_xnW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_xnW_drop()
    begin
        Log.SetRows(0);
        Run_xnW('Edit', 'drop', Observer);
        Run_xnW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_xnW_pw_real()
    begin
        Log.SetRows(0);
        Run_xnW('Edit', 'pw_real', Observer);
        Run_xnW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.w2', 'Yes');
        Observer.Expect('Edit.pw_real.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Mod:R3;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|X3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|X3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.w2', 'Yes');
        Observer.Expect('View.pw_real.wv2', 'Yes|X3');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Mod:R3;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|X3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|X3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_xnW_hw_note_drop()
    begin
        Log.SetRows(0);
        Run_xnW('Edit', 'hw_note_drop', Observer);
        Run_xnW('View', 'hw_note_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('Edit.hw_note_drop.wlog2', '-');
        Observer.Expect('Edit.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('Edit.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.hw_note_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_note_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_note_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_note_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.hw_note_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.w2', 'Yes');
        Observer.Expect('View.hw_note_drop.wv2', 'Yes|N3x');
        Observer.Expect('View.hw_note_drop.wlog2', '-');
        Observer.Expect('View.hw_note_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_note_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.look4', '3|R3|N3x');
        Observer.Expect('View.hw_note_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.hw_note_drop.next', 'Yes:4');
        Observer.Expect('View.hw_note_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_note_drop.first', 'Yes:1');
        Observer.Expect('View.hw_note_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_note_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_note_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_xnW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_xnW('Edit', 'hw_name_drop', Observer);
        Run_xnW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', 'F.AGCR:R3X;F.AGCR:R3X;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;F.AGCR:R3X;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', 'F.AGCR:R3X;F.AGCR:R3X;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;F.AGCR:R3X;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_hsW(var P: TestPage "WLP H hsW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_hsW(var P: TestPage "WLP H hsW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_hsW(var P: TestPage "WLP H hsW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_hsW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H hsW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_hsW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_hsW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_hsW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_hsW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_hsW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_hsW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_hsW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_hsW_drop()
    begin
        Log.SetRows(0);
        Run_hsW('Edit', 'drop', Observer);
        Run_hsW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_hsW_pw_real()
    begin
        Log.SetRows(0);
        Run_hsW('Edit', 'pw_real', Observer);
        Run_hsW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.pw_real.w2', 'No');
        Observer.Expect('Edit.pw_real.werr2|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('Edit.pw_real.werr2|code', 'TestPartNotFound');
        Observer.Expect('Edit.pw_real.wv2', 'No|');
        Observer.Expect('Edit.pw_real.verr2|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('Edit.pw_real.verr2|code', 'TestPartNotFound');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|I3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.pw_real.w2', 'No');
        Observer.Expect('View.pw_real.werr2|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('View.pw_real.werr2|code', 'TestPartNotFound');
        Observer.Expect('View.pw_real.wv2', 'No|');
        Observer.Expect('View.pw_real.verr2|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('View.pw_real.verr2|code', 'TestPartNotFound');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_hsW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_hsW('Edit', 'hw_name_drop', Observer);
        Run_hsW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', '-');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', '-');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_heW(var P: TestPage "WLP H heW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_heW(var P: TestPage "WLP H heW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_heW(var P: TestPage "WLP H heW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_heW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H heW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_heW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_heW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_heW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_heW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_heW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_heW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_heW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_heW_drop()
    begin
        Log.SetRows(0);
        Run_heW('Edit', 'drop', Observer);
        Run_heW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_heW_pw_real()
    begin
        Log.SetRows(0);
        Run_heW('Edit', 'pw_real', Observer);
        Run_heW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.w2', 'Yes');
        Observer.Expect('Edit.pw_real.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|I3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.w2', 'Yes');
        Observer.Expect('View.pw_real.wv2', 'Yes|X3');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_heW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_heW('Edit', 'hw_name_drop', Observer);
        Run_heW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



    [TryFunction]
    local procedure TrySet_htW(var P: TestPage "WLP H htW"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    [TryFunction]
    local procedure TryW_htW(var P: TestPage "WLP H htW"; Ctl: Text; Txt: Text)
    begin
        case Ctl of
            'NoteCtl':
                P.NoteCtl.SetValue(Txt);
            'NameCtl':
                P.NameCtl.SetValue(Txt);
            'InfoPart.DescrCtl':
                P.InfoPart.DescrCtl.SetValue(Txt);
        end;
    end;

    [TryFunction]
    local procedure TryV_htW(var P: TestPage "WLP H htW"; Ctl: Text; var Result: Text)
    begin
        case Ctl of
            'NoteCtl':
                Result := P.NoteCtl.Value();
            'NameCtl':
                Result := P.NameCtl.Value();
            'InfoPart.DescrCtl':
                Result := P.InfoPart.DescrCtl.Value();
        end;
    end;

    local procedure Run_htW(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLP H htW";
        Line: Record "WLP Line";
        Info: Record "WLP Info";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_htW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'pw_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_htW(P, 'InfoPart.DescrCtl', 'X3');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_htW(P, 'InfoPart.DescrCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_htW(P, 'DocType', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    Ok := Info.Get('R3');
                    O.Observe(Pfx + 'dbi4', Format(Ok) + '|' + Info.Descr);
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look5', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog5', Log.Take());
                end;
            'hw_name_drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TryW_htW(P, 'NameCtl', 'R3x');
                    O.Observe(Pfx + 'w2', Format(Ok));
                    if not Ok then
                        O.ObserveError(Pfx + 'werr2');
                    Ok := TryV_htW(P, 'NameCtl', Val);
                    O.Observe(Pfx + 'wv2', Format(Ok) + '|' + Val);
                    if not Ok then
                        O.ObserveError(Pfx + 'verr2');
                    O.Observe(Pfx + 'wlog2', Log.Take());
                    Ok := TrySet_htW(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                    P.GoToKey(3);
                    O.Observe(Pfx + 'look4', P.IdCtl.Value() + '|' + P.NameCtl.Value() + '|' + P.NoteCtl.Value());
                    O.Observe(Pfx + 'looklog4', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [Test]
    procedure Cell_htW_drop()
    begin
        Log.SetRows(0);
        Run_htW('Edit', 'drop', Observer);
        Run_htW('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_htW_pw_real()
    begin
        Log.SetRows(0);
        Run_htW('Edit', 'pw_real', Observer);
        Run_htW('View', 'pw_real', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.w2', 'Yes');
        Observer.Expect('Edit.pw_real.wv2', 'Yes|X3');
        Observer.Expect('Edit.pw_real.wlog2', '-');
        Observer.Expect('Edit.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('Edit.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('Edit.pw_real.look5', '3|R3|N3');
        Observer.Expect('Edit.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.pw_real.next', 'Yes:4');
        Observer.Expect('Edit.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.pw_real.first', 'Yes:1');
        Observer.Expect('Edit.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('Edit.pw_real.closedb', 'Yes|I3');
        Observer.Expect('View.pw_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.pw_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.w2', 'Yes');
        Observer.Expect('View.pw_real.wv2', 'Yes|X3');
        Observer.Expect('View.pw_real.wlog2', '-');
        Observer.Expect('View.pw_real.s3', 'Yes|<>1|1');
        Observer.Expect('View.pw_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.dbi4', 'Yes|I3');
        Observer.Expect('View.pw_real.look5', '3|R3|N3');
        Observer.Expect('View.pw_real.looklog5', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.pw_real.next', 'Yes:4');
        Observer.Expect('View.pw_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.pw_real.first', 'Yes:1');
        Observer.Expect('View.pw_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.pw_real.ids', '1,3,4,6,0');
        Observer.Expect('View.pw_real.closedb', 'Yes|I3');
        Observer.Verify();
    end;




    [Test]
    procedure Cell_htW_hw_name_drop()
    begin
        Log.SetRows(0);
        Run_htW('Edit', 'hw_name_drop', Observer);
        Run_htW('View', 'hw_name_drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.w2', 'Yes');
        Observer.Expect('Edit.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('Edit.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('Edit.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('Edit.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('Edit.hw_name_drop.next', 'Yes:4');
        Observer.Expect('Edit.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.hw_name_drop.first', 'Yes:1');
        Observer.Expect('Edit.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.hw_name_drop.closedb', 'Yes|I3');
        Observer.Expect('View.hw_name_drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.hw_name_drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.w2', 'Yes');
        Observer.Expect('View.hw_name_drop.wv2', 'Yes|R3x');
        Observer.Expect('View.hw_name_drop.wlog2', 'F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.s3', 'Yes||1');
        Observer.Expect('View.hw_name_drop.log3', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.look4', '3|R3x|N3');
        Observer.Expect('View.hw_name_drop.looklog4', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3X;');
        Observer.Expect('View.hw_name_drop.next', 'Yes:4');
        Observer.Expect('View.hw_name_drop.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.hw_name_drop.first', 'Yes:1');
        Observer.Expect('View.hw_name_drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.hw_name_drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.hw_name_drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;



}
