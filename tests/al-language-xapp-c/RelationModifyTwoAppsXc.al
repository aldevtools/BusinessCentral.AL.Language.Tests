// Cross-app fixture C of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoModifyTwoApps.al: modify() of the
// fields of fixture A's table 93969 (al-runner issue 10396). No code uses it.

tableextension 54151 "MD RelTwo XC Ext" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Bare_BC)
        {
            TableRelation = Item;
        }
        modify(Bare_CM)
        {
            TableRelation = Item;
        }
        modify(Bare_DC)
        {
            TableRelation = Item;
        }
        modify(Bare_BCM)
        {
            TableRelation = Item;
        }
        modify(Bare_DCM)
        {
            TableRelation = Item;
        }
        modify(Bare_BDCM)
        {
            TableRelation = Item;
        }
        modify(Vendor_BC)
        {
            TableRelation = Item;
        }
        modify(Vendor_CM)
        {
            TableRelation = Item;
        }
        modify(Vendor_BCM)
        {
            TableRelation = Item;
        }
        modify(Vendor_BDCM)
        {
            TableRelation = Item;
        }
        modify(Named_BaseNamed)
        {
            TableRelation = Item;
        }
        modify(Named_FirstNamed)
        {
            TableRelation = Item;
        }
        modify(Named_SecondNamed)
        {
            TableRelation = Item."No.";
        }
        modify(Named_BothNamed)
        {
            TableRelation = Item."No.";
        }
        modify(Conditional_ConstFirst)
        {
            TableRelation = Item;
        }
        modify(Conditional_ConstSecond)
        {
            TableRelation = if (Kind = const(A)) Item;
        }
        modify(Conditional_ConstBoth)
        {
            TableRelation = if (Kind = const(A)) Item;
        }
        modify(Conditional_ConstThird)
        {
            TableRelation = Item;
        }
        modify(Conditional_Const2ndOfVendor)
        {
            TableRelation = if (Kind = const(A)) Item;
        }
        modify(Conditional_ConstBothOfVendor)
        {
            TableRelation = if (Kind = const(A)) Item;
        }
        modify(Conditional_ConstBase)
        {
            TableRelation = Item;
        }
        modify(Conditional_FilterFirst)
        {
            TableRelation = Item;
        }
        modify(Conditional_FilterSecond)
        {
            TableRelation = if (Kind = filter(A)) Item;
        }
        modify(Conditional_FilterBoth)
        {
            TableRelation = if (Kind = filter(A)) Item;
        }
        modify(Conditional_FilterThird)
        {
            TableRelation = Item;
        }
        modify(Conditional_Filter2ndOfVendor)
        {
            TableRelation = if (Kind = filter(A)) Item;
        }
        modify(Conditional_FilterBothOfVendor)
        {
            TableRelation = if (Kind = filter(A)) Item;
        }
        modify(Conditional_FilterBase)
        {
            TableRelation = Item;
        }
        modify(Where_First)
        {
            TableRelation = Item;
        }
        modify(Where_Second)
        {
            TableRelation = Item where("Item Category Code" = field(Grp));
        }
        modify(Where_Both)
        {
            TableRelation = Item where("Item Category Code" = field(Grp));
        }
        modify(Where_BothOfVendor)
        {
            TableRelation = Item where("Item Category Code" = field(Grp));
        }
        modify(Same_BC)
        {
            TableRelation = Customer;
        }
        modify(Same_BCM)
        {
            TableRelation = Customer;
        }
        modify(Same_VendorBC)
        {
            TableRelation = Vendor;
        }
        modify(Many_BDCMM)
        {
            TableRelation = Item;
        }
        modify(Many_IdSecondInFile)
        {
            TableRelation = Item;
        }
        modify(Many_Control)
        {
            TableRelation = Item;
        }
        modify(Many_IdLaterName)
        {
            TableRelation = Item;
        }
    }
}
