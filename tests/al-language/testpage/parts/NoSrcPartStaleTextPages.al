// Pages and codeunits of NoSrcPartStaleText.al (al-runner issue 11165).

// local object: a part without a SourceTable that shows globals a procedure sets without CurrPage.Update is the shape under test.
page 64181 "TP NSS Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
            field(NumText; Number)
            {
                ApplicationArea = All;
                Caption = 'Number';
            }
            field(FlagText; Flag)
            {
                ApplicationArea = All;
                Caption = 'Flag';
            }
            field(AmtText; Amount)
            {
                ApplicationArea = All;
                Caption = 'Amount';
            }
        }
    }

    procedure SetQuiet(SourceRow: Record "ALT Universal")
    begin
        SetValues(SourceRow);
        Log.Add('MsgSet');
    end;

    local procedure SetValues(SourceRow: Record "ALT Universal")
    begin
        MessageText := SourceRow."Text Field";
        Number := SourceRow."Entry No.";
        Flag := SourceRow."Entry No." mod 2 = 0;
        Amount := SourceRow."Entry No." * 1.5;
    end;

    var
        Log: Codeunit "TP NSS Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: the same part as a ListPart, its fields outside any repeater.
page 64182 "TP NSS ListPart"
{
    PageType = ListPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
            field(NumText; Number)
            {
                ApplicationArea = All;
                Caption = 'Number';
            }
            field(FlagText; Flag)
            {
                ApplicationArea = All;
                Caption = 'Flag';
            }
            field(AmtText; Amount)
            {
                ApplicationArea = All;
                Caption = 'Amount';
            }
        }
    }

    procedure SetQuiet(SourceRow: Record "ALT Universal")
    begin
        SetValues(SourceRow);
        Log.Add('LineSet');
    end;

    local procedure SetValues(SourceRow: Record "ALT Universal")
    begin
        MessageText := SourceRow."Text Field";
        Number := SourceRow."Entry No.";
        Flag := SourceRow."Entry No." mod 2 = 0;
        Amount := SourceRow."Entry No." * 1.5;
    end;

    var
        Log: Codeunit "TP NSS Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: a sibling part that can ask for its own CurrPage.Update.
page 64188 "TP NSS Other Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText)
            {
                ApplicationArea = All;
                Caption = 'Message Text';
            }
            field(NumText; Number)
            {
                ApplicationArea = All;
                Caption = 'Number';
            }
            field(FlagText; Flag)
            {
                ApplicationArea = All;
                Caption = 'Flag';
            }
            field(AmtText; Amount)
            {
                ApplicationArea = All;
                Caption = 'Amount';
            }
        }
    }

    procedure SetQuiet(SourceRow: Record "ALT Universal")
    begin
        SetValues(SourceRow);
        Log.Add('OtherSet');
    end;

    procedure SetUpdated(SourceRow: Record "ALT Universal")
    begin
        SetValues(SourceRow);
        Log.Add('OtherSet');
        CurrPage.Update(false);
        Log.Add('OtherUpdated');
    end;

    local procedure SetValues(SourceRow: Record "ALT Universal")
    begin
        MessageText := SourceRow."Text Field";
        Number := SourceRow."Entry No.";
        Flag := SourceRow."Entry No." mod 2 = 0;
        Amount := SourceRow."Entry No." * 1.5;
    end;

    var
        Log: Codeunit "TP NSS Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: a Document host over a table whose row triggers hand the row to its parts.
page 64183 "TP NSS Doc"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(Note; Rec."Description Field")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(MsgPart; "TP NSS Part")
            {
                ApplicationArea = All;
            }
            part(OtherPart; "TP NSS Other Part")
            {
                ApplicationArea = All;
            }
            part(LinePart; "TP NSS ListPart")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        case Mode.CallKind() of
            3:
                begin
                    CurrPage.MsgPart.Page.SetQuiet(Rec);
                    CurrPage.OtherPart.Page.SetQuiet(Rec);
                    CurrPage.LinePart.Page.SetQuiet(Rec);
                end;
            5:
                begin
                    CurrPage.MsgPart.Page.SetQuiet(Rec);
                    CurrPage.OtherPart.Page.SetUpdated(Rec);
                    CurrPage.LinePart.Page.SetQuiet(Rec);
                end;
            6:
                begin
                    CurrPage.MsgPart.Page.SetQuiet(Rec);
                    if UpdatedFor <> Rec."Entry No." then begin
                        UpdatedFor := Rec."Entry No.";
                        Log.Add('HostUpdate');
                        CurrPage.Update(false);
                        Log.Add('HostUpdated');
                    end;
                end;
        end;
    end;

    var
        Log: Codeunit "TP NSS Log";
        Mode: Codeunit "TP NSS Mode";
        UpdatedFor: Integer;
}

// local object: a Card host over a table whose row triggers hand the row to its parts.
page 64184 "TP NSS Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(Note; Rec."Description Field")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(MsgPart; "TP NSS Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        CurrPage.MsgPart.Page.SetQuiet(Rec);
    end;

    var
        Log: Codeunit "TP NSS Log";
        Mode: Codeunit "TP NSS Mode";
}

// local object: a List host over a table whose row triggers hand the row to its parts.
page 64185 "TP NSS List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(Note; Rec."Description Field")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(MsgPart; "TP NSS Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        CurrPage.MsgPart.Page.SetQuiet(Rec);
    end;

    var
        Log: Codeunit "TP NSS Log";
        Mode: Codeunit "TP NSS Mode";
}

// local object: a ListPlus host over a table whose row triggers hand the row to its parts.
page 64186 "TP NSS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(Note; Rec."Description Field")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(MsgPart; "TP NSS Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        CurrPage.MsgPart.Page.SetQuiet(Rec);
    end;

    var
        Log: Codeunit "TP NSS Log";
        Mode: Codeunit "TP NSS Mode";
}

// local object: a Worksheet host over a table whose row triggers hand the row to its parts.
page 64187 "TP NSS Worksheet"
{
    PageType = Worksheet;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(Note; Rec."Description Field")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(MsgPart; "TP NSS Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
        Fire(2);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HostAGCR');
        Fire(3);
    end;

    local procedure Fire(Site: Integer)
    begin
        if not Mode.Wants(Site) then
            exit;
        CurrPage.MsgPart.Page.SetQuiet(Rec);
    end;

    var
        Log: Codeunit "TP NSS Log";
        Mode: Codeunit "TP NSS Mode";
}

// local object: the trigger order each step observes; a log of this codeunit's own, so no SingleInstance state is shared.
codeunit 64189 "TP NSS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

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

// local object: which row trigger hands the row to the parts, and how; this codeunit's own, as the log is.
codeunit 64190 "TP NSS Mode"
{
    SingleInstance = true;

    var
        SiteNo: Integer;
        CallNo: Integer;

    procedure Set(NewSite: Integer; NewCall: Integer)
    begin
        SiteNo := NewSite;
        CallNo := NewCall;
    end;

    procedure Wants(Site: Integer): Boolean
    begin
        exit(Site = SiteNo);
    end;

    procedure CallKind(): Integer
    begin
        exit(CallNo);
    end;
}
