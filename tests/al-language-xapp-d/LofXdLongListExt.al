// Cross-app fixture D for the long list open probes (tests/al-language/datatypes/testpage/openview/LongOpenXApp.al): a page extension of the list page of app A.
pageextension 86540 "LOF XD Ext" extends "LOF XA List"
{
    layout
    {
        addafter(Name)
        {
            field(ColD; FnD()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('ED' + Format(Rec.Id));
    end;

    local procedure FnD(): Text
    begin
        Log.Add('XD' + Format(Rec.Id));
        exit('xD' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF XA Log";
}
