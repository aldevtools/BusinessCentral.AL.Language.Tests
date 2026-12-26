// Objects of tests/al-language/testpage/filters/ExtendedWorksheetStayFilterTests.al (al-runner issue 8230).
namespace AlLanguage.XappA;

enum 99160 "XA HXH Doc"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; "Order") { Caption = 'Order'; }
    value(2; "Return Order") { Caption = 'Return Order'; }
}

codeunit 99160 "XA HXH Log"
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

table 99160 "XA HXH Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "XA HXH Doc") { }
        field(3; IsHist; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 99160 "XA HXH Host NoParam"
{
    PageType = Worksheet;
    SourceTable = "XA HXH Line";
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
                    OnBeforeFill(Rec);
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXH Doc".FromInteger(I mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OnBeforeOpen(Rec);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnBeforeOpen(var Line: Record "XA HXH Line")
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnBeforeFill(var Line: Record "XA HXH Line")
    begin
    end;
}

page 99161 "XA HXH Host Param"
{
    PageType = Worksheet;
    SourceTable = "XA HXH Line";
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
                    OnBeforeFill(Rec);
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXH Doc".FromInteger(I mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        OnBeforeOpen(Rec);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnBeforeOpen(var Line: Record "XA HXH Line")
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnBeforeFill(var Line: Record "XA HXH Line")
    begin
    end;
}

page 99162 "XA HXH Part Quiet"
{
    PageType = CardPart;
    SourceTable = "XA HXH Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 99163 "XA HXH Part Read"
{
    PageType = CardPart;
    SourceTable = "XA HXH Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('P:' + Format(Rec.Id));
    end;
}

page 99164 "XA HXH Host Quiet"
{
    PageType = Worksheet;
    SourceTable = "XA HXH Line";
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
            part(InfoPart; "XA HXH Part Quiet")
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
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXH Doc".FromInteger(I mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 99165 "XA HXH Host InsertSet"
{
    PageType = Worksheet;
    SourceTable = "XA HXH Line";
    SourceTableTemporary = true;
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
            part(InfoPart; "XA HXH Part Read")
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
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXH Doc".FromInteger(I mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

codeunit 99161 "XA HXH Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XA HXH Host NoParam", 'OnBeforeOpen', '', false, false)]
    local procedure NoParamOnBeforeOpen(var Line: Record "XA HXH Line")
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('EvOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXH Host NoParam", 'OnBeforeFill', '', false, false)]
    local procedure NoParamOnBeforeFill(var Line: Record "XA HXH Line")
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('EvFill');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXH Host Param", 'OnBeforeOpen', '', false, false)]
    local procedure ParamOnBeforeOpen(var Sender: Page "XA HXH Host Param"; var Line: Record "XA HXH Line")
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('EvOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA HXH Host Param", 'OnBeforeFill', '', false, false)]
    local procedure ParamOnBeforeFill(var Sender: Page "XA HXH Host Param"; var Line: Record "XA HXH Line")
    var
        Log: Codeunit "XA HXH Log";
    begin
        Log.Add('EvFill');
    end;
}
