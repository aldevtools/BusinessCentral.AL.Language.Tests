// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: own objects 86400-86411 (enum WGP Doc, tables WGP Info and WGP Line, pages WGP Part/Host <code>, codeunits WGP Log and WGP Task)
// Probe: fixtures of WorksheetFactBoxAfterFilterTests.al (al-runner issues 8230 and 6924). The host is a Worksheet over a temporary table with InsertAllowed = false
//   and no record trigger. Its FactBox part has SubPageLink = Code = field(Name). Part codes: C CardPart, L ListPart; then the part triggers
//   c OnAfterGetCurrRecord, f OnFindRecord, oaf OnOpenPage + OnAfterGetRecord + OnFindRecord, t OnAfterGetCurrRecord that enqueues a page background task.
// local object: the page shapes (part type and part triggers, no host record trigger) are what the tests check.
// BC versions: 27.5, 28.5, 29.0

enum 86400 "WGP Doc"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; Mock) { Caption = 'Mock Document'; }
    value(3; "Blanket Order") { Caption = 'Blanket Order'; }
}

table 86400 "WGP Info"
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

table 86401 "WGP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "WGP Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    // Six rows: DocType Quote, Order, Mock twice (no Blanket Order), IsHist on rows 3 and 6; one Info row per line, keyed by Name.
    procedure SixRows()
    var
        Info: Record "WGP Info";
        I: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Info.DeleteAll();
        for I := 1 to 6 do begin
            Rec.Init();
            Rec.Id := I;
            Rec.DocType := "WGP Doc".FromInteger((I - 1) mod 3);
            Rec.IsHist := I mod 3 = 0;
            Rec.Name := 'R' + Format(I);
            Rec.Insert();
            Info.Init();
            Info.Code := Rec.Name;
            Info.Descr := 'I' + Format(I);
            Info.Insert();
        end;
    end;
}

page 86400 "WGP Part Cc"
{
    PageType = CardPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Cc';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WGP Log";
    begin
        Log.Add('C:' + Rec.Code);
    end;
}

page 86401 "WGP Part Cf"
{
    PageType = CardPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Cf';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WGP Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        if Found then
            Log.Add('F' + Which + '>' + Rec.Code)
        else
            Log.Add('F' + Which + '>none');
        exit(Found);
    end;
}

page 86402 "WGP Part Coaf"
{
    PageType = CardPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Coaf';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "WGP Log";
    begin
        Log.Add('open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WGP Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        if Found then
            Log.Add('F' + Which + '>' + Rec.Code)
        else
            Log.Add('F' + Which + '>none');
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WGP Log";
    begin
        Log.Add('A:' + Rec.Code);
    end;
}

page 86403 "WGP Part Ct"
{
    PageType = CardPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Ct';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    var
        TaskId: Integer;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WGP Log";
        Params: Dictionary of [Text, Text];
    begin
        Log.Add('C:' + Rec.Code);
        Params.Add('code', Rec.Code);
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"WGP Task", Params, 0, PageBackgroundTaskErrorLevel::Ignore);
        Log.Add('Enq');
    end;

    trigger OnPageBackgroundTaskCompleted(DoneTaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "WGP Log";
        Val: Text;
    begin
        if Results.Get('code', Val) then;
        Log.Add('Done:' + Val);
    end;

    trigger OnPageBackgroundTaskError(ErrTaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "WGP Log";
    begin
        Log.Add('Err:' + ErrorCode);
        IsHandled := true;
    end;
}

page 86404 "WGP Part Lc"
{
    PageType = ListPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Lc';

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

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WGP Log";
    begin
        Log.Add('C:' + Rec.Code);
    end;
}

page 86405 "WGP Part Lf"
{
    PageType = ListPart;
    SourceTable = "WGP Info";
    ApplicationArea = All;
    Caption = 'WGP Part Lf';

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
        Log: Codeunit "WGP Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        if Found then
            Log.Add('F' + Which + '>' + Rec.Code)
        else
            Log.Add('F' + Which + '>none');
        exit(Found);
    end;
}

page 86406 "WGP Host Cc"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Cc';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Cc")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 86407 "WGP Host Cf"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Cf';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Cf")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 86408 "WGP Host Coaf"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Coaf';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Coaf")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 86409 "WGP Host Ct"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Ct';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Ct")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 86410 "WGP Host Lc"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Lc';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Lc")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 86411 "WGP Host Lf"
{
    PageType = Worksheet;
    SourceTable = "WGP Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WGP Host Lf';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WGP Part Lf")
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
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

codeunit 86400 "WGP Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 86401 "WGP Task"
{
    trigger OnRun()
    var
        Params: Dictionary of [Text, Text];
        Res: Dictionary of [Text, Text];
        Val: Text;
    begin
        Params := Page.GetBackgroundParameters();
        if Params.Get('code', Val) then;
        Res.Add('code', Val);
        Page.SetBackgroundTaskResult(Res);
    end;
}
