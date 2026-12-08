// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XApp B in the probe of the readers of xRec after a whole-record write (main app test XRecWholeWriteReadersTests.al, al-runner issue 6924, runner PR 10478 review round 1): the table
// extension "XB XWR Line Ext" (94460) of "XA XWR Line" logs into "XA XWR Log" in OnBeforeInsert (B.BI), OnInsert (B.I),
// OnAfterInsert (B.AI), OnBeforeDelete (B.BD), OnDelete (B.D) and OnAfterDelete (B.AD): r= Rec, x= xRec read inline, v= xRec
// passed BY VALUE to codeunit "XB XWR Reader" (94461). Each part reads Entry No.|Kind|Plain|No.|Description|Extra|Aux.
// OnInsert and OnDelete then do what the mode of the log says: PROC calls the table procedure ReadX on Rec, LPROC calls it
// unqualified from a local procedure of the extension, VAL runs Validate(Aux, 'A1') (the table's OnValidate of Aux logs A.V),
// FILT sets a range on Rec, logs Rec.GetFilters() (rf=) and xRec.GetFilters() (xf=), removes the range and logs both again.
// local object: the definition is under test (extension triggers of another app that read xRec).

tableextension 94460 "XB XWR Line Ext" extends "XA XWR Line"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.I');
        ActOfMode('B.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.D');
        ActOfMode('B.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.AD');
    end;

    trigger OnModify()
    begin
        LogTrigger('B.M');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XWR Log";
        Reader: Codeunit "XB XWR Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Kind + '|' + Plain + '|' + "No." + '|' + Description + '|' + Extra + '|' + Aux +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Plain + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra + '|' + xRec.Aux +
            ' v=' + Reader.ReadByValue(xRec));
    end;

    local procedure ActOfMode(Tag: Text)
    var
        Log: Codeunit "XA XWR Log";
    begin
        case Log.Mode() of
            'PROC':
                Log.Add(Tag + ' proc=' + Rec.ReadX());
            'LPROC':
                Log.Add(Tag + ' lproc=' + ReadXUnqualified());
            'VAL':
                Validate(Aux, 'A1');
            'FILT':
                begin
                    SetRange(Description, 'F');
                    Log.Add(Tag + ' set rf=' + GetFilters() + ' xf=' + xRec.GetFilters());
                    SetRange(Description);
                    Log.Add(Tag + ' unset rf=' + GetFilters() + ' xf=' + xRec.GetFilters());
                end;
            'MOD':
                if Tag = 'B.D' then
                    Modify(true);
        end;
    end;

    local procedure ReadXUnqualified(): Text
    begin
        exit(ReadX());
    end;
}

codeunit 94461 "XB XWR Reader"
{
    procedure ReadByValue(XRecByValue: Record "XA XWR Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Kind + '|' + XRecByValue.Plain + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra + '|' + XRecByValue.Aux);
    end;
}
