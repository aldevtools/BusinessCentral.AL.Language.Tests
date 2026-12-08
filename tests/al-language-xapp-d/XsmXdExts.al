// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp D in the xRec probe on Microsoft tables and tables with many extensions (main app test XRecMsTablesTests.al, al-runner issue 6924): every extension logs Rec, xRec (inline, in a local procedure and in a table extension procedure) and
// whether Format(xRec) equals Format(Rec) at each of its insert and delete triggers into "XA XSM Log" of XApp A.
// Trigger sets: XApp B and the main app declare all six insert and delete triggers; XApp C only OnAfterInsert and OnAfterDelete; XApp D only OnBeforeInsert.

tableextension 54160 "XD XSM SalesHdr Ext" extends "Sales Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.SH.BI');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54161 "XD XSM SalesLine Ext" extends "Sales Line"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.SL.BI');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "Document No." + '/' + Format("Line No.") + '|' + "Description" + '|' + Format("Shipment Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54162 "XD XSM Item Ext" extends "Item"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.IT.BI');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Description" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54163 "XD XSM Location Ext" extends "Location"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.LO.BI');
    end;

    local procedure Show(): Text
    begin
        exit(Code + '|' + "Name" + '|' + Format("Name 2" = ''));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54164 "XD XSM PurchHdr Ext" extends "Purchase Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.PH.BI');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54165 "XD XSM Vendor Ext" extends "Vendor"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.VE.BI');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Name" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54166 "XD XSM SalesInvHdr Ext" extends "Sales Invoice Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.SI.BI');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecD(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecD());
    end;
}

tableextension 54167 "XD XSM Many8 Ext a" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D8a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D8a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D8a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54168 "XD XSM Many8 Ext b" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D8b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D8b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D8b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54169 "XD XSM Many10 Ext a" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D10a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D10a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D10a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54170 "XD XSM Many10 Ext b" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D10b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D10b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D10b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}
