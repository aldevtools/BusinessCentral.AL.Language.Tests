// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp B in the xRec probe on Microsoft tables and tables with many extensions (main app test XRecMsTablesTests.al, al-runner issue 6924): every extension logs Rec, xRec (inline, in a local procedure and in a table extension procedure) and
// whether Format(xRec) equals Format(Rec) at each of its insert and delete triggers into "XA XSM Log" of XApp A.
// Trigger sets: XApp B and the main app declare all six insert and delete triggers; XApp C only OnAfterInsert and OnAfterDelete; XApp D only OnBeforeInsert.

tableextension 54120 "XB XSM SalesHdr Ext" extends "Sales Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.SH.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.SH.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.SH.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.SH.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.SH.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.SH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54121 "XB XSM SalesLine Ext" extends "Sales Line"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.SL.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.SL.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.SL.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.SL.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.SL.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.SL.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "Document No." + '/' + Format("Line No.") + '|' + "Description" + '|' + Format("Shipment Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54122 "XB XSM Item Ext" extends "Item"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.IT.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.IT.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.IT.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.IT.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.IT.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.IT.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Description" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54123 "XB XSM Location Ext" extends "Location"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.LO.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.LO.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.LO.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.LO.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.LO.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.LO.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Code + '|' + "Name" + '|' + Format("Name 2" = ''));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54124 "XB XSM PurchHdr Ext" extends "Purchase Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.PH.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.PH.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.PH.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.PH.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.PH.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.PH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54125 "XB XSM Vendor Ext" extends "Vendor"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.VE.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.VE.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.VE.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.VE.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.VE.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.VE.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Name" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54126 "XB XSM SalesInvHdr Ext" extends "Sales Invoice Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.SI.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.SI.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.SI.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.SI.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.SI.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.SI.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecB(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecB());
    end;
}

tableextension 54127 "XB XSM Many8 Ext a" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B8a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B8a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B8a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54128 "XB XSM Many8 Ext b" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B8b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B8b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B8b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54129 "XB XSM Many10 Ext a" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B10a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B10a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B10a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54130 "XB XSM Many10 Ext b" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B10b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B10b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B10b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54131 "XB XSM Many10 Ext c" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B10c.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B10c.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B10c.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54132 "XB XSM Own Ext" extends "XA XSM Own"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.OW.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.OW.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.OW.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.OW.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.OW.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.OW.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + '|' + Aux + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Aux);
    end;
}
