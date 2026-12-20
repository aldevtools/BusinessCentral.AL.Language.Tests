// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "MD RelTwo XA Host" (93969, XApp A) and its table extensions 93986 (XApp B), 54151 (XApp C)
//   and 54171 (XApp D). Own objects 59250..59257.
// local object: the TableRelation of each field and the apps that modify it are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a field whose TableRelation two, three or four table
//   extensions of different apps set with modify(). A companion of the FieldRelationFieldNo*.al files in this folder.
// XApp B relates to Customer (18), XApp C to Item (27), XApp D to G/L Account (15) and this app to Bank Account (270), so the number tells whose
//   relation it is. C depends on B and D, this app on A, B and C; B and D do not depend on each other.
// Each cell reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// Measured on BC 27.5, 28.5 and 29.0 by CI: the eight tests before the Pair group. The field gets the first relation: that of the base field, or else
//   that of the app that comes first in dependency order. Ground before CI: modify() by one extension (FieldRelationFieldNoMoreShapes.al, FieldTable_Modify_*).
//   XApp B against XApp D (no dependency between them): XApp B comes first (bare_bd, bare_bdm and bare_bdcm give 18/0, Customer), although CI publishes
//   D before B; so the publish order is not the rule. The app name and the app id as text both put B first; these cells do not tell those apart.
//   Two extensions of this app (twoinone_mm): 59254 comes first (18/0, Customer). 59254 has the lower id, comes later in the file and has the later name.
// PREDICTED, not measured yet: the Pair group and the Many group after it. They tell apart the three rules twoinone_mm cannot: the lower object id,
//   the later place in this file and the later name. The extensions, in file order: 59251 "MD RelTwo Pair C" (Employee, 5200), 59250 "MD RelTwo Pair A"
//   (Resource, 156), 59252 "MD RelTwo Pair B" ("Salesperson/Purchaser", 13). The prediction is the lower object id, the rule twoinone_mm fits.
// Cells (56), by the name of the test FieldTable_<Group>; the comment of each test has the relations:
//   Bare         the base field has no relation; the name of the cell lists the apps that modify it (M: this app).
//   Vendor       the same, and the base field relates to Vendor.
//   Named        the base relation, or that of XApp B or XApp C, names the field.
//   Conditional  one or more of the relations is an if branch without an else, with a const or a filter condition.
//   Where        the relations have a where().
//   Same         two or three apps set the same relation, also the one the base field has.
//   Several      two table extensions of this app, alone and beside those of XApp B, C and D (five extensions).
//   Pair         two table extensions of this app, the pairs of 59250, 59251 and 59252 (predicted):
//                  IdSecondInFile  59250 and 59251: the lower id comes later in the file and has the earlier name.
//                  Control         59250 and 59252: the lower id comes first in the file and has the earlier name.
//                  IdLaterName     59251 and 59252: the lower id comes first in the file and has the later name.
//                Lower id predicts 156, 156, 5200; later in the file 156, 13, 13; later name 5200, 13, 5200; and each opposite rule the other one of the pair.
//   Many         the same three pairs beside XApp B, D and C (predicted: XApp B, 18/0, whichever pair). The pair relates to other tables than
//                Customer, so, unlike many_bdcmm, a relation of this app is told apart from that of XApp B.
//   One          only one app modifies the field: the control for the other groups, and modify() in another app than the table with a where() or a filter condition.
// Nothing is written and no row is read but those of the Field table.
// Not measured: which table a Validate or a lookup of these fields uses; two apps that do not depend on each other, other than B and D.
// BC versions: 27, 28, 29 by CI

