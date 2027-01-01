// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects (enum WLT Doc, table WLT Line, pages WLT H, WLT Log, WLT Tests)
// Probe: from al-runner issue 8230 (a search page whose test filters a Boolean or Enum field with a text that starts with '='). The file measures the order of the host triggers after a dropped "=" text on a Worksheet (temporary and database table) and a temporary List with OnFindRecord alone, with OnNextRecord, with neither, each of them with OnAfterGetRecord, with OnAfterGetCurrRecord, with both and with neither (page names: source W/D/L, find f-, next -n, row triggers a- -c). All 16 trigger sets run on the temporary Worksheet, four each on the database Worksheet and the temporary List. 6 rows and 3 rows; the cursor goes to the last of 3 rows first, or to row 3 of 6.
// local object: the page shapes and the enums are what the tests check.
// What BC did: see the assertions (measured on a local BC sandbox; every assertion passed on each version below).
// BC versions: 27.5, 28.5, 29.0

enum 85107 "WLT Doc"
{
    Extensible = true;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; Mock) { Caption = 'Mock Document'; }
    value(3; "Blanket Order") { Caption = 'Blanket Order'; }
}

table 85108 "WLT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "WLT Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
        field(5; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "WLT Doc"; NewHist: Boolean)
    var
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.DocType := NewType;
        Rec.IsHist := NewHist;
        Rec.Name := 'R' + Format(NewId);
        Rec.Note := 'N' + Format(NewId);
        Rec.Insert();
    end;

    procedure Fill(Count: Integer)
    var
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddRow(1, "WLT Doc"::Quote, false);
        AddRow(2, "WLT Doc"::"Order", false);
        AddRow(3, "WLT Doc"::Mock, true);
        if Count < 4 then
            exit;
        AddRow(4, "WLT Doc"::Quote, true);
        AddRow(5, "WLT Doc"::"Order", false);
        AddRow(6, "WLT Doc"::"Blanket Order", true);
    end;
}

page 85109 "WLT H W----"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W----';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 85205 "WLT H W--a-"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W--a-';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;
}

page 85111 "WLT H W---c"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W---c';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85112 "WLT H W--ac"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W--ac';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85113 "WLT H Wf---"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wf---';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85114 "WLT H Wf-a-"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wf-a-';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;
}

page 85115 "WLT H Wf--c"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wf--c';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85116 "WLT H Wf-ac"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wf-ac';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85117 "WLT H W-n--"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W-n--';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85118 "WLT H W-na-"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W-na-';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;
}

page 85119 "WLT H W-n-c"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W-n-c';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85139 "WLT H W-nac"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H W-nac';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85181 "WLT H Wfn--"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wfn--';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85182 "WLT H Wfna-"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wfna-';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;
}

