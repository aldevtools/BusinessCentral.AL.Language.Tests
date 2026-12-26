// Part of ExtensionListOrder.al in the folder above, which holds the tests. The name of this file is what they measure: do not rename or move it.

enumextension 59536 "LT XLO Files Enum A" extends "LT XLO Files Enum"
{
    value(33; V33) { }
    value(32; V32) { }
}

tableextension 59545 "LT XLO Files Keys A" extends "LT XLO Files Keys"
{
    fields
    {
        field(59563; F59563; Integer) { }
    }

    keys
    {
        key(KeyA; F59563) { }
    }
}

pageextension 59554 "LT XLO Files Card A" extends "LT XLO Files Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'alpha');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'alpha');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'alpha');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'alpha');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}