table 59257 "MD RelTwo Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Group Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 59255 "MD RelTwo Main Ext" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Bare_BM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_CM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_DM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_BCM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_BDM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_DCM)
        {
            TableRelation = "Bank Account";
        }
        modify(Bare_BDCM)
        {
            TableRelation = "Bank Account";
        }
        modify(Vendor_CM)
        {
            TableRelation = "Bank Account";
        }
        modify(Vendor_BCM)
        {
            TableRelation = "Bank Account";
        }
        modify(Vendor_BDCM)
        {
            TableRelation = "Bank Account";
        }
        modify(Conditional_ConstThird)
        {
            TableRelation = if (Kind = const(A)) "Bank Account";
        }
        modify(Conditional_FilterThird)
        {
            TableRelation = if (Kind = filter(A)) "Bank Account";
        }
        modify(One_ThisApp)
        {
            TableRelation = "Bank Account";
        }
        modify(One_ThisAppWhere)
        {
            TableRelation = "Bank Account" where("Currency Code" = field(Grp));
        }
        modify(One_ThisAppOwnTable)
        {
            TableRelation = "MD RelTwo Own" where("Group Code" = field(Grp));
        }
        modify(One_ThisAppWhereOfVendor)
        {
            TableRelation = "MD RelTwo Own" where("Group Code" = field(Grp));
        }
        modify(One_ThisAppFilter)
        {
            TableRelation = if (Kind = filter(A)) "Bank Account";
        }
        modify(One_ThisAppFilterNamed)
        {
            TableRelation = if (Kind = filter(A)) "Bank Account"."No.";
        }
        modify(One_ThisAppFilterOfVendor)
        {
            TableRelation = if (Kind = filter(A)) "Bank Account";
        }
        modify(Same_BCM)
        {
            TableRelation = Customer;
        }
        modify(TwoInOne_MM)
        {
            TableRelation = "Bank Account";
        }
        modify(Many_BDCMM)
        {
            TableRelation = "Bank Account";
        }
    }
}

// A second table extension of this app on the same table: with 59255, two extensions of one app modify TwoInOne_MM and Many_BDCMM.
tableextension 59254 "MD RelTwo Main Ext Two" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(TwoInOne_MM)
        {
            TableRelation = Customer;
        }
        modify(Many_BDCMM)
        {
            TableRelation = Customer;
        }
    }
}

// The pairs of the Pair and Many groups. The file order (59251, 59250, 59252), the id order (59250, 59251, 59252) and the name order
// (A 59250, B 59252, C 59251) differ on purpose: do not reorder these three objects, renumber or rename them.
tableextension 59251 "MD RelTwo Pair C" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Pair_IdSecondInFile)
        {
            TableRelation = Employee;
        }
        modify(Pair_IdLaterName)
        {
            TableRelation = Employee;
        }
        modify(Many_IdSecondInFile)
        {
            TableRelation = Employee;
        }
        modify(Many_IdLaterName)
        {
            TableRelation = Employee;
        }
    }
}

tableextension 59250 "MD RelTwo Pair A" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Pair_IdSecondInFile)
        {
            TableRelation = Resource;
        }
        modify(Pair_Control)
        {
            TableRelation = Resource;
        }
        modify(Many_IdSecondInFile)
        {
            TableRelation = Resource;
        }
        modify(Many_Control)
        {
            TableRelation = Resource;
        }
    }
}

tableextension 59252 "MD RelTwo Pair B" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Pair_Control)
        {
            TableRelation = "Salesperson/Purchaser";
        }
        modify(Pair_IdLaterName)
        {
            TableRelation = "Salesperson/Purchaser";
        }
        modify(Many_Control)
        {
            TableRelation = "Salesperson/Purchaser";
        }
        modify(Many_IdLaterName)
        {
            TableRelation = "Salesperson/Purchaser";
        }
    }
}

