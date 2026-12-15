// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "LT LM XA Setup" and "LT BW XA Base" (XApp A); "LT BW XB Master" and
//   "LT RAC XB Source" (XApp B). Own objects 74527..74534.
// local object: the source fields, the app that declares them and the app of the related table are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of a TableRelation that names a table and no field, for the
//   combinations of apps that had no cell yet: the app of the source table, the app that declares the field or the relation, and the app of
//   the related table. A companion of the FieldRelationFieldNo*.al files in this folder and of corpus pull requests 2274 and 2287.
// Each test reads one field with Record.Get on the Field table and asserts three readings:
//     <cell>_reltable    Field.RelationTableNo
//     <cell>_relfield    Field.RelationFieldNo
//     <cell>_database    Database::<related table>
//   The comment of each test has the first two, as RelationTableNo/RelationFieldNo.
// MEASURED in run 49539696717 (head 1d2d6fd8) on BC 27.5, 28.5 and 29.0, the same on the three: the related table and 0. Every value was
//   predicted before.
// Cells, by the name of the test FieldTable_<Group>_<Source>_<Target>:
//   Ext         a table extension of this app adds the field to a table of XApp A, Business Foundation or System Application. The target is
//               in the app of that table (Host), in this app (Own) or, for System Application, in Base Application. Ground: the same
//               on Salutation (Base Application) read 0 (pull request 2274).
//   Dependency  XApp B declares the field on its own table, onto a table of its own app, of Base Application and of XApp A. Ground: fields
//               that this app and Base Application declare.
//   Namespace   the related table named with its namespace, in a table extension of Salutation and of a table of XApp A. Ground: the
//               same field without the namespace.
//   Modify      a table extension of this app gives a Base Application field without a relation one with modify(), onto another Base
//               Application table. WEAK: no field was read whose table and target are both of one other app.
// Nothing is written and no row is read but those of the Field table.
// Not measured:
//   - a relation with a where(), a FlowFilter or a FlowField, or an Integer, Text or other source field, in these combinations;
//   - a field that System Application or Business Foundation declares; a field that a table extension of XApp B adds;
//   - modify() of a field of XApp A, Business Foundation or System Application, and modify() of a field that has a relation.
// BC versions: 27, 28, 29 by CI

table 74527 "MD RelApps Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 74528 "MD RelApps XApp A Ext" extends "LT LM XA Setup"
{
    fields
    {
        field(74527; "MD RelApps Host"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "LT BW XA Base";
        }
        field(74528; "MD RelApps Own"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelApps Own";
        }
        field(74529; "MD RelApps Ns"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Microsoft.Purchases.Vendor.Vendor;
        }
    }
}

tableextension 74529 "MD RelApps No. Series Rel. Ext" extends "No. Series Relationship"
{
    fields
    {
        field(74530; "MD RelApps Host"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "No. Series";
        }
        field(74531; "MD RelApps Own"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelApps Own";
        }
    }
}

