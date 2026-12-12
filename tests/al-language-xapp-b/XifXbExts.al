// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XApp B in the xRec probe after Init of a record that got a whole-record assignment (main app test XRecInitFromOtherTests.al,
// al-runner issue 6924): the table extension "XB XIF Line Ext" (54134) of "XA XIF Line" logs into "XA XIF Log" at OnInsert and OnDelete:
// r= Rec, x= xRec read inline, v= xRec passed BY VALUE to codeunit "XB XIF Reader" (54135), which reads its fields (the shape of a partner
// suite: a Sales Line extension OnInsert hands xRec by value to a codeunit that reads xRec.Type and xRec."No.").
// Each part reads Entry No.|Kind|Plain|No.|Description|Extra; No. and Extra are the fields the record assignment changes.
// local object: the definition is under test (an extension trigger of another app that passes xRec by value).

tableextension 54134 "XB XIF Line Ext" extends "XA XIF Line"
{
    trigger OnInsert()
    begin
        LogTrigger('B.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.D');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XIF Log";
        Reader: Codeunit "XB XIF Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Kind + '|' + Plain + '|' + "No." + '|' + Description + '|' + Extra +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Plain + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra +
            ' v=' + Reader.ReadByValue(xRec));
    end;
}

codeunit 54135 "XB XIF Reader"
{
    procedure ReadByValue(XRecByValue: Record "XA XIF Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Kind + '|' + XRecByValue.Plain + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra);
    end;
}