codeunit 59256 "MD RelTwo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field, as RelationTableNo/RelationFieldNo.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(Database::"MD RelTwo XA Host", FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // BC: no relation; XApp B: Customer, XApp C: Item.
    // BM: no relation; XApp B: Customer, this app: "Bank Account".
    // CM: no relation; XApp C: Item, this app: "Bank Account".
    // DM: no relation; XApp D: "G/L Account", this app: "Bank Account".
    // DC: no relation; XApp D: "G/L Account", XApp C: Item.
    // BD: no relation; XApp B: Customer, XApp D: "G/L Account".
    // BCM: no relation; XApp B: Customer, XApp C: Item, this app: "Bank Account".
    // BDM: no relation; XApp B: Customer, XApp D: "G/L Account", this app: "Bank Account".
    // DCM: no relation; XApp D: "G/L Account", XApp C: Item, this app: "Bank Account".
    // BDCM: no relation; XApp B: Customer, XApp D: "G/L Account", XApp C: Item, this app: "Bank Account".
    [Test]
    procedure FieldTable_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'bare_bc', Row.FieldNo(Bare_BC));
        ObserveRelation(Observer, 'bare_bm', Row.FieldNo(Bare_BM));
        ObserveRelation(Observer, 'bare_cm', Row.FieldNo(Bare_CM));
        ObserveRelation(Observer, 'bare_dm', Row.FieldNo(Bare_DM));
        ObserveRelation(Observer, 'bare_dc', Row.FieldNo(Bare_DC));
        ObserveRelation(Observer, 'bare_bd', Row.FieldNo(Bare_BD));
        ObserveRelation(Observer, 'bare_bcm', Row.FieldNo(Bare_BCM));
        ObserveRelation(Observer, 'bare_bdm', Row.FieldNo(Bare_BDM));
        ObserveRelation(Observer, 'bare_dcm', Row.FieldNo(Bare_DCM));
        ObserveRelation(Observer, 'bare_bdcm', Row.FieldNo(Bare_BDCM));
        Observer.Expect('bare_bc', '18/0');
        Observer.Expect('bare_bm', '18/0');
        Observer.Expect('bare_cm', '27/0');
        Observer.Expect('bare_dm', '15/0');
        Observer.Expect('bare_dc', '15/0');
        Observer.Expect('bare_bd', '18/0');
        Observer.Expect('bare_bcm', '18/0');
        Observer.Expect('bare_bdm', '18/0');
        Observer.Expect('bare_dcm', '15/0');
        Observer.Expect('bare_bdcm', '18/0');
        Observer.Verify();
    end;

    // BC: Vendor; XApp B: Customer, XApp C: Item.
    // BD: Vendor; XApp B: Customer, XApp D: "G/L Account".
    // CM: Vendor; XApp C: Item, this app: "Bank Account".
    // BCM: Vendor; XApp B: Customer, XApp C: Item, this app: "Bank Account".
    // BDCM: Vendor; XApp B: Customer, XApp D: "G/L Account", XApp C: Item, this app: "Bank Account".
    [Test]
    procedure FieldTable_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'vendor_bc', Row.FieldNo(Vendor_BC));
        ObserveRelation(Observer, 'vendor_bd', Row.FieldNo(Vendor_BD));
        ObserveRelation(Observer, 'vendor_cm', Row.FieldNo(Vendor_CM));
        ObserveRelation(Observer, 'vendor_bcm', Row.FieldNo(Vendor_BCM));
        ObserveRelation(Observer, 'vendor_bdcm', Row.FieldNo(Vendor_BDCM));
        Observer.Expect('vendor_bc', '23/0');
        Observer.Expect('vendor_bd', '23/0');
        Observer.Expect('vendor_cm', '23/0');
        Observer.Expect('vendor_bcm', '23/0');
        Observer.Expect('vendor_bdcm', '23/0');
        Observer.Verify();
    end;

    // BaseNamed: Vendor."No."; XApp B: Customer, XApp C: Item.
    // FirstNamed: no relation; XApp B: Customer."No.", XApp C: Item.
    // SecondNamed: no relation; XApp B: Customer, XApp C: Item."No.".
    // BothNamed: no relation; XApp B: Customer."No.", XApp C: Item."No.".
    [Test]
    procedure FieldTable_Named()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'named_basenamed', Row.FieldNo(Named_BaseNamed));
        ObserveRelation(Observer, 'named_firstnamed', Row.FieldNo(Named_FirstNamed));
        ObserveRelation(Observer, 'named_secondnamed', Row.FieldNo(Named_SecondNamed));
        ObserveRelation(Observer, 'named_bothnamed', Row.FieldNo(Named_BothNamed));
        Observer.Expect('named_basenamed', '23/1');
        Observer.Expect('named_firstnamed', '18/1');
        Observer.Expect('named_secondnamed', '18/0');
        Observer.Expect('named_bothnamed', '18/1');
        Observer.Verify();
    end;

    // ConstFirst: no relation; XApp B: if (Kind = const(A)) Customer, XApp C: Item.
    // ConstSecond: no relation; XApp B: Customer, XApp C: if (Kind = const(A)) Item.
    // ConstBoth: no relation; XApp B: if (Kind = const(A)) Customer, XApp C: if (Kind = const(A)) Item.
    // ConstThird: no relation; XApp B: Customer, XApp C: Item, this app: if (Kind = const(A)) "Bank Account".
    // ConstSecondOfVendor: Vendor; XApp B: Customer, XApp C: if (Kind = const(A)) Item.
    // ConstBothOfVendor: Vendor; XApp B: if (Kind = const(A)) Customer, XApp C: if (Kind = const(A)) Item.
    // ConstBase: if (Kind = const(A)) Vendor; XApp B: Customer, XApp C: Item.
    // FilterFirst: no relation; XApp B: if (Kind = filter(A)) Customer, XApp C: Item.
    // FilterSecond: no relation; XApp B: Customer, XApp C: if (Kind = filter(A)) Item.
    // FilterBoth: no relation; XApp B: if (Kind = filter(A)) Customer, XApp C: if (Kind = filter(A)) Item.
    // FilterThird: no relation; XApp B: Customer, XApp C: Item, this app: if (Kind = filter(A)) "Bank Account".
    // FilterSecondOfVendor: Vendor; XApp B: Customer, XApp C: if (Kind = filter(A)) Item.
    // FilterBothOfVendor: Vendor; XApp B: if (Kind = filter(A)) Customer, XApp C: if (Kind = filter(A)) Item.
    // FilterBase: if (Kind = filter(A)) Vendor; XApp B: Customer, XApp C: Item.
    [Test]
    procedure FieldTable_Conditional()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'conditional_constfirst', Row.FieldNo(Conditional_ConstFirst));
        ObserveRelation(Observer, 'conditional_constsecond', Row.FieldNo(Conditional_ConstSecond));
        ObserveRelation(Observer, 'conditional_constboth', Row.FieldNo(Conditional_ConstBoth));
        ObserveRelation(Observer, 'conditional_constthird', Row.FieldNo(Conditional_ConstThird));
        ObserveRelation(Observer, 'conditional_constsecondofvendor', Row.FieldNo(Conditional_Const2ndOfVendor));
        ObserveRelation(Observer, 'conditional_constbothofvendor', Row.FieldNo(Conditional_ConstBothOfVendor));
        ObserveRelation(Observer, 'conditional_constbase', Row.FieldNo(Conditional_ConstBase));
        ObserveRelation(Observer, 'conditional_filterfirst', Row.FieldNo(Conditional_FilterFirst));
        ObserveRelation(Observer, 'conditional_filtersecond', Row.FieldNo(Conditional_FilterSecond));
        ObserveRelation(Observer, 'conditional_filterboth', Row.FieldNo(Conditional_FilterBoth));
        ObserveRelation(Observer, 'conditional_filterthird', Row.FieldNo(Conditional_FilterThird));
        ObserveRelation(Observer, 'conditional_filtersecondofvendor', Row.FieldNo(Conditional_Filter2ndOfVendor));
        ObserveRelation(Observer, 'conditional_filterbothofvendor', Row.FieldNo(Conditional_FilterBothOfVendor));
        ObserveRelation(Observer, 'conditional_filterbase', Row.FieldNo(Conditional_FilterBase));
        Observer.Expect('conditional_constfirst', '0/0');
        Observer.Expect('conditional_constsecond', '18/0');
        Observer.Expect('conditional_constboth', '0/0');
        Observer.Expect('conditional_constthird', '18/0');
        Observer.Expect('conditional_constsecondofvendor', '23/0');
        Observer.Expect('conditional_constbothofvendor', '23/0');
        Observer.Expect('conditional_constbase', '0/0');
        Observer.Expect('conditional_filterfirst', '0/0');
        Observer.Expect('conditional_filtersecond', '18/0');
        Observer.Expect('conditional_filterboth', '0/0');
        Observer.Expect('conditional_filterthird', '18/0');
        Observer.Expect('conditional_filtersecondofvendor', '23/0');
        Observer.Expect('conditional_filterbothofvendor', '23/0');
        Observer.Expect('conditional_filterbase', '0/0');
        Observer.Verify();
    end;

    // First: no relation; XApp B: Customer where("Currency Code" = field(Grp)), XApp C: Item.
    // Second: no relation; XApp B: Customer, XApp C: Item where("Item Category Code" = field(Grp)).
    // Both: no relation; XApp B: Customer where("Currency Code" = const('X')), XApp C: Item where("Item Category Code" = field(Grp)).
    // BothOfVendor: Vendor where("Currency Code" = field(Grp)); XApp B: Customer where("Currency Code" = const('X')), XApp C: Item where("Item Category Code" = field(Grp)).
    [Test]
    procedure FieldTable_Where()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'where_first', Row.FieldNo(Where_First));
        ObserveRelation(Observer, 'where_second', Row.FieldNo(Where_Second));
        ObserveRelation(Observer, 'where_both', Row.FieldNo(Where_Both));
        ObserveRelation(Observer, 'where_bothofvendor', Row.FieldNo(Where_BothOfVendor));
        Observer.Expect('where_first', '18/0');
        Observer.Expect('where_second', '18/0');
        Observer.Expect('where_both', '18/0');
        Observer.Expect('where_bothofvendor', '23/0');
        Observer.Verify();
    end;

    // XAppB: no relation; XApp B: Customer.
    // ThisApp: no relation; this app: "Bank Account".
    // ThisAppWhere: no relation; this app: "Bank Account" where("Currency Code" = field(Grp)).
    // ThisAppOwnTable: no relation; this app: "MD RelTwo Own" where("Group Code" = field(Grp)).
    // ThisAppWhereOfVendor: Vendor; this app: "MD RelTwo Own" where("Group Code" = field(Grp)).
    // ThisAppFilter: no relation; this app: if (Kind = filter(A)) "Bank Account".
    // ThisAppFilterNamed: no relation; this app: if (Kind = filter(A)) "Bank Account"."No.".
    // ThisAppFilterOfVendor: Vendor; this app: if (Kind = filter(A)) "Bank Account".
    [Test]
    procedure FieldTable_One()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'one_xappb', Row.FieldNo(One_XAppB));
        ObserveRelation(Observer, 'one_thisapp', Row.FieldNo(One_ThisApp));
        ObserveRelation(Observer, 'one_thisappwhere', Row.FieldNo(One_ThisAppWhere));
        ObserveRelation(Observer, 'one_thisappowntable', Row.FieldNo(One_ThisAppOwnTable));
        ObserveRelation(Observer, 'one_thisappwhereofvendor', Row.FieldNo(One_ThisAppWhereOfVendor));
        ObserveRelation(Observer, 'one_thisappfilter', Row.FieldNo(One_ThisAppFilter));
        ObserveRelation(Observer, 'one_thisappfilternamed', Row.FieldNo(One_ThisAppFilterNamed));
        ObserveRelation(Observer, 'one_thisappfilterofvendor', Row.FieldNo(One_ThisAppFilterOfVendor));
        Observer.Expect('one_xappb', '18/0');
        Observer.Expect('one_thisapp', '270/0');
        Observer.Expect('one_thisappwhere', '270/0');
        Observer.Expect('one_thisappowntable', '59257/0');
        Observer.Expect('one_thisappwhereofvendor', '23/0');
        Observer.Expect('one_thisappfilter', '0/0');
        Observer.Expect('one_thisappfilternamed', '0/0');
        Observer.Expect('one_thisappfilterofvendor', '23/0');
        Observer.Verify();
    end;

    // Same_BC: no relation; XApp B: Customer, XApp C: Customer.
    // Same_BCM: no relation; XApp B, XApp C and this app: Customer.
    // Same_VendorBC: Vendor; XApp B: Vendor, XApp C: Vendor.
    [Test]
    procedure FieldTable_Same()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'same_bc', Row.FieldNo(Same_BC));
        ObserveRelation(Observer, 'same_bcm', Row.FieldNo(Same_BCM));
        ObserveRelation(Observer, 'same_vendorbc', Row.FieldNo(Same_VendorBC));
        Observer.Expect('same_bc', '18/0');
        Observer.Expect('same_bcm', '18/0');
        Observer.Expect('same_vendorbc', '23/0');
        Observer.Verify();
    end;

    // TwoInOne_MM: no relation; this app's 59255: "Bank Account", this app's 59254: Customer.
    // Many_BDCMM: no relation; XApp B: Customer, XApp D: "G/L Account", XApp C: Item, this app's 59255: "Bank Account", 59254: Customer.
    [Test]
    procedure FieldTable_Several()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'twoinone_mm', Row.FieldNo(TwoInOne_MM));
        ObserveRelation(Observer, 'many_bdcmm', Row.FieldNo(Many_BDCMM));
        Observer.Expect('twoinone_mm', '18/0');
        Observer.Expect('many_bdcmm', '18/0');
        Observer.Verify();
    end;

    // PREDICTED, not measured yet.
    // IdSecondInFile: no relation; this app's 59251 (first in the file, name C): Employee, 59250 (second in the file, name A): Resource.
    // Control: no relation; this app's 59250 (first in the file, name A): Resource, 59252 (later in the file, name B): "Salesperson/Purchaser".
    // IdLaterName: no relation; this app's 59251 (first in the file, name C): Employee, 59252 (later in the file, name B): "Salesperson/Purchaser".
    [Test]
    procedure FieldTable_Pair()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'pair_idsecondinfile', Row.FieldNo(Pair_IdSecondInFile));
        ObserveRelation(Observer, 'pair_control', Row.FieldNo(Pair_Control));
        ObserveRelation(Observer, 'pair_idlatername', Row.FieldNo(Pair_IdLaterName));
        Observer.Expect('pair_idsecondinfile', '156/0');
        Observer.Expect('pair_control', '156/0');
        Observer.Expect('pair_idlatername', '5200/0');
        Observer.Verify();
    end;

    // PREDICTED, not measured yet. Each: no relation; XApp B: Customer, XApp D: "G/L Account", XApp C: Item, and the pair of the Pair cell of the same name.
    [Test]
    procedure FieldTable_Many()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MD RelTwo XA Host";
    begin
        ObserveRelation(Observer, 'many_idsecondinfile', Row.FieldNo(Many_IdSecondInFile));
        ObserveRelation(Observer, 'many_control', Row.FieldNo(Many_Control));
        ObserveRelation(Observer, 'many_idlatername', Row.FieldNo(Many_IdLaterName));
        Observer.Expect('many_idsecondinfile', '18/0');
        Observer.Expect('many_control', '18/0');
        Observer.Expect('many_idlatername', '18/0');
        Observer.Verify();
    end;
}
