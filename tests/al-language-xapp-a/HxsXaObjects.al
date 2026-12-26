// Objects of tests/al-language/testpage/filters/ExtendedWorksheetEventSiteTests.al (al-runner issue 8230).
namespace AlLanguage.XappA;

enum 99166 "XA HXS Doc"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; "Return Order") { Caption = 'Return Order'; }
}

codeunit 99166 "XA HXS Log"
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

table 99166 "XA HXS Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "XA HXS Doc") { }
        field(3; IsHist; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 99166 "XA HXS Part"
{
    PageType = CardPart;
    SourceTable = "XA HXS Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(DocCtl; Rec.DocType) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('P:' + Format(Rec.Id));
    end;
}

page 99167 "XA HXS Val"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
                field(HistCtl; Rec.IsHist)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        OnOwnEvent(Rec);
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99168 "XA HXS Row"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99169 "XA HXS Curr"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99170 "XA HXS New"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99171 "XA HXS Open"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99172 "XA HXS Act"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    OnOwnEvent(Rec);
                end;
            }
        }
    }

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99173 "XA HXS ProcVal"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
                field(HistCtl; Rec.IsHist)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        RaiseIt();
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    local procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99189 "XA HXS ProcValOpen"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
                field(HistCtl; Rec.IsHist)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        RaiseIt();
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    local procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    trigger OnOpenPage()
    begin
        RaiseIt();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99190 "XA HXS ExtVal"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99192 "XA HXS ExtValOpen"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    trigger OnOpenPage()
    begin
        RaiseIt();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99193 "XA HXS RowOwn"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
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
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;
}

page 99194 "XA HXS CurrOwn"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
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
        Log: Codeunit "XA HXS Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;
}

page 99195 "XA HXS RowExt"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 99196 "XA HXS CurrExt"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 99197 "XA HXS RowNone"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 99150 "XA HXS ValModify"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99151 "XA HXS OpenExt"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99152 "XA HXS ActExt"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure RaiseIt()
    begin
        OnOwnEvent(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnEvent(var Line: Record "XA HXS Line")
    begin
    end;
}

page 99153 "XA HXS RowSub"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 99154 "XA HXS CurrSub"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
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
            part(InfoPart; "XA HXS Part")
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
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
