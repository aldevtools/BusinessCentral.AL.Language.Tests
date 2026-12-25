// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "R296 XA *" tables (50600..50605, XApp A, RelationCellsXa.al). Own
//   objects: tables 50606..50609 and 50614, 50615 (FieldRelationFieldNoFlowFormulas.al), tableextension 50600
//   (FieldRelationFieldNoModifyWhere.al) and this codeunit 50600.
// local object: the source fields, their CalcFormula, Editable and TableRelation, and the table extension's modify() are what is measured.
// Probe (AL Runner issue 10396): Field.RelationTableNo/RelationFieldNo, given as "table/field", of
//   - a FlowField with a TableRelation that names a table and no field: count, -count, sum, -sum, exist, -exist, average, min, max,
//     lookup and no CalcFormula at all; Editable true (..true) and false (..false); related table of this app (own..) and of XApp A (base..);
//   - a field of XApp A that this app's modify() gives a relation (gives_) or adds one to (adds_, the field has a relation onto
//     "R296 XA Code20Key"), related table of this app (abab) or of XApp A (aaab), with no where(), const, field, filter, two and three
//     conditions, and in an `if` branch without and with where().
// Measured: every FlowField cell reads the related table and 0; every "adds" cell reads the base relation's table and 0; every "gives"
//   cell reads the added table and 0, except the two `if` shapes, which read 0/0.
// Not measured: FlowFields inside table extensions; other source and key types per formula; where() on the FlowField's relation
//   (FieldRelationFieldNoFlowFields.al measures lookup); modify() by more than one app (FieldRelationFieldNoModifyTwoApps.al); a base relation with a where() or `if`; else branches.
// BC versions: 27, 28, 29 (measured locally on 28.5; 27 and 29 by the CI run)

