// Part of ExtensionListOrder.al in the folder above, which holds the tests. The name of this file is what they measure: do not rename or move it.

enumextension 59535 "LT XLO Files Enum B" extends "LT XLO Files Enum"
{
    value(23; V23) { }
    value(22; V22) { }
}

tableextension 59544 "LT XLO Files Keys B" extends "LT XLO Files Keys"
{
    fields
    {
        field(59562; F59562; Integer) { }
    }

    keys
    {
        key(KeyB; F59562) { }
    }
}

pageextension 59553 "LT XLO Files Card B" extends "LT XLO Files Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'gamma');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'gamma');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'gamma');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'gamma');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}
