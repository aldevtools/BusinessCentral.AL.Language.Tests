// Cross-app fixture B for the long list open probes (tests/al-language/datatypes/testpage/openview/LongOpenXApp.al): a page extension of the list page of app A.
pageextension 86539 "LOF XB Ext" extends "LOF XA List"
{
    layout
    {
        addafter(Name)
        {
            field(ColB; FnB()) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('EB' + Format(Rec.Id));
    end;

    local procedure FnB(): Text
    begin
        Log.Add('XB' + Format(Rec.Id));
        exit('xB' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LOF XA Log";
}