page 85201 "WLT H Wfn-c"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wfn-c';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85202 "WLT H Wfnac"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Wfnac';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85203 "WLT H Df---"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Df---';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85204 "WLT H Df--c"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Df--c';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85148 "WLT H Dfn--"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Dfn--';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85151 "WLT H Dfnac"
{
    PageType = Worksheet;
    SourceTable = "WLT Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Dfnac';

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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85206 "WLT H L----"
{
    PageType = List;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H L----';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 85155 "WLT H L--ac"
{
    PageType = List;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H L--ac';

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
                    Log: Codeunit "WLT Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85156 "WLT H Lfn--"
{
    PageType = List;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Lfn--';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85159 "WLT H Lfnac"
{
    PageType = List;
    SourceTable = "WLT Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLT H Lfnac';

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
                    Log: Codeunit "WLT Log";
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
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLT Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLT Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

codeunit 85160 "WLT Log"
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

codeunit 85161 "WLT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLT Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "WLT Line";
    begin
        Line.DeleteAll();
        Log.Take();
        ClearLastError();
    end;
    [TryFunction]
    local procedure TrySet_W____(var P: TestPage "WLT H W----"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W____(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W----";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W____(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W_____drop()
    begin
        Log.SetRows(0);
        Run_W____('Edit', 'drop', Observer);
        Run_W____('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', '-');
        Observer.Expect('Edit.drop.fill', '-');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', '-');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', '-');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', '-');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W__a_(var P: TestPage "WLT H W--a-"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W__a_(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W--a-";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W__a_(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W__a__drop()
    begin
        Log.SetRows(0);
        Run_W__a_('Edit', 'drop', Observer);
        Run_W__a_('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', '-');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W___c(var P: TestPage "WLT H W---c"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W___c(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W---c";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W___c(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W___c_drop()
    begin
        Log.SetRows(0);
        Run_W___c('Edit', 'drop', Observer);
        Run_W___c('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W__ac(var P: TestPage "WLT H W--ac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W__ac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W--ac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W__ac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W__ac_drop()
    begin
        Log.SetRows(0);
        Run_W__ac('Edit', 'drop', Observer);
        Run_W__ac('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wf___(var P: TestPage "WLT H Wf---"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wf___(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wf---";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wf___(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wf____drop()
    begin
        Log.SetRows(0);
        Run_Wf___('Edit', 'drop', Observer);
        Run_Wf___('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.Find:=>;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.Find:=>;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wf_a_(var P: TestPage "WLT H Wf-a-"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wf_a_(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wf-a-";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wf_a_(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wf_a__drop()
    begin
        Log.SetRows(0);
        Run_Wf_a_('Edit', 'drop', Observer);
        Run_Wf_a_('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wf__c(var P: TestPage "WLT H Wf--c"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wf__c(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wf--c";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wf__c(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wf__c_drop()
    begin
        Log.SetRows(0);
        Run_Wf__c('Edit', 'drop', Observer);
        Run_Wf__c('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.Find:=>;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.Find:=>;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wf_ac(var P: TestPage "WLT H Wf-ac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wf_ac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wf-ac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wf_ac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wf_ac_drop()
    begin
        Log.SetRows(0);
        Run_Wf_ac('Edit', 'drop', Observer);
        Run_Wf_ac('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W_n__(var P: TestPage "WLT H W-n--"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W_n__(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W-n--";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W_n__(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W_n___drop()
    begin
        Log.SetRows(0);
        Run_W_n__('Edit', 'drop', Observer);
        Run_W_n__('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', '-');
        Observer.Expect('Edit.drop.fill', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W_na_(var P: TestPage "WLT H W-na-"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W_na_(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W-na-";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W_na_(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W_na__drop()
    begin
        Log.SetRows(0);
        Run_W_na_('Edit', 'drop', Observer);
        Run_W_na_('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', '-');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W_n_c(var P: TestPage "WLT H W-n-c"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W_n_c(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W-n-c";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W_n_c(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W_n_c_drop()
    begin
        Log.SetRows(0);
        Run_W_n_c('Edit', 'drop', Observer);
        Run_W_n_c('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_W_nac(var P: TestPage "WLT H W-nac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_W_nac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H W-nac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_W_nac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_W_nac_drop()
    begin
        Log.SetRows(0);
        Run_W_nac('Edit', 'drop', Observer);
        Run_W_nac('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wfn__(var P: TestPage "WLT H Wfn--"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wfn__(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wfn--";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wfn__(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_r3':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfn__(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch_r3':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfn__(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_Wfn__(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wfn___drop()
    begin
        Log.SetRows(0);
        Run_Wfn__('Edit', 'drop', Observer);
        Run_Wfn__('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfn___drop_r3()
    begin
        Log.SetRows(3);
        Run_Wfn__('Edit', 'drop_r3', Observer);
        Run_Wfn__('View', 'drop_r3', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_r3.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop_r3.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop_r3.s2', 'Yes||1');
        Observer.Expect('Edit.drop_r3.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.drop_r3.next', 'Yes:2');
        Observer.Expect('Edit.drop_r3.nextlog', '-');
        Observer.Expect('Edit.drop_r3.first', 'Yes:1');
        Observer.Expect('Edit.drop_r3.firstlog', '-');
        Observer.Expect('Edit.drop_r3.ids', '1,2,3,0');
        Observer.Expect('View.drop_r3.open', 'H.Find:=><;');
        Observer.Expect('View.drop_r3.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop_r3.s2', 'Yes||1');
        Observer.Expect('View.drop_r3.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.drop_r3.next', 'Yes:2');
        Observer.Expect('View.drop_r3.nextlog', '-');
        Observer.Expect('View.drop_r3.first', 'Yes:1');
        Observer.Expect('View.drop_r3.firstlog', '-');
        Observer.Expect('View.drop_r3.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfn___drop_unch_r3()
    begin
        Log.SetRows(3);
        Run_Wfn__('Edit', 'drop_unch_r3', Observer);
        Run_Wfn__('View', 'drop_unch_r3', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch_r3.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop_unch_r3.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop_unch_r3.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch_r3.log2', 'H.Find:-;H.Next:1>0;');
        Observer.Expect('Edit.drop_unch_r3.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch_r3.log3', 'H.Find:-;H.Next:1>0;');
        Observer.Expect('Edit.drop_unch_r3.next', 'Yes:0');
        Observer.Expect('Edit.drop_unch_r3.nextlog', '-');
        Observer.Expect('Edit.drop_unch_r3.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch_r3.firstlog', '-');
        Observer.Expect('Edit.drop_unch_r3.ids', '3,0');
        Observer.Expect('View.drop_unch_r3.open', 'H.Find:=><;');
        Observer.Expect('View.drop_unch_r3.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop_unch_r3.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch_r3.log2', 'H.Find:-;H.Next:1>0;');
        Observer.Expect('View.drop_unch_r3.s3', 'Yes||3');
        Observer.Expect('View.drop_unch_r3.log3', 'H.Find:-;H.Next:1>0;');
        Observer.Expect('View.drop_unch_r3.next', 'Yes:0');
        Observer.Expect('View.drop_unch_r3.nextlog', '-');
        Observer.Expect('View.drop_unch_r3.first', 'Yes:3');
        Observer.Expect('View.drop_unch_r3.firstlog', '-');
        Observer.Expect('View.drop_unch_r3.ids', '3,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wfna_(var P: TestPage "WLT H Wfna-"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wfna_(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wfna-";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wfna_(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wfna__drop()
    begin
        Log.SetRows(0);
        Run_Wfna_('Edit', 'drop', Observer);
        Run_Wfna_('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wfn_c(var P: TestPage "WLT H Wfn-c"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wfn_c(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wfn-c";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wfn_c(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Wfn_c_drop()
    begin
        Log.SetRows(0);
        Run_Wfn_c('Edit', 'drop', Observer);
        Run_Wfn_c('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Wfnac(var P: TestPage "WLT H Wfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wfnac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Wfnac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Wfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfnac(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_Wfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
            'drop_r3':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch_r3':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfnac(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_Wfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
            'empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Wfnac(P, 'DocType', '');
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
    end;

    [Test]
    procedure Cell_Wfnac_nocall()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'nocall', Observer);
        Run_Wfnac('View', 'nocall', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.nocall.next', 'Yes:4');
        Observer.Expect('Edit.nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.nocall.first', 'Yes:1');
        Observer.Expect('Edit.nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.nocall.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.nocall.next', 'Yes:4');
        Observer.Expect('View.nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.nocall.first', 'Yes:1');
        Observer.Expect('View.nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfnac_drop()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'drop', Observer);
        Run_Wfnac('View', 'drop', Observer);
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
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfnac_drop_unch()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'drop_unch', Observer);
        Run_Wfnac('View', 'drop_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.next', 'Yes:4');
        Observer.Expect('Edit.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.drop_unch.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.ids', '3,4,6,0');
        Observer.Expect('View.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.s3', 'Yes||3');
        Observer.Expect('View.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.next', 'Yes:4');
        Observer.Expect('View.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.drop_unch.first', 'Yes:3');
        Observer.Expect('View.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.ids', '3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfnac_drop_r3()
    begin
        Log.SetRows(3);
        Run_Wfnac('Edit', 'drop_r3', Observer);
        Run_Wfnac('View', 'drop_r3', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_r3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop_r3.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.s2', 'Yes||1');
        Observer.Expect('Edit.drop_r3.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.next', 'Yes:2');
        Observer.Expect('Edit.drop_r3.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop_r3.first', 'Yes:1');
        Observer.Expect('Edit.drop_r3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.ids', '1,2,3,0');
        Observer.Expect('View.drop_r3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop_r3.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.s2', 'Yes||1');
        Observer.Expect('View.drop_r3.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.next', 'Yes:2');
        Observer.Expect('View.drop_r3.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop_r3.first', 'Yes:1');
        Observer.Expect('View.drop_r3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfnac_drop_unch_r3()
    begin
        Log.SetRows(3);
        Run_Wfnac('Edit', 'drop_unch_r3', Observer);
        Run_Wfnac('View', 'drop_unch_r3', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch_r3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop_unch_r3.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_unch_r3.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch_r3.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch_r3.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch_r3.log3', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch_r3.next', 'Yes:0');
        Observer.Expect('Edit.drop_unch_r3.nextlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop_unch_r3.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch_r3.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch_r3.ids', '3,0');
        Observer.Expect('View.drop_unch_r3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop_unch_r3.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_unch_r3.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch_r3.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch_r3.s3', 'Yes||3');
        Observer.Expect('View.drop_unch_r3.log3', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch_r3.next', 'Yes:0');
        Observer.Expect('View.drop_unch_r3.nextlog', 'H.AGCR:0;');
        Observer.Expect('View.drop_unch_r3.first', 'Yes:3');
        Observer.Expect('View.drop_unch_r3.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch_r3.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Wfnac_empty()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'empty', Observer);
        Run_Wfnac('View', 'empty', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.empty.s2', 'Yes||1');
        Observer.Expect('Edit.empty.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.empty.next', 'Yes:2');
        Observer.Expect('Edit.empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.empty.first', 'Yes:1');
        Observer.Expect('Edit.empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.empty.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.empty.s2', 'Yes||1');
        Observer.Expect('View.empty.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.empty.next', 'Yes:2');
        Observer.Expect('View.empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.empty.first', 'Yes:1');
        Observer.Expect('View.empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Df___(var P: TestPage "WLT H Df---"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Df___(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Df---";
        Line: Record "WLT Line";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Line.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Df___(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Df____drop()
    begin
        Log.SetRows(0);
        Run_Df___('Edit', 'drop', Observer);
        Run_Df___('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Df__c(var P: TestPage "WLT H Df--c"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Df__c(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Df--c";
        Line: Record "WLT Line";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Line.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Df__c(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Df__c_drop()
    begin
        Log.SetRows(0);
        Run_Df__c('Edit', 'drop', Observer);
        Run_Df__c('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.Find:=;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.Find:=;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Dfn__(var P: TestPage "WLT H Dfn--"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Dfn__(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Dfn--";
        Line: Record "WLT Line";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Line.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Dfn__(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Dfn___drop()
    begin
        Log.SetRows(0);
        Run_Dfn__('Edit', 'drop', Observer);
        Run_Dfn__('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Dfnac(var P: TestPage "WLT H Dfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Dfnac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Dfnac";
        Line: Record "WLT Line";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Line.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        case Cell of
            'drop':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Dfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Dfnac(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_Dfnac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Dfnac_drop()
    begin
        Log.SetRows(0);
        Run_Dfnac('Edit', 'drop', Observer);
        Run_Dfnac('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Dfnac_drop_unch()
    begin
        Log.SetRows(0);
        Run_Dfnac('Edit', 'drop_unch', Observer);
        Run_Dfnac('View', 'drop_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.next', 'Yes:4');
        Observer.Expect('Edit.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.drop_unch.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.ids', '3,4,6,0');
        Observer.Expect('View.drop_unch.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.s3', 'Yes||3');
        Observer.Expect('View.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.next', 'Yes:4');
        Observer.Expect('View.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.drop_unch.first', 'Yes:3');
        Observer.Expect('View.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.ids', '3,4,6,0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_L____(var P: TestPage "WLT H L----"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_L____(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H L----";
        Line: Record "WLT Line";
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
                    Ok := TrySet_L____(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_L_____drop()
    begin
        Log.SetRows(0);
        Run_L____('Edit', 'drop', Observer);
        Run_L____('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', '-');
        Observer.Expect('Edit.drop.fill', '-');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', '-');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', '-');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', '-');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_L__ac(var P: TestPage "WLT H L--ac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_L__ac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H L--ac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_L__ac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_L__ac_drop()
    begin
        Log.SetRows(0);
        Run_L__ac('Edit', 'drop', Observer);
        Run_L__ac('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', '-');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Lfn__(var P: TestPage "WLT H Lfn--"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Lfn__(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Lfn--";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Lfn__(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Lfn___drop()
    begin
        Log.SetRows(0);
        Run_Lfn__('Edit', 'drop', Observer);
        Run_Lfn__('View', 'drop', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;');
        Observer.Expect('Edit.drop.fill', 'H.Find:=>;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', '-');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', '-');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.Find:=><;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;H.Next:-1>0;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', '-');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_Lfnac(var P: TestPage "WLT H Lfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Lfnac(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLT H Lfnac";
        Line: Record "WLT Line";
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
                    Ok := TrySet_Lfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'drop_unch':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Lfnac(P, 'IsHist', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySet_Lfnac(P, 'DocType', '=Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
            'drop_r3':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_Lfnac(P, 'DocType', '=Order');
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
    end;

    [Test]
    procedure Cell_Lfnac_drop()
    begin
        Log.SetRows(0);
        Run_Lfnac('Edit', 'drop', Observer);
        Run_Lfnac('View', 'drop', Observer);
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
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Lfnac_drop_unch()
    begin
        Log.SetRows(0);
        Run_Lfnac('Edit', 'drop_unch', Observer);
        Run_Lfnac('View', 'drop_unch', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_unch.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop_unch.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('Edit.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.s3', 'Yes||3');
        Observer.Expect('Edit.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.next', 'Yes:4');
        Observer.Expect('Edit.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.drop_unch.first', 'Yes:3');
        Observer.Expect('Edit.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.drop_unch.ids', '3,4,6,0');
        Observer.Expect('View.drop_unch.open', 'H.Find:=><;');
        Observer.Expect('View.drop_unch.fill', 'H.AGR:1;H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_unch.s2', 'Yes|Yes|3');
        Observer.Expect('View.drop_unch.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.s3', 'Yes||3');
        Observer.Expect('View.drop_unch.log3', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.next', 'Yes:4');
        Observer.Expect('View.drop_unch.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.drop_unch.first', 'Yes:3');
        Observer.Expect('View.drop_unch.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.drop_unch.ids', '3,4,6');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_Lfnac_drop_r3()
    begin
        Log.SetRows(3);
        Run_Lfnac('Edit', 'drop_r3', Observer);
        Run_Lfnac('View', 'drop_r3', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop_r3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop_r3.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.s2', 'Yes||1');
        Observer.Expect('Edit.drop_r3.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.next', 'Yes:2');
        Observer.Expect('Edit.drop_r3.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop_r3.first', 'Yes:1');
        Observer.Expect('Edit.drop_r3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop_r3.ids', '1,2,3,0');
        Observer.Expect('View.drop_r3.open', 'H.Find:=><;');
        Observer.Expect('View.drop_r3.fill', 'H.AGR:1;H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.s2', 'Yes||1');
        Observer.Expect('View.drop_r3.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.next', 'Yes:2');
        Observer.Expect('View.drop_r3.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop_r3.first', 'Yes:1');
        Observer.Expect('View.drop_r3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop_r3.ids', '1,2,3');
        Observer.Verify();
    end;
}
