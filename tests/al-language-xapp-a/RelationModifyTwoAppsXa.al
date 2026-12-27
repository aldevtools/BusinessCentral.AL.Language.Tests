// The source table of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoModifyTwoApps.al: cross-app fixtures B, C and D and the main test app
// set the TableRelation of its fields with modify() (al-runner issue 10396). No code uses it.

table 93969 "MD RelTwo XA Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Grp; Code[20]) { }
        field(10; Bare_BC; Code[20]) { }
        field(11; Bare_BM; Code[20]) { }
        field(12; Bare_CM; Code[20]) { }
        field(13; Bare_DM; Code[20]) { }
        field(14; Bare_DC; Code[20]) { }
        field(15; Bare_BD; Code[20]) { }
        field(16; Bare_BCM; Code[20]) { }
        field(17; Bare_BDM; Code[20]) { }
        field(18; Bare_DCM; Code[20]) { }
        field(19; Bare_BDCM; Code[20]) { }
        field(20; Vendor_BC; Code[20])
        {
            TableRelation = Vendor;
        }
        field(21; Vendor_BD; Code[20])
        {
            TableRelation = Vendor;
        }
        field(22; Vendor_CM; Code[20])
        {
            TableRelation = Vendor;
        }
        field(23; Vendor_BCM; Code[20])
        {
            TableRelation = Vendor;
        }
        field(24; Vendor_BDCM; Code[20])
        {
            TableRelation = Vendor;
        }
        field(25; Named_BaseNamed; Code[20])
        {
            TableRelation = Vendor."No.";
        }
        field(26; Named_FirstNamed; Code[20]) { }
        field(27; Named_SecondNamed; Code[20]) { }
        field(28; Named_BothNamed; Code[20]) { }
        field(29; Conditional_ConstFirst; Code[20]) { }
        field(30; Conditional_ConstSecond; Code[20]) { }
        field(31; Conditional_ConstBoth; Code[20]) { }
        field(32; Conditional_ConstThird; Code[20]) { }
        field(33; Conditional_Const2ndOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(34; Conditional_ConstBothOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(35; Conditional_ConstBase; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor;
        }
        field(36; Conditional_FilterFirst; Code[20]) { }
        field(37; Conditional_FilterSecond; Code[20]) { }
        field(38; Conditional_FilterBoth; Code[20]) { }
        field(39; Conditional_FilterThird; Code[20]) { }
        field(40; Conditional_Filter2ndOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(41; Conditional_FilterBothOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(42; Conditional_FilterBase; Code[20])
        {
            TableRelation = if (Kind = filter(A)) Vendor;
        }
        field(43; Where_First; Code[20]) { }
        field(44; Where_Second; Code[20]) { }
        field(45; Where_Both; Code[20]) { }
        field(46; Where_BothOfVendor; Code[20])
        {
            TableRelation = Vendor where("Currency Code" = field(Grp));
        }
        field(47; One_XAppB; Code[20]) { }
        field(48; One_ThisApp; Code[20]) { }
        field(49; One_ThisAppWhere; Code[20]) { }
        field(50; One_ThisAppOwnTable; Code[20]) { }
        field(51; One_ThisAppWhereOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(52; One_ThisAppFilter; Code[20]) { }
        field(53; One_ThisAppFilterNamed; Code[20]) { }
        field(54; One_ThisAppFilterOfVendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(60; Same_BC; Code[20]) { }
        field(61; Same_BCM; Code[20]) { }
        field(62; Same_VendorBC; Code[20])
        {
            TableRelation = Vendor;
        }
        field(63; TwoInOne_MM; Code[20]) { }
        field(64; Many_BDCMM; Code[20]) { }
        field(65; Pair_IdSecondInFile; Code[20]) { }
        field(66; Pair_Control; Code[20]) { }
        field(67; Pair_IdLaterName; Code[20]) { }
        field(68; Many_IdSecondInFile; Code[20]) { }
        field(69; Many_Control; Code[20]) { }
        field(70; Many_IdLaterName; Code[20]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}
