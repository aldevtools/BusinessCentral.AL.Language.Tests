// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp C in the xRec probe on Microsoft tables and tables with many extensions (main app test XRecMsTablesTests.al, al-runner issue 6924): every extension logs Rec, xRec (inline, in a local procedure and in a table extension procedure) and
// whether Format(xRec) equals Format(Rec) at each of its insert and delete triggers into "XA XSM Log" of XApp A.
// Trigger sets: XApp B and the main app declare all six insert and delete triggers; XApp C only OnAfterInsert and OnAfterDelete; XApp D only OnBeforeInsert.

tableextension 54140 "XC XSM SalesHdr Ext" extends "Sales Header"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.SH.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.SH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54141 "XC XSM SalesLine Ext" extends "Sales Line"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.SL.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.SL.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "Document No." + '/' + Format("Line No.") + '|' + "Description" + '|' + Format("Shipment Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54142 "XC XSM Item Ext" extends "Item"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.IT.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.IT.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Description" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54143 "XC XSM Location Ext" extends "Location"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.LO.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.LO.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Code + '|' + "Name" + '|' + Format("Name 2" = ''));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54144 "XC XSM PurchHdr Ext" extends "Purchase Header"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.PH.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.PH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54145 "XC XSM Vendor Ext" extends "Vendor"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.VE.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.VE.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Name" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54146 "XC XSM SalesInvHdr Ext" extends "Sales Invoice Header"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('C.SI.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.SI.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecC(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecC());
    end;
}

tableextension 54147 "XC XSM Many8 Ext a" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C8a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C8a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C8a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54148 "XC XSM Many8 Ext b" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C8b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C8b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C8b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54149 "XC XSM Many10 Ext a" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C10a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C10a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C10a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54150 "XC XSM Many10 Ext b" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C10b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C10b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C10b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}
