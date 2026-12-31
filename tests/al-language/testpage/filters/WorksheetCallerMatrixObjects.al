// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// local object: the test checks what these pages, their events and the callers of the procedures that raise them do to TestPage.Filter.SetFilter
// Fixtures of codeunit "XA R2 WCM Tests" (WorksheetCallerMatrixTests.al): Worksheets over a temporary table whose event has a subscriber.
// Every host differs from the next in one fact: who calls the procedure that raises the event, and whether the page has OnNewRecord.

enum 65316 "XA R2 Kind"
{
    Extensible = false;

    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

table 65315 "XA R2 Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; IsHist; Boolean) { }
        field(3; Kind; Enum "XA R2 Kind") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    // Six rows; rows 3 and 6 have IsHist and Kind Beta. A row that is there stays.
    procedure Seed()
    var
        I: Integer;
    begin
        for I := 1 to 6 do
            if not Rec.Get(I) then begin
                Rec.Init();
                Rec.Id := I;
                Rec.IsHist := I mod 3 = 0;
                if Rec.IsHist then
                    Rec.Kind := Rec.Kind::Beta;
                Rec.Insert(true);
            end;
    end;
}

codeunit 65317 "XA R2 Log"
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

codeunit 65318 "XA R2 Subscribers"
{
    var
        Log: Codeunit "XA R2 Log";

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Run", 'OnRaised', '', false, false)]
    local procedure OnRun()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Test", 'OnRaised', '', false, false)]
    local procedure OnTest()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Test New", 'OnRaised', '', false, false)]
    local procedure OnTestNew()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Page", 'OnRaised', '', false, false)]
    local procedure OnPage()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Page New", 'OnRaised', '', false, false)]
    local procedure OnPageNew()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 None", 'OnRaised', '', false, false)]
    local procedure OnNone()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 None New", 'OnRaised', '', false, false)]
    local procedure OnNoneNew()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Ext", 'OnRaised', '', false, false)]
    local procedure OnExt()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R2 Ext New", 'OnRaised', '', false, false)]
    local procedure OnExtNew()
    begin
        Log.Add('sub');
    end;
}

// The host of the trapped Run cells: the procedures a test calls on the page variable before Run.
page 65320 "XA R2 Run"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(VarCtl; PageVar) { ApplicationArea = All; }
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        PageVar: Text;

    procedure Raise()
    begin
        OnRaised();
    end;

    procedure Noop()
    begin
    end;

    procedure FillRec()
    begin
        Rec.Seed();
    end;

    procedure FilterId()
    begin
        Rec.SetRange(Id, 2, 5);
    end;

    procedure FilterHist()
    begin
        Rec.SetRange(IsHist, true);
    end;

    procedure FilterKind()
    begin
        Rec.SetRange(Kind, Rec.Kind::Beta);
    end;

    procedure SetVar()
    begin
        PageVar := 'set';
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// Raise() is called by a test method only.
page 65321 "XA R2 Test"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// As "XA R2 Test", with OnNewRecord.
page 65322 "XA R2 Test New"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R2 Log";
    begin
        Log.Add('new');
    end;

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// Raise() is called by an action of page "XA R2 Launcher" only.
page 65323 "XA R2 Page"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// As "XA R2 Page", with OnNewRecord.
page 65324 "XA R2 Page New"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R2 Log";
    begin
        Log.Add('new');
    end;

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// Nobody calls Raise().
page 65325 "XA R2 None"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// As "XA R2 None", with OnNewRecord.
page 65326 "XA R2 None New"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R2 Log";
    begin
        Log.Add('new');
    end;

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// Raise() is called by the action that the page extension adds to page "Countries/Regions" only.
page 65327 "XA R2 Ext"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// As "XA R2 Ext", with OnNewRecord.
page 65328 "XA R2 Ext New"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R2 Log";
    begin
        Log.Add('new');
    end;

    procedure Raise()
    begin
        OnRaised();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

// Control: no event, no subscriber.
page 65329 "XA R2 Plain"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// Control with OnNewRecord.
page 65330 "XA R2 Plain New"
{
    PageType = Worksheet;
    SourceTable = "XA R2 Line";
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
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
                    Rec.Seed();
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XA R2 Log";
    begin
        Log.Add('new');
    end;
}

// The other page whose action calls Raise().
page 65331 "XA R2 Launcher"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content) { }
    }

    actions
    {
        area(Processing)
        {
            action(CallPage)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA R2 Page";
                begin
                    Host.Raise();
                    Host.Run();
                end;
            }
            action(CallPageNew)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA R2 Page New";
                begin
                    Host.Raise();
                    Host.Run();
                end;
            }
        }
    }
}

pageextension 65332 "XA R2 Countries" extends "Countries/Regions"
{
    actions
    {
        addlast(Processing)
        {
            action(XAR2CallExt)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA R2 Ext";
                begin
                    Host.Raise();
                    Host.Run();
                end;
            }
            action(XAR2CallExtNew)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA R2 Ext New";
                begin
                    Host.Raise();
                    Host.Run();
                end;
            }
        }
    }
}