codeunit 50600 "R296 Cells Tests"
{
    Subtype = Test;

    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(TableNo, FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // The object ids that the other tests' values name.
    [Test]
    procedure Ids()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('intkey', Format(Database::"R296 IntKey"));
        Observer.Observe('code20key', Format(Database::"R296 Code20Key"));
        Observer.Observe('xaintkey', Format(Database::"R296 XA IntKey"));
        Observer.Observe('xacode20key', Format(Database::"R296 XA Code20Key"));
        Observer.Observe('xaother', Format(Database::"R296 XA Other"));
        Observer.Expect('intkey', '50606');
        Observer.Expect('code20key', '50607');
        Observer.Expect('xaintkey', '50602');
        Observer.Expect('xacode20key', '50603');
        Observer.Expect('xaother', '50601');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Count()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'count_owntrue', Database::"R296 Flow Source", 10);
        ObserveRelation(Observer, 'count_ownfalse', Database::"R296 Flow Source", 11);
        ObserveRelation(Observer, 'count_basetrue', Database::"R296 Flow Source", 12);
        ObserveRelation(Observer, 'count_basefalse', Database::"R296 Flow Source", 13);
        ObserveRelation(Observer, 'negcount_owntrue', Database::"R296 Flow Source", 20);
        ObserveRelation(Observer, 'negcount_ownfalse', Database::"R296 Flow Source", 21);
        ObserveRelation(Observer, 'negcount_basetrue', Database::"R296 Flow Source", 22);
        ObserveRelation(Observer, 'negcount_basefalse', Database::"R296 Flow Source", 23);
        ObserveRelation(Observer, 'sumint_owntrue', Database::"R296 Flow Source", 30);
        ObserveRelation(Observer, 'sumint_ownfalse', Database::"R296 Flow Source", 31);
        ObserveRelation(Observer, 'sumint_basetrue', Database::"R296 Flow Source", 32);
        ObserveRelation(Observer, 'sumint_basefalse', Database::"R296 Flow Source", 33);
        ObserveRelation(Observer, 'negsumint_owntrue', Database::"R296 Flow Source", 40);
        ObserveRelation(Observer, 'negsumint_ownfalse', Database::"R296 Flow Source", 41);
        ObserveRelation(Observer, 'negsumint_basetrue', Database::"R296 Flow Source", 42);
        ObserveRelation(Observer, 'negsumint_basefalse', Database::"R296 Flow Source", 43);
        Observer.Expect('count_owntrue', '50606/0');
        Observer.Expect('count_ownfalse', '50606/0');
        Observer.Expect('count_basetrue', '50602/0');
        Observer.Expect('count_basefalse', '50602/0');
        Observer.Expect('negcount_owntrue', '50606/0');
        Observer.Expect('negcount_ownfalse', '50606/0');
        Observer.Expect('negcount_basetrue', '50602/0');
        Observer.Expect('negcount_basefalse', '50602/0');
        Observer.Expect('sumint_owntrue', '50606/0');
        Observer.Expect('sumint_ownfalse', '50606/0');
        Observer.Expect('sumint_basetrue', '50602/0');
        Observer.Expect('sumint_basefalse', '50602/0');
        Observer.Expect('negsumint_owntrue', '50606/0');
        Observer.Expect('negsumint_ownfalse', '50606/0');
        Observer.Expect('negsumint_basetrue', '50602/0');
        Observer.Expect('negsumint_basefalse', '50602/0');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Sum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'sumdec_owntrue', Database::"R296 Flow Source", 50);
        ObserveRelation(Observer, 'sumdec_ownfalse', Database::"R296 Flow Source", 51);
        ObserveRelation(Observer, 'sumdec_basetrue', Database::"R296 Flow Source", 52);
        ObserveRelation(Observer, 'sumdec_basefalse', Database::"R296 Flow Source", 53);
        ObserveRelation(Observer, 'exist_owntrue', Database::"R296 Flow Source", 60);
        ObserveRelation(Observer, 'exist_ownfalse', Database::"R296 Flow Source", 61);
        ObserveRelation(Observer, 'exist_basetrue', Database::"R296 Flow Source", 62);
        ObserveRelation(Observer, 'exist_basefalse', Database::"R296 Flow Source", 63);
        ObserveRelation(Observer, 'negexist_owntrue', Database::"R296 Flow Source", 70);
        ObserveRelation(Observer, 'negexist_ownfalse', Database::"R296 Flow Source", 71);
        ObserveRelation(Observer, 'negexist_basetrue', Database::"R296 Flow Source", 72);
        ObserveRelation(Observer, 'negexist_basefalse', Database::"R296 Flow Source", 73);
        ObserveRelation(Observer, 'avgdec_owntrue', Database::"R296 Flow Source", 80);
        ObserveRelation(Observer, 'avgdec_ownfalse', Database::"R296 Flow Source", 81);
        ObserveRelation(Observer, 'avgdec_basetrue', Database::"R296 Flow Source", 82);
        ObserveRelation(Observer, 'avgdec_basefalse', Database::"R296 Flow Source", 83);
        Observer.Expect('sumdec_owntrue', '50608/0');
        Observer.Expect('sumdec_ownfalse', '50608/0');
        Observer.Expect('sumdec_basetrue', '50604/0');
        Observer.Expect('sumdec_basefalse', '50604/0');
        Observer.Expect('exist_owntrue', '50609/0');
        Observer.Expect('exist_ownfalse', '50609/0');
        Observer.Expect('exist_basetrue', '50605/0');
        Observer.Expect('exist_basefalse', '50605/0');
        Observer.Expect('negexist_owntrue', '50609/0');
        Observer.Expect('negexist_ownfalse', '50609/0');
        Observer.Expect('negexist_basetrue', '50605/0');
        Observer.Expect('negexist_basefalse', '50605/0');
        Observer.Expect('avgdec_owntrue', '50608/0');
        Observer.Expect('avgdec_ownfalse', '50608/0');
        Observer.Expect('avgdec_basetrue', '50604/0');
        Observer.Expect('avgdec_basefalse', '50604/0');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_MinMax()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'minint_owntrue', Database::"R296 Flow Source", 90);
        ObserveRelation(Observer, 'minint_ownfalse', Database::"R296 Flow Source", 91);
        ObserveRelation(Observer, 'minint_basetrue', Database::"R296 Flow Source", 92);
        ObserveRelation(Observer, 'minint_basefalse', Database::"R296 Flow Source", 93);
        ObserveRelation(Observer, 'maxint_owntrue', Database::"R296 Flow Source", 100);
        ObserveRelation(Observer, 'maxint_ownfalse', Database::"R296 Flow Source", 101);
        ObserveRelation(Observer, 'maxint_basetrue', Database::"R296 Flow Source", 102);
        ObserveRelation(Observer, 'maxint_basefalse', Database::"R296 Flow Source", 103);
        ObserveRelation(Observer, 'mincode_owntrue', Database::"R296 Flow Source", 110);
        ObserveRelation(Observer, 'mincode_ownfalse', Database::"R296 Flow Source", 111);
        ObserveRelation(Observer, 'mincode_basetrue', Database::"R296 Flow Source", 112);
        ObserveRelation(Observer, 'mincode_basefalse', Database::"R296 Flow Source", 113);
        ObserveRelation(Observer, 'maxcode_owntrue', Database::"R296 Flow Source", 120);
        ObserveRelation(Observer, 'maxcode_ownfalse', Database::"R296 Flow Source", 121);
        ObserveRelation(Observer, 'maxcode_basetrue', Database::"R296 Flow Source", 122);
        ObserveRelation(Observer, 'maxcode_basefalse', Database::"R296 Flow Source", 123);
        Observer.Expect('minint_owntrue', '50606/0');
        Observer.Expect('minint_ownfalse', '50606/0');
        Observer.Expect('minint_basetrue', '50602/0');
        Observer.Expect('minint_basefalse', '50602/0');
        Observer.Expect('maxint_owntrue', '50606/0');
        Observer.Expect('maxint_ownfalse', '50606/0');
        Observer.Expect('maxint_basetrue', '50602/0');
        Observer.Expect('maxint_basefalse', '50602/0');
        Observer.Expect('mincode_owntrue', '50607/0');
        Observer.Expect('mincode_ownfalse', '50607/0');
        Observer.Expect('mincode_basetrue', '50603/0');
        Observer.Expect('mincode_basefalse', '50603/0');
        Observer.Expect('maxcode_owntrue', '50607/0');
        Observer.Expect('maxcode_ownfalse', '50607/0');
        Observer.Expect('maxcode_basetrue', '50603/0');
        Observer.Expect('maxcode_basefalse', '50603/0');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Lookup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'lookupint_owntrue', Database::"R296 Flow Source", 130);
        ObserveRelation(Observer, 'lookupint_ownfalse', Database::"R296 Flow Source", 131);
        ObserveRelation(Observer, 'lookupint_basetrue', Database::"R296 Flow Source", 132);
        ObserveRelation(Observer, 'lookupint_basefalse', Database::"R296 Flow Source", 133);
        ObserveRelation(Observer, 'lookupcode_owntrue', Database::"R296 Flow Source", 140);
        ObserveRelation(Observer, 'lookupcode_ownfalse', Database::"R296 Flow Source", 141);
        ObserveRelation(Observer, 'lookupcode_basetrue', Database::"R296 Flow Source", 142);
        ObserveRelation(Observer, 'lookupcode_basefalse', Database::"R296 Flow Source", 143);
        ObserveRelation(Observer, 'noneint_owntrue', Database::"R296 Flow Source", 150);
        ObserveRelation(Observer, 'noneint_ownfalse', Database::"R296 Flow Source", 151);
        ObserveRelation(Observer, 'noneint_basetrue', Database::"R296 Flow Source", 152);
        ObserveRelation(Observer, 'noneint_basefalse', Database::"R296 Flow Source", 153);
        ObserveRelation(Observer, 'nonecode_owntrue', Database::"R296 Flow Source", 160);
        ObserveRelation(Observer, 'nonecode_ownfalse', Database::"R296 Flow Source", 161);
        ObserveRelation(Observer, 'nonecode_basetrue', Database::"R296 Flow Source", 162);
        ObserveRelation(Observer, 'nonecode_basefalse', Database::"R296 Flow Source", 163);
        Observer.Expect('lookupint_owntrue', '50606/0');
        Observer.Expect('lookupint_ownfalse', '50606/0');
        Observer.Expect('lookupint_basetrue', '50602/0');
        Observer.Expect('lookupint_basefalse', '50602/0');
        Observer.Expect('lookupcode_owntrue', '50607/0');
        Observer.Expect('lookupcode_ownfalse', '50607/0');
        Observer.Expect('lookupcode_basetrue', '50603/0');
        Observer.Expect('lookupcode_basefalse', '50603/0');
        Observer.Expect('noneint_owntrue', '50606/0');
        Observer.Expect('noneint_ownfalse', '50606/0');
        Observer.Expect('noneint_basetrue', '50602/0');
        Observer.Expect('noneint_basefalse', '50602/0');
        Observer.Expect('nonecode_owntrue', '50607/0');
        Observer.Expect('nonecode_ownfalse', '50607/0');
        Observer.Expect('nonecode_basetrue', '50603/0');
        Observer.Expect('nonecode_basefalse', '50603/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_GivesABAB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'gives_abab_none', Database::"R296 XA Host", 10);
        ObserveRelation(Observer, 'gives_abab_const', Database::"R296 XA Host", 11);
        ObserveRelation(Observer, 'gives_abab_field', Database::"R296 XA Host", 12);
        ObserveRelation(Observer, 'gives_abab_filter', Database::"R296 XA Host", 13);
        ObserveRelation(Observer, 'gives_abab_constconst', Database::"R296 XA Host", 14);
        ObserveRelation(Observer, 'gives_abab_fieldfield', Database::"R296 XA Host", 15);
        ObserveRelation(Observer, 'gives_abab_filterfilter', Database::"R296 XA Host", 16);
        ObserveRelation(Observer, 'gives_abab_constfield', Database::"R296 XA Host", 17);
        ObserveRelation(Observer, 'gives_abab_constfilter', Database::"R296 XA Host", 18);
        ObserveRelation(Observer, 'gives_abab_fieldfilter', Database::"R296 XA Host", 19);
        ObserveRelation(Observer, 'gives_abab_constfieldfilter', Database::"R296 XA Host", 20);
        ObserveRelation(Observer, 'gives_abab_if', Database::"R296 XA Host", 21);
        ObserveRelation(Observer, 'gives_abab_ifconst', Database::"R296 XA Host", 22);
        Observer.Expect('gives_abab_none', '50607/0');
        Observer.Expect('gives_abab_const', '50607/0');
        Observer.Expect('gives_abab_field', '50607/0');
        Observer.Expect('gives_abab_filter', '50607/0');
        Observer.Expect('gives_abab_constconst', '50607/0');
        Observer.Expect('gives_abab_fieldfield', '50607/0');
        Observer.Expect('gives_abab_filterfilter', '50607/0');
        Observer.Expect('gives_abab_constfield', '50607/0');
        Observer.Expect('gives_abab_constfilter', '50607/0');
        Observer.Expect('gives_abab_fieldfilter', '50607/0');
        Observer.Expect('gives_abab_constfieldfilter', '50607/0');
        Observer.Expect('gives_abab_if', '0/0');
        Observer.Expect('gives_abab_ifconst', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_GivesAAAB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'gives_aaab_none', Database::"R296 XA Host", 30);
        ObserveRelation(Observer, 'gives_aaab_const', Database::"R296 XA Host", 31);
        ObserveRelation(Observer, 'gives_aaab_field', Database::"R296 XA Host", 32);
        ObserveRelation(Observer, 'gives_aaab_filter', Database::"R296 XA Host", 33);
        ObserveRelation(Observer, 'gives_aaab_constconst', Database::"R296 XA Host", 34);
        ObserveRelation(Observer, 'gives_aaab_fieldfield', Database::"R296 XA Host", 35);
        ObserveRelation(Observer, 'gives_aaab_filterfilter', Database::"R296 XA Host", 36);
        ObserveRelation(Observer, 'gives_aaab_constfield', Database::"R296 XA Host", 37);
        ObserveRelation(Observer, 'gives_aaab_constfilter', Database::"R296 XA Host", 38);
        ObserveRelation(Observer, 'gives_aaab_fieldfilter', Database::"R296 XA Host", 39);
        ObserveRelation(Observer, 'gives_aaab_constfieldfilter', Database::"R296 XA Host", 40);
        ObserveRelation(Observer, 'gives_aaab_if', Database::"R296 XA Host", 41);
        ObserveRelation(Observer, 'gives_aaab_ifconst', Database::"R296 XA Host", 42);
        Observer.Expect('gives_aaab_none', '50601/0');
        Observer.Expect('gives_aaab_const', '50601/0');
        Observer.Expect('gives_aaab_field', '50601/0');
        Observer.Expect('gives_aaab_filter', '50601/0');
        Observer.Expect('gives_aaab_constconst', '50601/0');
        Observer.Expect('gives_aaab_fieldfield', '50601/0');
        Observer.Expect('gives_aaab_filterfilter', '50601/0');
        Observer.Expect('gives_aaab_constfield', '50601/0');
        Observer.Expect('gives_aaab_constfilter', '50601/0');
        Observer.Expect('gives_aaab_fieldfilter', '50601/0');
        Observer.Expect('gives_aaab_constfieldfilter', '50601/0');
        Observer.Expect('gives_aaab_if', '0/0');
        Observer.Expect('gives_aaab_ifconst', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_AddsABAB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'adds_abab_none', Database::"R296 XA Host", 50);
        ObserveRelation(Observer, 'adds_abab_const', Database::"R296 XA Host", 51);
        ObserveRelation(Observer, 'adds_abab_field', Database::"R296 XA Host", 52);
        ObserveRelation(Observer, 'adds_abab_filter', Database::"R296 XA Host", 53);
        ObserveRelation(Observer, 'adds_abab_constconst', Database::"R296 XA Host", 54);
        ObserveRelation(Observer, 'adds_abab_fieldfield', Database::"R296 XA Host", 55);
        ObserveRelation(Observer, 'adds_abab_filterfilter', Database::"R296 XA Host", 56);
        ObserveRelation(Observer, 'adds_abab_constfield', Database::"R296 XA Host", 57);
        ObserveRelation(Observer, 'adds_abab_constfilter', Database::"R296 XA Host", 58);
        ObserveRelation(Observer, 'adds_abab_fieldfilter', Database::"R296 XA Host", 59);
        ObserveRelation(Observer, 'adds_abab_constfieldfilter', Database::"R296 XA Host", 60);
        ObserveRelation(Observer, 'adds_abab_if', Database::"R296 XA Host", 61);
        ObserveRelation(Observer, 'adds_abab_ifconst', Database::"R296 XA Host", 62);
        Observer.Expect('adds_abab_none', '50603/0');
        Observer.Expect('adds_abab_const', '50603/0');
        Observer.Expect('adds_abab_field', '50603/0');
        Observer.Expect('adds_abab_filter', '50603/0');
        Observer.Expect('adds_abab_constconst', '50603/0');
        Observer.Expect('adds_abab_fieldfield', '50603/0');
        Observer.Expect('adds_abab_filterfilter', '50603/0');
        Observer.Expect('adds_abab_constfield', '50603/0');
        Observer.Expect('adds_abab_constfilter', '50603/0');
        Observer.Expect('adds_abab_fieldfilter', '50603/0');
        Observer.Expect('adds_abab_constfieldfilter', '50603/0');
        Observer.Expect('adds_abab_if', '50603/0');
        Observer.Expect('adds_abab_ifconst', '50603/0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_AddsAAAB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'adds_aaab_none', Database::"R296 XA Host", 70);
        ObserveRelation(Observer, 'adds_aaab_const', Database::"R296 XA Host", 71);
        ObserveRelation(Observer, 'adds_aaab_field', Database::"R296 XA Host", 72);
        ObserveRelation(Observer, 'adds_aaab_filter', Database::"R296 XA Host", 73);
        ObserveRelation(Observer, 'adds_aaab_constconst', Database::"R296 XA Host", 74);
        ObserveRelation(Observer, 'adds_aaab_fieldfield', Database::"R296 XA Host", 75);
        ObserveRelation(Observer, 'adds_aaab_filterfilter', Database::"R296 XA Host", 76);
        ObserveRelation(Observer, 'adds_aaab_constfield', Database::"R296 XA Host", 77);
        ObserveRelation(Observer, 'adds_aaab_constfilter', Database::"R296 XA Host", 78);
        ObserveRelation(Observer, 'adds_aaab_fieldfilter', Database::"R296 XA Host", 79);
        ObserveRelation(Observer, 'adds_aaab_constfieldfilter', Database::"R296 XA Host", 80);
        ObserveRelation(Observer, 'adds_aaab_if', Database::"R296 XA Host", 81);
        ObserveRelation(Observer, 'adds_aaab_ifconst', Database::"R296 XA Host", 82);
        Observer.Expect('adds_aaab_none', '50603/0');
        Observer.Expect('adds_aaab_const', '50603/0');
        Observer.Expect('adds_aaab_field', '50603/0');
        Observer.Expect('adds_aaab_filter', '50603/0');
        Observer.Expect('adds_aaab_constconst', '50603/0');
        Observer.Expect('adds_aaab_fieldfield', '50603/0');
        Observer.Expect('adds_aaab_filterfilter', '50603/0');
        Observer.Expect('adds_aaab_constfield', '50603/0');
        Observer.Expect('adds_aaab_constfilter', '50603/0');
        Observer.Expect('adds_aaab_fieldfilter', '50603/0');
        Observer.Expect('adds_aaab_constfieldfilter', '50603/0');
        Observer.Expect('adds_aaab_if', '50603/0');
        Observer.Expect('adds_aaab_ifconst', '50603/0');
        Observer.Verify();
    end;
}
