// Table extensions of cross-app fixture C for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924); C depends on A, B and D.
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al.
// local object: the owner app of the table and of the field are under test.

tableextension 76406 "REC TFR3 Sdt_Bool Src Ext" extends "REC TFR3 Sdt_Bool Src"
{
    fields
    {
        field(76406; X76406; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76407 "REC TFR3 Sdt_Bool Tgt Ext" extends "REC TFR3 Sdt_Bool Tgt"
{
    fields
    {
        field(76406; X76406; Boolean) { }
    }
}

tableextension 76410 "REC TFR3 UnrelDtoB_Bool Src Ext" extends "REC TFR3 UnrelDtoB_Bool Src"
{
    fields
    {
        field(76410; X76410; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76411 "REC TFR3 UnrelDtoB_Bool Tgt Ext" extends "REC TFR3 UnrelDtoB_Bool Tgt"
{
    fields
    {
        field(76410; X76410; Boolean) { }
    }
}

tableextension 76414 "REC TFR3 UnrelBtoD_Bool Src Ext" extends "REC TFR3 UnrelBtoD_Bool Src"
{
    fields
    {
        field(76414; X76414; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76415 "REC TFR3 UnrelBtoD_Bool Tgt Ext" extends "REC TFR3 UnrelBtoD_Bool Tgt"
{
    fields
    {
        field(76414; X76414; Boolean) { }
    }
}

tableextension 76418 "REC TFR3 TdsThird_Bool Src Ext" extends "REC TFR3 TdsThird_Bool Src"
{
    fields
    {
        field(76418; X76418; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76419 "REC TFR3 TdsThird_Bool Tgt Ext" extends "REC TFR3 TdsThird_Bool Tgt"
{
    fields
    {
        field(76418; X76418; Boolean) { }
    }
}

tableextension 76422 "REC TFR3 TdsThird_Int Src Ext" extends "REC TFR3 TdsThird_Int Src"
{
    fields
    {
        field(76422; X76422; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76423 "REC TFR3 TdsThird_Int Tgt Ext" extends "REC TFR3 TdsThird_Int Tgt"
{
    fields
    {
        field(76422; X76422; Integer) { }
    }
}

tableextension 76429 "REC TFR3 TdsThird_Code Src Ext" extends "REC TFR3 TdsThird_Code Src"
{
    fields
    {
        field(76429; X76429; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76430 "REC TFR3 TdsThird_Code Tgt Ext" extends "REC TFR3 TdsThird_Code Tgt"
{
    fields
    {
        field(76429; X76429; Code[10]) { }
    }
}

tableextension 76436 "REC TFR3 TdsThird_Text Src Ext" extends "REC TFR3 TdsThird_Text Src"
{
    fields
    {
        field(76436; X76436; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76437 "REC TFR3 TdsThird_Text Tgt Ext" extends "REC TFR3 TdsThird_Text Tgt"
{
    fields
    {
        field(76436; X76436; Text[30]) { }
    }
}

tableextension 76443 "REC TFR3 TdsThird_Dec Src Ext" extends "REC TFR3 TdsThird_Dec Src"
{
    fields
    {
        field(76443; X76443; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76444 "REC TFR3 TdsThird_Dec Tgt Ext" extends "REC TFR3 TdsThird_Dec Tgt"
{
    fields
    {
        field(76443; X76443; Decimal) { }
    }
}

tableextension 76450 "REC TFR3 TdsThird_Opt Src Ext" extends "REC TFR3 TdsThird_Opt Src"
{
    fields
    {
        field(76450; X76450; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76451 "REC TFR3 TdsThird_Opt Tgt Ext" extends "REC TFR3 TdsThird_Opt Tgt"
{
    fields
    {
        field(76450; X76450; Option) { OptionMembers = None,Alpha,Beta; }
    }
}

tableextension 76457 "REC TFR3 TdsThird_Enum Src Ext" extends "REC TFR3 TdsThird_Enum Src"
{
    fields
    {
        field(76457; X76457; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76458 "REC TFR3 TdsThird_Enum Tgt Ext" extends "REC TFR3 TdsThird_Enum Tgt"
{
    fields
    {
        field(76457; X76457; Enum "REC TFR2 XA Kind") { }
    }
}

tableextension 76464 "REC TFR3 TdsThird_Date Src Ext" extends "REC TFR3 TdsThird_Date Src"
{
    fields
    {
        field(76464; X76464; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76465 "REC TFR3 TdsThird_Date Tgt Ext" extends "REC TFR3 TdsThird_Date Tgt"
{
    fields
    {
        field(76464; X76464; Date) { }
    }
}

tableextension 76471 "REC TFR3 TdsThird_DateTime Src Ext" extends "REC TFR3 TdsThird_DateTime Src"
{
    fields
    {
        field(76471; X76471; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76472 "REC TFR3 TdsThird_DateTime Tgt Ext" extends "REC TFR3 TdsThird_DateTime Tgt"
{
    fields
    {
        field(76471; X76471; DateTime) { }
    }
}
