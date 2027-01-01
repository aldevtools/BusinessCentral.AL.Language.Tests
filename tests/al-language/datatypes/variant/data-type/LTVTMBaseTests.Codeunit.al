// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LTVTMObjects.al (table 96950, codeunit 96951), and the objects of this file
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): a protected Variant variable of a base page or base table that an extension reads or sets
//   moves a temporary record as any other Variant does. A ternary with one Variant arm is a Variant: whichever arm is taken,
//   its temporary record keeps its table. A ternary of two records is a record: the Variant gets an empty table.
// BC versions: 27 - 29

table 96953 "LT VTM Base Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    protected var
        TableVariant: Variant;

    procedure SetIt(P: Variant)
    begin
        TableVariant := P;
    end;
}

tableextension 96950 "LT VTM Base Table Ext" extends "LT VTM Base Table"
{
    procedure ReadOwn(): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := TableVariant;
        exit(O.N(V));
    end;

    procedure ReadOther(var Other: Record "LT VTM Base Table"): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := Other.TableVariant;
        exit(O.N(V));
    end;
}

page 96951 "LT VTM Base Page"
{
    PageType = Card;

    protected var
        PageVariant: Variant;
        PageArray: array[2] of Variant;

    procedure SetIt(P: Variant)
    begin
        PageVariant := P;
        PageArray[2] := P;
    end;

    procedure SetAssigned()
    var
        Tmp: Record "LT VTM Row" temporary;
    begin
        Tmp.Insert();
        PageVariant := Tmp;
    end;

    procedure BaseRows(): Text
    var
        O: Codeunit "LT VTM Obs";
    begin
        exit(O.N(PageVariant));
    end;
}

pageextension 96950 "LT VTM Base Page Ext" extends "LT VTM Base Page"
{
    protected var
        ExtVariant: Variant;

    procedure ReadBase(): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := PageVariant;
        exit(O.N(V));
    end;

    procedure ReadBaseElement(): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := PageArray[2];
        exit(O.N(V));
    end;

    procedure ReadBaseThenInsert(): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := PageVariant;
        O.Ins(V, 77);
        exit('V=' + O.N(V) + ' base=' + BaseRows());
    end;

    procedure WriteBase(P: Variant): Text
    begin
        PageVariant := P;
        exit(BaseRows());
    end;

    procedure ResultOfBase(): Variant
    begin
        exit(PageVariant);
    end;

    procedure ByValueOfBase(): Text
    var
        O: Codeunit "LT VTM Obs";
    begin
        exit(O.N(PageVariant));
    end;

    procedure SetExt(P: Variant)
    begin
        ExtVariant := P;
    end;
}

pageextension 96951 "LT VTM Base Page Ext 2" extends "LT VTM Base Page"
{
    procedure ReadOtherExtension(): Text
    var
        O: Codeunit "LT VTM Obs";
        V: Variant;
    begin
        V := ExtVariant;
        exit(O.N(V));
    end;
}

codeunit 96112 "LT VTM Base Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        O: Codeunit "LT VTM Obs";

    [Test]
    procedure PageVariantReadInExtension()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        BasePage: Page "LT VTM Base Page";
    begin
        Fill(Tmp);
        BasePage.SetIt(Tmp);
        Observer.Observe('assigned_to_local', BasePage.ReadBase());
        Observer.Observe('array_element', BasePage.ReadBaseElement());
        Observer.Observe('by_value', BasePage.ByValueOfBase());
        Observer.Observe('result', O.N(BasePage.ResultOfBase()));
        Observer.Observe('insert', BasePage.ReadBaseThenInsert());
        Observer.Observe('source', Format(Tmp.Count()));
        Observer.Expect('assigned_to_local', '3');
        Observer.Expect('array_element', '3');
        Observer.Expect('by_value', '3');
        Observer.Expect('result', '3');
        Observer.Expect('insert', 'V=4 base=4');
        Observer.Expect('source', '4');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariantSetInExtension()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        BasePage: Page "LT VTM Base Page";
    begin
        Fill(Tmp);
        Observer.Observe('base_rows', BasePage.WriteBase(Tmp));
        Observer.Expect('base_rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure AssignedPageVariantReadInExtension()
    var
        Observer: Codeunit "Probe Observer";
        BasePage: Page "LT VTM Base Page";
    begin
        BasePage.SetAssigned();
        Observer.Observe('insert', BasePage.ReadBaseThenInsert());
        Observer.Expect('insert', 'V=0 base=0');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionVariantReadInOtherExtension()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        BasePage: Page "LT VTM Base Page";
    begin
        Fill(Tmp);
        BasePage.SetExt(Tmp);
        Observer.Observe('rows', BasePage.ReadOtherExtension());
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure TableVariantReadInExtension()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        Holder: Record "LT VTM Base Table";
        Reader: Record "LT VTM Base Table";
    begin
        Fill(Tmp);
        Holder.SetIt(Tmp);
        Observer.Observe('own', Holder.ReadOwn());
        Observer.Observe('other_record', Reader.ReadOther(Holder));
        Observer.Expect('own', '3');
        Observer.Expect('other_record', '3');
        Observer.Verify();
    end;

    [Test]
    procedure TernaryWithOneVariantArm()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        Tmp2: Record "LT VTM Row" temporary;
        Tmp3: Record "LT VTM Row" temporary;
    begin
        Fill(Tmp);
        Fill(Tmp2);
        Fill(Tmp3);
        Observer.Observe('constant_arm_not_taken', TernaryConstant(Tmp));
        Observer.Observe('record_arm_not_taken', TernaryRecord(Tmp2, true));
        Observer.Observe('record_arm_taken', TernaryRecord(Tmp3, false));
        Observer.Expect('constant_arm_not_taken', 'V=4 P=4');
        Observer.Expect('record_arm_not_taken', 'V=4 P=4 own=1');
        Observer.Expect('record_arm_taken', 'V=2 P=3 own=2');
        Observer.Verify();
    end;

    [Test]
    procedure TernaryOfAssignedVariantAndOfTwoRecords()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        TmpOther: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        W := Tmp;
        O.Ins(W, 1);
        V := W.IsRecord() ? W : 5;
        Observer.Observe('assigned', 'W=' + O.N(W) + ' V=' + O.N(V));
        Fill(Tmp);
        V := Tmp.IsTemporary() ? Tmp : TmpOther;
        Observer.Observe('two_records', 'V=' + O.N(V) + ' A=' + Format(Tmp.Count()));
        Observer.Expect('assigned', 'W=0 V=0');
        Observer.Expect('two_records', 'V=0 A=3');
        Observer.Verify();
    end;

    local procedure TernaryConstant(P: Variant): Text
    var
        V: Variant;
    begin
        V := P.IsRecord() ? P : 5;
        O.Ins(V, 77);
        exit('V=' + O.N(V) + ' P=' + O.N(P));
    end;

    local procedure TernaryRecord(P: Variant; Take: Boolean): Text
    var
        TmpOwn: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        TmpOwn.Id := 1;
        TmpOwn.Insert();
        V := Take ? P : TmpOwn;
        O.Ins(V, 77);
        exit('V=' + O.N(V) + ' P=' + O.N(P) + ' own=' + Format(TmpOwn.Count()));
    end;

    local procedure Fill(var Tmp: Record "LT VTM Row" temporary)
    var
        i: Integer;
    begin
        for i := 1 to 3 do begin
            Tmp.Id := i;
            Tmp.Insert();
        end;
    end;
}
