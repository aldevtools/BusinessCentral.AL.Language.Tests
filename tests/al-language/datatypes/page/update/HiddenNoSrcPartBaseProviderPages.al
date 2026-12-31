// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures of HiddenNoSrcPartBaseProvider.al (al-runner issue 10372).
// local object: the host, the Provider link and the parts are the shape under test; the log and the switches are read by their triggers.

codeunit 87248 "HPB State"
{
    SingleInstance = true;

    var
        Entries: Text;
        CallNo: Integer;
        ViaVariant: Boolean;

    procedure Set(NewCall: Integer; NewViaVariant: Boolean)
    begin
        Entries := '';
        CallNo := NewCall;
        ViaVariant := NewViaVariant;
    end;

    procedure CallKind(): Integer
    begin
        exit(CallNo);
    end;

    procedure UsesVariant(): Boolean
    begin
        exit(ViaVariant);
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

// The part without a source table that asks for its own Update.
page 87271 "HPB Message Part"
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
        }
    }

    procedure SetMessage(NewMessage: Text)
    begin
        MessageText := NewMessage;
        Ask();
    end;

    procedure SetSourceRecord(SourceRecord: Variant)
    var
        Row: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(SourceRecord);
        RecRef.SetTable(Row);
        MessageText := Row."Text Field";
        Ask();
    end;

    local procedure Ask()
    begin
        State.Add('Ps');
        case State.CallKind() of
            2:
                CurrPage.Update();
            3:
                CurrPage.Update(true);
            4:
                CurrPage.Update(false);
        end;
        State.Add('Pu');
    end;

    var
        State: Codeunit "HPB State";
        MessageText: Text;
}

// The subform: the Provider of the detail part.
page 87272 "HPB Lines Part"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Entry No.") { ApplicationArea = All; }
                field(LineText; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('L' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Lc' + Format(Rec."Entry No."));
    end;

    var
        State: Codeunit "HPB State";
}

// The list part that is linked to the current row of the subform.
page 87273 "HPB Detail Part"
{
    PageType = ListPart;
    SourceTable = "ALT Universal";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DetailNo; Rec."Entry No.") { ApplicationArea = All; }
                field(DetailText; Rec."Text Field") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('D' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Dc' + Format(Rec."Entry No."));
    end;

    var
        State: Codeunit "HPB State";
}

// The base page declares the subform, the Provider-linked part and the hidden asking part. No page extension.
page 87274 "HPB Card"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
                field(AskValidate; ValidateText)
                {
                    ApplicationArea = All;
                    Caption = 'Ask Validate';

                    trigger OnValidate()
                    begin
                        State.Add('Val');
                        Fire();
                        State.Add('End');
                    end;
                }
                field(AskDrill; DrillText)
                {
                    ApplicationArea = All;
                    Caption = 'Ask Drill';

                    trigger OnDrillDown()
                    begin
                        State.Add('Drl');
                        Fire();
                        State.Add('End');
                    end;
                }
            }
            part(Lines; "HPB Lines Part")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = const(false), "Integer Field" = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(Detail; "HPB Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Boolean Field" = const(true), "Integer Field" = field("Entry No.");
            }
            part(MessagePart; "HPB Message Part")
            {
                ApplicationArea = All;
                Visible = ShowMessage;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    State.Add('Act');
                    Fire();
                    State.Add('End');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        State.Add('Ho');
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('Hr');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('Hc');
    end;

    local procedure Fire()
    var
        AsVariant: Variant;
    begin
        if State.UsesVariant() then begin
            AsVariant := Rec;
            CurrPage.MessagePart.Page.SetSourceRecord(AsVariant);
        end else
            CurrPage.MessagePart.Page.SetMessage(Rec."Text Field");
    end;

    var
        State: Codeunit "HPB State";
        ShowMessage: Boolean;
        ValidateText: Text;
        DrillText: Text;
}
