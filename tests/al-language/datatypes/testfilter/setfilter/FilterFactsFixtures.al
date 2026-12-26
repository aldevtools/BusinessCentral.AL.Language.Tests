// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 85612-85659 (enum FFC Doc, table FFC Line, 21 pages FFC H <code>, codeunit FFC Log
//   and the test codeunit FFC Tests in FilterFactsTests.al)
// Probe: fixtures of FilterFactsTests.al (al-runner issue 6924, runner pull request 10952, review round 2). Page FFC H <code> is named for what
//   it is: type W (Worksheet) or L (List), source T (temporary, filled by the action Fill) or D (database table, filled by the test), then
//   the four host triggers in the order f OnFindRecord, n OnNextRecord, a OnAfterGetRecord, c OnAfterGetCurrRecord (a dash when the page has
//   none), and a final u when OnAfterGetCurrRecord also calls CurrPage.Update(false). Every trigger writes one entry into the log.
// local object: the page shapes (type, source, host triggers) are what the tests check.
// Rows: Id 1..n, DocType by (Id - 1) mod 4: Quote, Order, Mock (caption 'Mock Document'), Blanket Order.
// BC versions: 27.5, 28.5, 29.0

enum 85612 "FFC Doc"
{
    Extensible = true;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; Mock) { Caption = 'Mock Document'; }
    value(3; "Blanket Order") { Caption = 'Blanket Order'; }
}

table 85613 "FFC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "FFC Doc") { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure Fill(Count: Integer)
    var
        I: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for I := 1 to Count do begin
            Rec.Init();
            Rec.Id := I;
            Rec.DocType := "FFC Doc".FromInteger((I - 1) mod 4);
            Rec.Name := 'R' + Format(I);
            Rec.Insert();
        end;
    end;
}

page 85616 "FFC H WT----"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WT----';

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
                    Log: Codeunit "FFC Log";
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

page 85617 "FFC H WTf---"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTf---';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85618 "FFC H WTfnac"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTfnac';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 85619 "FFC H WD----"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WD----';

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
    }
}

page 85620 "FFC H WDf---"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WDf---';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85621 "FFC H WDfnac"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WDfnac';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 85622 "FFC H LT----"
{
    PageType = List;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H LT----';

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
                    Log: Codeunit "FFC Log";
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

page 85623 "FFC H LTf---"
{
    PageType = List;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H LTf---';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85624 "FFC H LD----"
{
    PageType = List;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H LD----';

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
    }
}

page 85625 "FFC H LDf---"
{
    PageType = List;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H LDf---';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;
}

page 85626 "FFC H WTfn--"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTfn--';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85627 "FFC H WTfna-"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTfna-';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;
}

page 85628 "FFC H WTfn-c"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTfn-c';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 85629 "FFC H WDfn--"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WDfn--';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85630 "FFC H WDfna-"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WDfna-';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;
}

page 85631 "FFC H WDfn-c"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WDfn-c';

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
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 85632 "FFC H WD-n--"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WD-n--';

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
    }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85633 "FFC H WT-n--"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WT-n--';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 85634 "FFC H WTfnacu"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WTfnacu';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "FFC Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
        if Log.UpdateNow() then begin
            if Log.UpdMode() = 2 then begin
                Rec.Name := 'U' + Format(Rec.Id);
                Rec.Modify();
            end;
            Log.Add('U' + Format(Rec.Id));
            CurrPage.Update(false);
        end;
    end;
}

page 85635 "FFC H WT--acu"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WT--acu';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('A' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
        if Log.UpdateNow() then begin
            if Log.UpdMode() = 2 then begin
                Rec.Name := 'U' + Format(Rec.Id);
                Rec.Modify();
            end;
            Log.Add('U' + Format(Rec.Id));
            CurrPage.Update(false);
        end;
    end;
}

page 85636 "FFC H WT---cu"
{
    PageType = Worksheet;
    SourceTable = "FFC Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'FFC H WT---cu';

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
                    Log: Codeunit "FFC Log";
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
        Log: Codeunit "FFC Log";
    begin
        Log.Add('C' + Format(Rec.Id));
        if Log.UpdateNow() then begin
            if Log.UpdMode() = 2 then begin
                Rec.Name := 'U' + Format(Rec.Id);
                Rec.Modify();
            end;
            Log.Add('U' + Format(Rec.Id));
            CurrPage.Update(false);
        end;
    end;
}

codeunit 85614 "FFC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        Names: List of [Text];
        Values: List of [Text];
        UMode: Integer;
        UBudget: Integer;
        ArmMode: Integer;
        ArmBudget: Integer;
        PScnText: Text;
        PPfxText: Text;
        PTxtText: Text;
        PStartNo: Integer;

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
        exit(Result);
    end;

    procedure Reset()
    begin
        Entries := '';
        RowCount := 6;
        Clear(Names);
        Clear(Values);
        UMode := 0;
        UBudget := 0;
        ArmMode := 0;
        ArmBudget := 0;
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

    procedure Put(ObservedName: Text; ObservedValue: Text)
    begin
        Names.Add(ObservedName);
        Values.Add(ObservedValue);
    end;

    procedure Flush(var O: Codeunit "Probe Observer")
    var
        I: Integer;
    begin
        for I := 1 to Names.Count() do
            O.Observe(Names.Get(I), Values.Get(I));
        Clear(Names);
        Clear(Values);
    end;

    procedure SetUpd(Mode: Integer; Budget: Integer)
    begin
        ArmMode := Mode;
        ArmBudget := Budget;
        UMode := 0;
        UBudget := 0;
    end;

    procedure Arm()
    begin
        UMode := ArmMode;
        UBudget := ArmBudget;
    end;

    procedure UpdateNow(): Boolean
    begin
        if UBudget <= 0 then
            exit(false);
        UBudget -= 1;
        exit(true);
    end;

    procedure UpdMode(): Integer
    begin
        exit(UMode);
    end;

    procedure SetPending(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    begin
        PScnText := Scn;
        PPfxText := Pfx;
        PTxtText := Txt;
        PStartNo := Start;
    end;

    procedure PScn(): Text
    begin
        exit(PScnText);
    end;

    procedure PPfx(): Text
    begin
        exit(PPfxText);
    end;

    procedure PTxt(): Text
    begin
        exit(PTxtText);
    end;

    procedure PStart(): Integer
    begin
        exit(PStartNo);
    end;
}
