// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// local object: the test checks what these pages, their events and the callers of the procedures that raise them do to TestPage.Filter.SetFilter
// Fixtures of the WFC cells (al-runner issue 6924): Worksheets over a temporary table. The page extensions and the event subscribers are in
// cross-app fixture B (WfcXbExtensions.al), the tests are in the main app: tests/al-language/testpage/filters/ExtendedWorksheetEventCallerFilterTests.al.

codeunit 54103 "XA WFC Log"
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

table 54079 "XA WFC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; IsHist; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// No extension, no subscriber (control)
page 54102 "XA WFC Plain"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// The page raises its event in a public procedure of the page; nobody calls the procedure
page 54103 "XA WFC Own None"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure ClearFilters()
    begin
        OnClearFilters(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnClearFilters(var Line: Record "XA WFC Line")
    begin
    end;
}

// The page raises its event in a public procedure of the page; only a test calls the procedure
page 54104 "XA WFC Own Test"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure ClearFilters()
    begin
        OnClearFilters(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnClearFilters(var Line: Record "XA WFC Line")
    begin
    end;
}

// The page raises its event in a public procedure of the page; only an action of another page calls the procedure
page 54105 "XA WFC Own Page"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure ClearFilters()
    begin
        OnClearFilters(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnClearFilters(var Line: Record "XA WFC Line")
    begin
    end;
}

// A page extension raises its event in a public procedure of the extension; nobody calls the procedure
page 54106 "XA WFC Ext None"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// A page extension raises its event in a public procedure of the extension; only a test calls the procedure
page 54107 "XA WFC Ext Test"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// A page extension raises its event in a public procedure of the extension; only an action that an extension adds to another page calls the procedure
page 54108 "XA WFC Ext Page"
{
    PageType = Worksheet;
    SourceTable = "XA WFC Line";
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
                    I: Integer;
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert(true);
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

// The other page: its action calls the procedure of "XA WFC Own Page" and opens that page
page 54109 "XA WFC Launcher"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    actions
    {
        area(Processing)
        {
            action(OpenOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA WFC Own Page";
                begin
                    Host.ClearFilters();
                    Host.Run();
                end;
            }
        }
    }
}
