// Part of ExtensionListOrder.al in the folder above, which holds the tests. The name of this file is what they measure: do not rename or move it.

enumextension 59537 "LT XLO Files Enum C" extends "LT XLO Files Enum"
{
    value(13; V13) { }
    value(12; V12) { }
}

tableextension 59546 "LT XLO Files Keys C" extends "LT XLO Files Keys"
{
    fields
    {
        field(59561; F59561; Integer) { }
    }

    keys
    {
        key(KeyC; F59561) { }
    }
}

pageextension 59555 "LT XLO Files Card C" extends "LT XLO Files Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'Beta');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'Beta');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'Beta');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'Beta');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}
