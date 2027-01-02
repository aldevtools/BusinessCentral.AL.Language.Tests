// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// Scope: in-scope
// Fixtures used: LT CDS Subtype Thing (table 73002), LT CRM Subtype Thing (table 73003), LT CDS Subtype Driver (table 73004),
//                LT CDS Subtype Page (page 73000)
// BC versions: 27.5+
//
// AllObjWithCaption."Object Subtype" of a table with TableType = CDS is 'CRM', the same text as for a table with
// TableType = CRM. Measured: the Table row, the TableData row, a temporary copy, TransferFields, a filter on the copy,
// lookup/max/min FlowFields and a page control. No query is measured here: a query over this table raises at Open.

table 73002 "LT CDS Subtype Thing"
{
    TableType = CDS;
    ExternalName = 'lt_cdssubtypething';

    fields
    {
        field(1; Id; Guid) { ExternalName = 'lt_cdssubtypethingid'; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 73003 "LT CRM Subtype Thing"
{
    TableType = CRM;
    ExternalName = 'lt_crmsubtypething';

    fields
    {
        field(1; Id; Guid) { ExternalName = 'lt_crmsubtypethingid'; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 73004 "LT CDS Subtype Driver"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; "Table ID"; Integer) { }
        field(3; "Looked Up"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(AllObjWithCaption."Object Subtype" where("Object Type" = const(Table), "Object ID" = field("Table ID")));
        }
        field(4; "Largest"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = max(AllObjWithCaption."Object Subtype" where("Object Type" = const(Table), "Object ID" = field("Table ID")));
        }
        field(5; "Smallest"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = min(AllObjWithCaption."Object Subtype" where("Object Type" = const(Table), "Object ID" = field("Table ID")));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 73000 "LT CDS Subtype Page"
{
    PageType = List;
    SourceTable = AllObjWithCaption;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Subtype; Rec."Object Subtype") { }
            }
        }
    }
}

codeunit 73000 "LT CDS Object Subtype Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Add(No: Integer; TableId: Integer)
    var
        Driver: Record "LT CDS Subtype Driver";
    begin
        Driver."No." := No;
        Driver."Table ID" := TableId;
        Driver.Insert();
    end;

    local procedure CheckFlowFields(TableId: Integer; Expected: Text)
    var
        Driver: Record "LT CDS Subtype Driver";
    begin
        Driver.DeleteAll();
        Add(1, TableId);
        Driver.Get(1);
        Driver.CalcFields("Looked Up", Largest, Smallest);
        Assert.AreEqual(Expected, Driver."Looked Up", 'lookup FlowField');
        Assert.AreEqual(Expected, Driver.Largest, 'max FlowField');
        Assert.AreEqual(Expected, Driver.Smallest, 'min FlowField');
    end;

    [Test]
    procedure CdsTable_TableRowAndTableDataRow_SubtypeIsCRM()
    var
        Obj: Record AllObjWithCaption;
    begin
        // CLAIM: The Table row and the TableData row of a CDS table hold 'CRM' in Object Subtype.
        Obj.Get(Obj."Object Type"::Table, Database::"LT CDS Subtype Thing");
        Assert.AreEqual('CRM', Obj."Object Subtype", 'Table row');
        Obj.Get(Obj."Object Type"::TableData, Database::"LT CDS Subtype Thing");
        Assert.AreEqual('CRM', Obj."Object Subtype", 'TableData row');
    end;

    [Test]
    procedure CdsTable_TemporaryCopyAndTransferFields_KeepCRM()
    var
        Obj: Record AllObjWithCaption;
        TempObj: Record AllObjWithCaption temporary;
        TempMoved: Record AllObjWithCaption temporary;
    begin
        // CLAIM: A temporary copy and a TransferFields copy of the row hold 'CRM', and a filter 'CRM' on the copy finds it.
        Obj.Get(Obj."Object Type"::Table, Database::"LT CDS Subtype Thing");
        TempObj := Obj;
        TempObj.Insert();
        Clear(TempObj);
        TempObj.FindFirst();
        Assert.AreEqual('CRM', TempObj."Object Subtype", 'temporary copy');

        TempMoved.TransferFields(Obj);
        TempMoved.Insert();
        TempMoved.SetRange("Object Subtype", 'CRM');
        Assert.AreEqual(1, TempMoved.Count(), 'rows with the filter CRM');
        TempMoved.FindFirst();
        Assert.AreEqual('CRM', TempMoved."Object Subtype", 'TransferFields copy');
    end;

    [Test]
    procedure CdsTable_FlowFields_GiveCRM()
    begin
        // CLAIM: lookup, max and min FlowFields over Object Subtype of a CDS table give 'CRM'.
        CheckFlowFields(Database::"LT CDS Subtype Thing", 'CRM');
    end;

    [Test]
    procedure CrmAndNormalTable_FlowFields_GiveCRMAndNormal()
    begin
        // CLAIM: The same FlowFields give 'CRM' for a CRM table and 'Normal' for a normal table.
        CheckFlowFields(Database::"LT CRM Subtype Thing", 'CRM');
        CheckFlowFields(Database::"LT CDS Subtype Driver", 'Normal');
    end;

    [Test]
    procedure CdsTable_PageControl_ShowsCRM()
    var
        Obj: Record AllObjWithCaption;
        SubtypePage: TestPage "LT CDS Subtype Page";
    begin
        // CLAIM: A page control bound to Object Subtype shows 'CRM' for the row of a CDS table.
        SubtypePage.OpenView();
        SubtypePage.Filter.SetFilter("Object Type", Format(Obj."Object Type"::Table));
        SubtypePage.Filter.SetFilter("Object ID", Format(Database::"LT CDS Subtype Thing", 0, 9));
        SubtypePage.First();
        Assert.AreEqual('CRM', SubtypePage.Subtype.Value(), 'page control');
        SubtypePage.Close();
    end;
}
