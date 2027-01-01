// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures of NoSrcPartOwnUpdate.al in the main app (al-runner issue 10372): a Document whose hidden parts come from page extensions of two apps.
// local object: the main app extends the page of another app, so the page, its table and its log must live here.

table 54061 "XA HSP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Message; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 54063 "XA HSP Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        CallNo: Integer;
        Show: Boolean;

    procedure Set(NewCall: Integer; NewShow: Boolean)
    begin
        CallNo := NewCall;
        Show := NewShow;
    end;

    procedure CallKind(): Integer
    begin
        exit(CallNo);
    end;

    procedure ShowPart(): Boolean
    begin
        exit(Show);
    end;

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
}

page 54077 "XA HSP Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(MsgText; MessageText) { ApplicationArea = All; }
        }
    }

    procedure SetMessage(NewMessage: Text; CallNo: Integer)
    begin
        MessageText := NewMessage;
        Log.Add('XaSet');
        case CallNo of
            1, 4:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Log.Add('XaDone');
    end;

    var
        Log: Codeunit "XA HSP Log";
        MessageText: Text;
}

page 54074 "XA HSP Doc"
{
    PageType = Document;
    SourceTable = "XA HSP Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "XA HSP Log";
}

pageextension 54060 "XA HSP Doc Ext" extends "XA HSP Doc"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(XaPart; "XA HSP Part")
            {
                ApplicationArea = All;
                Visible = XaShow;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        XaLog.Add('XaAGCR');
        XaShow := XaLog.ShowPart();
        CurrPage.XaPart.Page.SetMessage(Rec.Message, XaLog.CallKind());
    end;

    var
        XaLog: Codeunit "XA HSP Log";
        XaShow: Boolean;
}