tableextension 74530 "MD RelApps Ret. Policy Ext" extends "Retention Policy Setup"
{
    fields
    {
        field(74532; "MD RelApps Host"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Retention Period";
        }
        field(74533; "MD RelApps Own"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelApps Own";
        }
        field(74534; "MD RelApps Vendor"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
    }
}

tableextension 74531 "MD RelApps Salutation Ext" extends Salutation
{
    fields
    {
        field(74535; "MD RelApps Ns"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Microsoft.Purchases.Vendor.Vendor;
        }
    }
}

tableextension 74532 "MD RelApps Nonstock Item Ext" extends "Nonstock Item"
{
    fields
    {
        modify("Bar Code")
        {
            TableRelation = "Standard Text";
        }
    }
}

tableextension 74533 "MD RelApps Bank Account Ext" extends "Bank Account"
{
    fields
    {
        modify("Chain Name")
        {
            TableRelation = "Standard Text";
        }
    }
}

codeunit 74534 "MD RelApps Relation Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field: RelationTableNo, RelationFieldNo, and the number of the table the relation names.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer; RelatedTableNo: Integer)
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, FieldNo);
        Observer.Observe(Cell + '_reltable', Format(FieldRec.RelationTableNo));
        Observer.Observe(Cell + '_relfield', Format(FieldRec.RelationFieldNo));
        Observer.Observe(Cell + '_database', Format(RelatedTableNo));
    end;

    // Code[20], TableRelation = "LT BW XA Base" (XApp A, as the source table); a field of table extension 74528. Measured: 61101/0.
    [Test]
    procedure FieldTable_Ext_XAppA_Host()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'ext_xappa_host', Database::"LT LM XA Setup", Row.FieldNo("MD RelApps Host"), Database::"LT BW XA Base");
        Observer.Expect('ext_xappa_host_reltable', '61101');
        Observer.Expect('ext_xappa_host_relfield', '0');
        Observer.Expect('ext_xappa_host_database', '61101');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApps Own" (this app); a field of table extension 74528. Measured: 74527/0.
    [Test]
    procedure FieldTable_Ext_XAppA_Own()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'ext_xappa_own', Database::"LT LM XA Setup", Row.FieldNo("MD RelApps Own"), Database::"MD RelApps Own");
        Observer.Expect('ext_xappa_own_reltable', '74527');
        Observer.Expect('ext_xappa_own_relfield', '0');
        Observer.Expect('ext_xappa_own_database', '74527');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "No. Series" (Business Foundation, as the source table); a field of table extension 74529. Measured: 308/0.
    [Test]
    procedure FieldTable_Ext_BusinessFoundation_Host()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "No. Series Relationship";
    begin
        ObserveRelation(Observer, 'ext_businessfoundation_host', Database::"No. Series Relationship", Row.FieldNo("MD RelApps Host"), Database::"No. Series");
        Observer.Expect('ext_businessfoundation_host_reltable', '308');
        Observer.Expect('ext_businessfoundation_host_relfield', '0');
        Observer.Expect('ext_businessfoundation_host_database', '308');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApps Own" (this app); a field of table extension 74529. Measured: 74527/0.
    [Test]
    procedure FieldTable_Ext_BusinessFoundation_Own()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "No. Series Relationship";
    begin
        ObserveRelation(Observer, 'ext_businessfoundation_own', Database::"No. Series Relationship", Row.FieldNo("MD RelApps Own"), Database::"MD RelApps Own");
        Observer.Expect('ext_businessfoundation_own_reltable', '74527');
        Observer.Expect('ext_businessfoundation_own_relfield', '0');
        Observer.Expect('ext_businessfoundation_own_database', '74527');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Retention Period" (System Application, as the source table); a field of table extension 74530. Measured: 3900/0.
    [Test]
    procedure FieldTable_Ext_SystemApp_Host()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Retention Policy Setup";
    begin
        ObserveRelation(Observer, 'ext_systemapp_host', Database::"Retention Policy Setup", Row.FieldNo("MD RelApps Host"), Database::"Retention Period");
        Observer.Expect('ext_systemapp_host_reltable', '3900');
        Observer.Expect('ext_systemapp_host_relfield', '0');
        Observer.Expect('ext_systemapp_host_database', '3900');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "MD RelApps Own" (this app); a field of table extension 74530. Measured: 74527/0.
    [Test]
    procedure FieldTable_Ext_SystemApp_Own()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Retention Policy Setup";
    begin
        ObserveRelation(Observer, 'ext_systemapp_own', Database::"Retention Policy Setup", Row.FieldNo("MD RelApps Own"), Database::"MD RelApps Own");
        Observer.Expect('ext_systemapp_own_reltable', '74527');
        Observer.Expect('ext_systemapp_own_relfield', '0');
        Observer.Expect('ext_systemapp_own_database', '74527');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application); a field of table extension 74530. Measured: 23/0.
    [Test]
    procedure FieldTable_Ext_SystemApp_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Retention Policy Setup";
    begin
        ObserveRelation(Observer, 'ext_systemapp_vendor', Database::"Retention Policy Setup", Row.FieldNo("MD RelApps Vendor"), Database::Vendor);
        Observer.Expect('ext_systemapp_vendor_reltable', '23');
        Observer.Expect('ext_systemapp_vendor_relfield', '0');
        Observer.Expect('ext_systemapp_vendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT BW XB Master" (XApp B); XApp B declares the field. Measured: 61110/0.
    [Test]
    procedure FieldTable_Dependency_XAppB_OwnApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RAC XB Source";
    begin
        ObserveRelation(Observer, 'dependency_xappb_ownapp', Database::"LT RAC XB Source", Row.FieldNo(OntoOwnApp), Database::"LT BW XB Master");
        Observer.Expect('dependency_xappb_ownapp_reltable', '61110');
        Observer.Expect('dependency_xappb_ownapp_relfield', '0');
        Observer.Expect('dependency_xappb_ownapp_database', '61110');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Vendor (Base Application); XApp B declares the field. Measured: 23/0.
    [Test]
    procedure FieldTable_Dependency_XAppB_BaseApp()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RAC XB Source";
    begin
        ObserveRelation(Observer, 'dependency_xappb_baseapp', Database::"LT RAC XB Source", Row.FieldNo(OntoBaseApp), Database::Vendor);
        Observer.Expect('dependency_xappb_baseapp_reltable', '23');
        Observer.Expect('dependency_xappb_baseapp_relfield', '0');
        Observer.Expect('dependency_xappb_baseapp_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "LT BW XA Base" (XApp A); XApp B declares the field. Measured: 61101/0.
    [Test]
    procedure FieldTable_Dependency_XAppB_XAppA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RAC XB Source";
    begin
        ObserveRelation(Observer, 'dependency_xappb_xappa', Database::"LT RAC XB Source", Row.FieldNo(OntoXAppA), Database::"LT BW XA Base");
        Observer.Expect('dependency_xappb_xappa_reltable', '61101');
        Observer.Expect('dependency_xappb_xappa_relfield', '0');
        Observer.Expect('dependency_xappb_xappa_database', '61101');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Microsoft.Purchases.Vendor.Vendor (Base Application); a field of table extension 74531. Measured: 23/0.
    [Test]
    procedure FieldTable_Namespace_Salutation_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record Salutation;
    begin
        ObserveRelation(Observer, 'namespace_salutation_vendor', Database::Salutation, Row.FieldNo("MD RelApps Ns"), Database::Microsoft.Purchases.Vendor.Vendor);
        Observer.Expect('namespace_salutation_vendor_reltable', '23');
        Observer.Expect('namespace_salutation_vendor_relfield', '0');
        Observer.Expect('namespace_salutation_vendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = Microsoft.Purchases.Vendor.Vendor (Base Application); a field of table extension 74528. Measured: 23/0.
    [Test]
    procedure FieldTable_Namespace_XAppA_Vendor()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT LM XA Setup";
    begin
        ObserveRelation(Observer, 'namespace_xappa_vendor', Database::"LT LM XA Setup", Row.FieldNo("MD RelApps Ns"), Database::Microsoft.Purchases.Vendor.Vendor);
        Observer.Expect('namespace_xappa_vendor_reltable', '23');
        Observer.Expect('namespace_xappa_vendor_relfield', '0');
        Observer.Expect('namespace_xappa_vendor_database', '23');
        Observer.Verify();
    end;

    // Code[20], TableRelation = "Standard Text" (Base Application, as the source table); set with modify(); the table itself has no relation. Measured: 7/0.
    [Test]
    procedure FieldTable_Modify_BaseApp_SameLength()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Nonstock Item";
    begin
        ObserveRelation(Observer, 'modify_baseapp_samelength', Database::"Nonstock Item", Row.FieldNo("Bar Code"), Database::"Standard Text");
        Observer.Expect('modify_baseapp_samelength_reltable', '7');
        Observer.Expect('modify_baseapp_samelength_relfield', '0');
        Observer.Expect('modify_baseapp_samelength_database', '7');
        Observer.Verify();
    end;

    // Code[10], TableRelation = "Standard Text" (Base Application, as the source table); set with modify(); the table itself has no relation. Measured: 7/0.
    [Test]
    procedure FieldTable_Modify_BaseApp_OtherLength()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Bank Account";
    begin
        ObserveRelation(Observer, 'modify_baseapp_otherlength', Database::"Bank Account", Row.FieldNo("Chain Name"), Database::"Standard Text");
        Observer.Expect('modify_baseapp_otherlength_reltable', '7');
        Observer.Expect('modify_baseapp_otherlength_relfield', '0');
        Observer.Expect('modify_baseapp_otherlength_database', '7');
        Observer.Verify();
    end;
}
