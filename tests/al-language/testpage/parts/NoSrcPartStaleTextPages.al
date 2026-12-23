// Pages of NoSrcPartStaleText.al (al-runner issue 11165); the log and the mode codeunits are those of
// NoSrcPartOwnUpdatePages.al.

// local object: a part without a SourceTable that shows globals a procedure sets without CurrPage.Update is the shape under test.
page 63351 "TP NSS Part"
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
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: the same part as a ListPart, its fields outside any repeater.
page 63352 "TP NSS ListPart"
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
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: a sibling part that can ask for its own CurrPage.Update.
page 63358 "TP NSS Other Part"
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
        Log: Codeunit "TP NSU Log";
        MessageText: Text;
        Number: Integer;
        Flag: Boolean;
        Amount: Decimal;
}

// local object: a Document host over a table whose row triggers hand the row to its parts.
page 63353 "TP NSS Doc"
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
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
        UpdatedFor: Integer;
}

// local object: a Card host over a table whose row triggers hand the row to its parts.
page 63354 "TP NSS Card"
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
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// local object: a List host over a table whose row triggers hand the row to its parts.
page 63355 "TP NSS List"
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
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// local object: a ListPlus host over a table whose row triggers hand the row to its parts.
page 63356 "TP NSS ListPlus"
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
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}

// local object: a Worksheet host over a table whose row triggers hand the row to its parts.
page 63357 "TP NSS Worksheet"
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
        Log: Codeunit "TP NSU Log";
        Mode: Codeunit "TP NSU Trig Mode";
}
