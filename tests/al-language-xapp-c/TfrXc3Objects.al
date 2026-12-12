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

tableextension 76529 "REC TFR3 TT_Int Src Ext" extends "REC TFR3 TT_Int Src"
{
    fields
    {
        field(76529; X76529; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76561 "REC TFR3 TT_Int Tgt Ext" extends "REC TFR3 TT_Int Tgt"
{
    fields
    {
        field(76529; X76529; Integer) { }
    }
}

tableextension 76570 "REC TFR3 TT_Code Src Ext" extends "REC TFR3 TT_Code Src"
{
    fields
    {
        field(76570; X76570; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76571 "REC TFR3 TT_Code Tgt Ext" extends "REC TFR3 TT_Code Tgt"
{
    fields
    {
        field(76570; X76570; Code[10]) { }
    }
}

tableextension 76588 "REC TFR3 TT_Text Src Ext" extends "REC TFR3 TT_Text Src"
{
    fields
    {
        field(76588; X76588; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76589 "REC TFR3 TT_Text Tgt Ext" extends "REC TFR3 TT_Text Tgt"
{
    fields
    {
        field(76588; X76588; Text[30]) { }
    }
}

tableextension 76628 "REC TFR3 TT_Dec Src Ext" extends "REC TFR3 TT_Dec Src"
{
    fields
    {
        field(76628; X76628; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76629 "REC TFR3 TT_Dec Tgt Ext" extends "REC TFR3 TT_Dec Tgt"
{
    fields
    {
        field(76628; X76628; Decimal) { }
    }
}

tableextension 76656 "REC TFR3 TT_Opt Src Ext" extends "REC TFR3 TT_Opt Src"
{
    fields
    {
        field(76656; X76656; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76657 "REC TFR3 TT_Opt Tgt Ext" extends "REC TFR3 TT_Opt Tgt"
{
    fields
    {
        field(76656; X76656; Option) { OptionMembers = None,Alpha,Beta; }
    }
}

tableextension 76697 "REC TFR3 TT_Enum Src Ext" extends "REC TFR3 TT_Enum Src"
{
    fields
    {
        field(76697; X76697; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76698 "REC TFR3 TT_Enum Tgt Ext" extends "REC TFR3 TT_Enum Tgt"
{
    fields
    {
        field(76697; X76697; Enum "REC TFR2 XA Kind") { }
    }
}

tableextension 76728 "REC TFR3 TT_Date Src Ext" extends "REC TFR3 TT_Date Src"
{
    fields
    {
        field(76728; X76728; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76729 "REC TFR3 TT_Date Tgt Ext" extends "REC TFR3 TT_Date Tgt"
{
    fields
    {
        field(76728; X76728; Date) { }
    }
}

tableextension 76748 "REC TFR3 TT_DateTime Src Ext" extends "REC TFR3 TT_DateTime Src"
{
    fields
    {
        field(76748; X76748; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76749 "REC TFR3 TT_DateTime Tgt Ext" extends "REC TFR3 TT_DateTime Tgt"
{
    fields
    {
        field(76748; X76748; DateTime) { }
    }
}

