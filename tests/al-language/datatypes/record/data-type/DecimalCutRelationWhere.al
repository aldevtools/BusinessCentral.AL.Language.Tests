// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: own objects 86960-86962; codeunit 74900 "DKV Values" (DecimalCutValues.al)
// local object: the cell needs a relation with a where clause on a Decimal field of the renamed table; ids were free on master and on the
//   open pull requests.
// Facts: a Rename reads a const or filter condition of a relation against the value the renamed variable holds, not the column: with 28
//   decimals (L) in the variable a constant of 20 (E) does not match, and a constant of 28 matches.
// Probe: measured on local BC 28.5 (standalone app).
// BC versions: 27+

table 86960 "DKVW Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Dc; Decimal) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 86961 "DKVW Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ConstCut; Code[20]) { TableRelation = "DKVW Parent"."Code" where(Dc = const(0.00000000001234567891)); }
        field(3; FilterCut; Code[20]) { TableRelation = "DKVW Parent"."Code" where(Dc = filter(0.00000000001234567891)); }
        field(4; AboveCut; Code[20]) { TableRelation = "DKVW Parent"."Code" where(Dc = filter(> 0.00000000001234567891)); }
        field(5; ConstLong; Code[20]) { TableRelation = "DKVW Parent"."Code" where(Dc = const(0.0000000000123456789199999999)); }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 86962 "DKVW Rename Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";

    local procedure Run(Reread: Boolean)
    var
        Parent: Record "DKVW Parent";
        Child: Record "DKVW Child";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Parent."Code" := 'OLD';
        Parent.Dc := V.L();
        Parent.Insert();
        Child.Id := 1;
        Child.ConstCut := 'OLD';
        Child.FilterCut := 'OLD';
        Child.AboveCut := 'OLD';
        Child.ConstLong := 'OLD';
        Child.Insert();
        if Reread then begin
            SelectLatestVersion();
            Parent.Get('OLD');
        end;
        Parent.Rename('NEW');
        Child.Get(1);
        Observer.Observe('const E', Child.ConstCut);
        Observer.Observe('filter E', Child.FilterCut);
        Observer.Observe('filter >E', Child.AboveCut);
        Observer.Observe('const L', Child.ConstLong);
    end;

    [Test]
    procedure Rename_WhereOnDecimal_VariableHoldsLongValue()
    begin
        Run(false);
        Observer.Expect('const E', 'OLD');
        Observer.Expect('filter E', 'OLD');
        Observer.Expect('filter >E', 'NEW');
        Observer.Expect('const L', 'NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_WhereOnDecimal_VariableReadAgain()
    begin
        Run(true);
        Observer.Expect('const E', 'NEW');
        Observer.Expect('filter E', 'NEW');
        Observer.Expect('filter >E', 'OLD');
        Observer.Expect('const L', 'OLD');
        Observer.Verify();
    end;
}
