// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XApp B in the xRec probe after a whole-record write inside a nested Validate (main app test XRecNestedValidateOtherTests.al, al-runner issue
//   10482): the table extension "XB XNV Other Ext" (54080) of "XA XNV Other Line" logs into "XA XNV Other Log" at OnInsert and OnDelete: r= Rec,
//   x= xRec read inline, v= xRec passed BY VALUE to codeunit "XB XNV Other Reader" (54081). Each part reads Entry No.|Outer|Kind|No.|Description|Extra.
// local object: the definition is under test (a field OnValidate that writes the whole record, called by another field's OnValidate; a table
//   extension trigger that reads xRec); the log is SingleInstance and owned by one test codeunit.

tableextension 54080 "XB XNV Other Ext" extends "XA XNV Other Line"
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
        Log: Codeunit "XA XNV Other Log";
        Reader: Codeunit "XB XNV Other Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Outer + '|' + Kind + '|' + "No." + '|' + Description + '|' + Extra +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Outer + '|' + xRec.Kind + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra +
            ' v=' + Reader.ReadByValue(xRec));
    end;
}

codeunit 54081 "XB XNV Other Reader"
{
    procedure ReadByValue(XRecByValue: Record "XA XNV Other Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Outer + '|' + XRecByValue.Kind + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra);
    end;
}
