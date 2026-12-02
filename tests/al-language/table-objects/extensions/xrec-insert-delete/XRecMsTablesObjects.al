// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Main-app objects of XRecMsTablesTests.al (al-runner issue 6924): table extensions of Sales Header, Sales Line, Item, Location, Purchase
// Header, Vendor and Sales Invoice Header, of the many-extension tables and of "XA XSM Own"; "LT XSM Poster" (a codeunit whose OnRun inserts
// or deletes), "LT XSM Subs" (a subscriber that inserts or deletes) and "LT XSM Chain" (codeunit procedures that read xRec of the Location
// they get as var). Every extension logs into "XA XSM Log" of XApp A.

tableextension 54210 "LT XSM SalesHdr Ext" extends "Sales Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.SH.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.SH.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.SH.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.SH.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.SH.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.SH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54211 "LT XSM SalesLine Ext" extends "Sales Line"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.SL.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.SL.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.SL.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.SL.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.SL.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.SL.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "Document No." + '/' + Format("Line No.") + '|' + "Description" + '|' + Format("Shipment Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."Document No." + '/' + Format(xRec."Line No.") + '|' + xRec."Description" + '|' + Format(xRec."Shipment Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54212 "LT XSM Item Ext" extends "Item"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.IT.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.IT.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.IT.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.IT.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.IT.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.IT.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Description" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(xRec."No." + '|' + xRec."Description" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54213 "LT XSM Location Ext" extends "Location"
{
    fields
    {
        field(54200; "LT XSM Chain"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Chain: Codeunit "LT XSM Chain";
            begin
                Chain.FromValidate(Rec);
            end;
        }
    }

    trigger OnBeforeInsert()
    begin
        LogTrigger('M.LO.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.LO.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.LO.AI');
        ChainStep();
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.LO.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.LO.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.LO.AD');
        ChainStep();
    end;

    local procedure ChainStep()
    var
        Log: Codeunit "XA XSM Log";
        Chain: Codeunit "LT XSM Chain";
    begin
        case Log.GetMode() of
            'chain1':
                Chain.FromTrigger(Rec);
            'chain2':
                Validate("LT XSM Chain", 1);
        end;
    end;

    local procedure Show(): Text
    begin
        exit(Code + '|' + "Name" + '|' + Format("Name 2" = ''));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54214 "LT XSM PurchHdr Ext" extends "Purchase Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.PH.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.PH.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.PH.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.PH.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.PH.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.PH.AD');
    end;

    local procedure Show(): Text
    begin
        exit(Format("Document Type") + '/' + "No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(Format(xRec."Document Type") + '/' + xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54215 "LT XSM Vendor Ext" extends "Vendor"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.VE.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.VE.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.VE.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.VE.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.VE.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.VE.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Name" + '|' + Format("Last Date Modified" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(xRec."No." + '|' + xRec."Name" + '|' + Format(xRec."Last Date Modified" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54216 "LT XSM SalesInvHdr Ext" extends "Sales Invoice Header"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.SI.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.SI.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.SI.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.SI.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.SI.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.SI.AD');
    end;

    local procedure Show(): Text
    begin
        exit("No." + '|' + "Your Reference" + '|' + Format("Document Date" = 0D));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    procedure ReadXRecM(): Text
    begin
        exit(xRec."No." + '|' + xRec."Your Reference" + '|' + Format(xRec."Document Date" = 0D));
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX() + ' f=' + Format(Format(xRec) = Format(Rec)) + ' rp=' + ReadXRecM());
    end;
}

tableextension 54217 "LT XSM Many8 Ext a" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M8a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M8a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M8a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54218 "LT XSM Many8 Ext b" extends "XA XSM Many8"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M8b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M8b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M8b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54219 "LT XSM Many10 Ext a" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M10a.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M10a.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M10a.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54220 "LT XSM Many10 Ext b" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M10b.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M10b.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M10b.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54221 "LT XSM Many10 Ext c" extends "XA XSM Many10"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M10c.BI');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M10c.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M10c.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name);
    end;
}

tableextension 54222 "LT XSM Own Ext" extends "XA XSM Own"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.OW.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.OW.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.OW.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.OW.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.OW.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.OW.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Name + '|' + Aux + ' x=' + Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Aux);
    end;
}

codeunit 54201 "LT XSM Poster"
{
    trigger OnRun()
    var
        Log: Codeunit "XA XSM Log";
        Loc: Record Location;
        SH: Record "Sales Header";
    begin
        case Log.GetMode() of
            'inslo':
                begin
                    Loc.Init();
                    Loc.Code := 'XSM3';
                    Loc.Validate(Loc.Name, 'CALLER');
                    Loc.Insert(true);
                end;
            'dello':
                begin
                    Loc.Get('XSM3');
                    Loc.Delete(true);
                end;
            'inssh':
                begin
                    SH.Init();
                    SH."Document Type" := SH."Document Type"::Order;
                    SH."No." := 'XSM100';
                    SH.Validate(SH."Your Reference", 'CALLER');
                    SH.Insert(true);
                end;
            'delsh':
                begin
                    SH.Get(SH."Document Type"::Order, 'XSM100');
                    SH.Delete(true);
                end;
        end;
    end;
}

codeunit 54202 "LT XSM Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XA XSM Events", 'OnXsmRaised', '', false, false)]
    local procedure OnXsmRaised(Kind: Text)
    var
        Loc: Record Location;
        SH: Record "Sales Header";
    begin
        case Kind of
            'inslo':
                begin
                    Loc.Init();
                    Loc.Code := 'XSM3';
                    Loc.Validate(Loc.Name, 'CALLER');
                    Loc.Insert(true);
                end;
            'dello':
                begin
                    Loc.Get('XSM3');
                    Loc.Delete(true);
                end;
            'inssh':
                begin
                    SH.Init();
                    SH."Document Type" := SH."Document Type"::Order;
                    SH."No." := 'XSM100';
                    SH.Validate(SH."Your Reference", 'CALLER');
                    SH.Insert(true);
                end;
            'delsh':
                begin
                    SH.Get(SH."Document Type"::Order, 'XSM100');
                    SH.Delete(true);
                end;
        end;
    end;
}

codeunit 54203 "LT XSM Chain"
{
    procedure FromTrigger(var Loc: Record Location)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('chain1 rp=' + Loc.ReadXRecM());
    end;

    procedure FromValidate(var Loc: Record Location)
    var
        Log: Codeunit "XA XSM Log";
    begin
        Log.Add('chain2 rp=' + Loc.ReadXRecM());
    end;
}
