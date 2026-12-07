// Table extensions of cross-app fixture C for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924); C depends on A, B and D.
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al.
// local object: the owner app of the table and of the field are under test.

tableextension 76434 "REC TFR3 SdtBool Src Ext" extends "REC TFR3 SdtBool Src"
{
    fields
    {
        field(76434; X76434; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76435 "REC TFR3 SdtBool Tgt Ext" extends "REC TFR3 SdtBool Tgt"
{
    fields
    {
        field(76434; X76434; Boolean) { }
    }
}

tableextension 76438 "REC TFR3 UnDtoB Src Ext" extends "REC TFR3 UnDtoB Src"
{
    fields
    {
        field(76438; X76438; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76439 "REC TFR3 UnDtoB Tgt Ext" extends "REC TFR3 UnDtoB Tgt"
{
    fields
    {
        field(76438; X76438; Boolean) { }
    }
}

tableextension 76517 "REC TFR3 UnBtoD Src Ext" extends "REC TFR3 UnBtoD Src"
{
    fields
    {
        field(76517; X76517; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76518 "REC TFR3 UnBtoD Tgt Ext" extends "REC TFR3 UnBtoD Tgt"
{
    fields
    {
        field(76517; X76517; Boolean) { }
    }
}

tableextension 76522 "REC TFR3 TT_Bool Src Ext" extends "REC TFR3 TT_Bool Src"
{
    fields
    {
        field(76522; X76522; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76523 "REC TFR3 TT_Bool Tgt Ext" extends "REC TFR3 TT_Bool Tgt"
{
    fields
    {
        field(76522; X76522; Boolean) { }
    }
}

tableextension 76526 "REC TFR3 TT_Int Src Ext" extends "REC TFR3 TT_Int Src"
{
    fields
    {
        field(76526; X76526; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76527 "REC TFR3 TT_Int Tgt Ext" extends "REC TFR3 TT_Int Tgt"
{
    fields
    {
        field(76526; X76526; Integer) { }
    }
}

tableextension 76564 "REC TFR3 TT_Code Src Ext" extends "REC TFR3 TT_Code Src"
{
    fields
    {
        field(76564; X76564; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76565 "REC TFR3 TT_Code Tgt Ext" extends "REC TFR3 TT_Code Tgt"
{
    fields
    {
        field(76564; X76564; Code[10]) { }
    }
}

tableextension 76571 "REC TFR3 TT_Text Src Ext" extends "REC TFR3 TT_Text Src"
{
    fields
    {
        field(76571; X76571; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76572 "REC TFR3 TT_Text Tgt Ext" extends "REC TFR3 TT_Text Tgt"
{
    fields
    {
        field(76571; X76571; Text[30]) { }
    }
}

tableextension 76578 "REC TFR3 TT_Dec Src Ext" extends "REC TFR3 TT_Dec Src"
{
    fields
    {
        field(76578; X76578; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76579 "REC TFR3 TT_Dec Tgt Ext" extends "REC TFR3 TT_Dec Tgt"
{
    fields
    {
        field(76578; X76578; Decimal) { }
    }
}

tableextension 76613 "REC TFR3 TT_Opt Src Ext" extends "REC TFR3 TT_Opt Src"
{
    fields
    {
        field(76613; X76613; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76614 "REC TFR3 TT_Opt Tgt Ext" extends "REC TFR3 TT_Opt Tgt"
{
    fields
    {
        field(76613; X76613; Option) { OptionMembers = None,Alpha,Beta; }
    }
}

tableextension 76636 "REC TFR3 TT_Enum Src Ext" extends "REC TFR3 TT_Enum Src"
{
    fields
    {
        field(76636; X76636; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76637 "REC TFR3 TT_Enum Tgt Ext" extends "REC TFR3 TT_Enum Tgt"
{
    fields
    {
        field(76636; X76636; Enum "REC TFR2 XA Kind") { }
    }
}

tableextension 76655 "REC TFR3 TT_Date Src Ext" extends "REC TFR3 TT_Date Src"
{
    fields
    {
        field(76655; X76655; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76656 "REC TFR3 TT_Date Tgt Ext" extends "REC TFR3 TT_Date Tgt"
{
    fields
    {
        field(76655; X76655; Date) { }
    }
}

tableextension 76693 "REC TFR3 TT_DateTime Src Ext" extends "REC TFR3 TT_DateTime Src"
{
    fields
    {
        field(76693; X76693; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76694 "REC TFR3 TT_DateTime Tgt Ext" extends "REC TFR3 TT_DateTime Tgt"
{
    fields
    {
        field(76693; X76693; DateTime) { }
    }
}

