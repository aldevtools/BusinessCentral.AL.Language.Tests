// Cross-app fixture B of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoModifyTwoApps.al: modify() of the
// fields of fixture A's table 93969 (al-runner issue 10396). No code uses it.

tableextension 93986 "MD RelTwo XB Ext" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Bare_BC)
        {
            TableRelation = Customer;
        }
        modify(Bare_BM)
        {
            TableRelation = Customer;
        }
        modify(Bare_BD)
        {
            TableRelation = Customer;
        }
        modify(Bare_BCM)
        {
            TableRelation = Customer;
        }
        modify(Bare_BDM)
        {
            TableRelation = Customer;
        }
        modify(Bare_BDCM)
        {
            TableRelation = Customer;
        }
        modify(Vendor_BC)
        {
            TableRelation = Customer;
        }
        modify(Vendor_BD)
        {
            TableRelation = Customer;
        }
        modify(Vendor_BCM)
        {
            TableRelation = Customer;
        }
        modify(Vendor_BDCM)
        {
            TableRelation = Customer;
        }
        modify(Named_BaseNamed)
        {
            TableRelation = Customer;
        }
        modify(Named_FirstNamed)
        {
            TableRelation = Customer."No.";
        }
        modify(Named_SecondNamed)
        {
            TableRelation = Customer;
        }
        modify(Named_BothNamed)
        {
            TableRelation = Customer."No.";
        }
        modify(Conditional_ConstFirst)
        {
            TableRelation = if (Kind = const(A)) Customer;
        }
        modify(Conditional_ConstSecond)
        {
            TableRelation = Customer;
        }
        modify(Conditional_ConstBoth)
        {
            TableRelation = if (Kind = const(A)) Customer;
        }
        modify(Conditional_ConstThird)
        {
            TableRelation = Customer;
        }
        modify(Conditional_Const2ndOfVendor)
        {
            TableRelation = Customer;
        }
        modify(Conditional_ConstBothOfVendor)
        {
            TableRelation = if (Kind = const(A)) Customer;
        }
        modify(Conditional_ConstBase)
        {
            TableRelation = Customer;
        }
        modify(Conditional_FilterFirst)
        {
            TableRelation = if (Kind = filter(A)) Customer;
        }
        modify(Conditional_FilterSecond)
        {
            TableRelation = Customer;
        }
        modify(Conditional_FilterBoth)
        {
            TableRelation = if (Kind = filter(A)) Customer;
        }
        modify(Conditional_FilterThird)
        {
            TableRelation = Customer;
        }
        modify(Conditional_Filter2ndOfVendor)
        {
            TableRelation = Customer;
        }
        modify(Conditional_FilterBothOfVendor)
        {
            TableRelation = if (Kind = filter(A)) Customer;
        }
        modify(Conditional_FilterBase)
        {
            TableRelation = Customer;
        }
        modify(Where_First)
        {
            TableRelation = Customer where("Currency Code" = field(Grp));
        }
        modify(Where_Second)
        {
            TableRelation = Customer;
        }
        modify(Where_Both)
        {
            TableRelation = Customer where("Currency Code" = const('X'));
        }
        modify(Where_BothOfVendor)
        {
            TableRelation = Customer where("Currency Code" = const('X'));
        }
        modify(One_XAppB)
        {
            TableRelation = Customer;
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
            TableRelation = Customer;
        }
        modify(Many_IdSecondInFile)
        {
            TableRelation = Customer;
        }
        modify(Many_Control)
        {
            TableRelation = Customer;
        }
        modify(Many_IdLaterName)
        {
            TableRelation = Customer;
        }
    }
}
