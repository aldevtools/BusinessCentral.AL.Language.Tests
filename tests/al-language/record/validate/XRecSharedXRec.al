// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 99885..99895 (XSX Log, XSX Row, XSX Subs A..D and R, XSX Row Ext, XSX Tests H1..H3)
// local object: the xRec a Record.Validate hands to everything that runs for it is one object, whoever reads or writes it
// Probe (al-runner issue 6924, runner PR 10963): one Validate of a field of XSX Row, called from a test codeunit. Readers: an
//   OnBeforeValidateEvent and an OnAfterValidateEvent subscriber (plain, SingleInstance, (var Rec; var xRec), (Rec, xRec, CurrFieldNo)),
//   the table procedures they call on Rec (RC reads the values, NM names xRec, VW reads the view), the field's OnValidate trigger, and the
//   OnBeforeValidate and OnAfterValidate triggers of a table extension. Writers: an assignment to a field of xRec, `xRec := Rec` (whole
//   store), a SetRange on xRec. H1: every field form (A..D, with and without OnValidate trigger) on a stored and on a temporary record.
//   H2: a Validate nested in the table's own OnValidate, per record state (stored, temporary, fresh, inserted, FindFirst, modified, assigned,
//   copied) and for BigInteger, Time and DateFormula fields. H3: the extension's triggers nest a Validate on Rec (EBrec, EArec) or on a copy
//   of Rec (EBvar, EAvar), a control without nest and a base trigger.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. One xRec per Validate call for every reader: a write into it
//   (a field, `xRec := Rec`, a view) is seen by every later reader of that Validate, and the caller's Rec never gets its values. On a stored
//   record the view is shared with Rec; on a temporary record xRec has the default view and a view change does not reach Rec. H2 measures one
//   direction of the nest by the table's own OnValidate trigger: the inner level writes, the outer level reads. H3 has readers only and no
//   writer, so it shows the xRec content each reader reads, not whether the levels share one object; the writers of H3's shapes, and a nest on a
//   copy of Rec (own xRec), are in XRecExtNestWrites.al. Same shape, different input: XRecNestedValidateShapes.al and XRecViewOfHandedXRec.al.
// Not measured: other callers than a test codeunit's own procedure, other field types, Validate through a page.
// BC versions: 27, 28, 29
//
// singleinstance-shared-on-purpose: the event subscribers are other instances than the test codeunit, so they write their lines into one SingleInstance log (XSX Log);
// the three test codeunits H1 to H3 use the same subscribers. Every test starts with L.Take() (empties the log) and L.Set(..) (sets arm, procedure and extension
// mode), so no test reads state of an earlier one.

codeunit 99885 "XSX Log"
{
    SingleInstance = true;
    var
        Lines: Text;
        ArmV: Text;
        ProcV: Text;
        ExtV: Text;
    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;
    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
    procedure Set(Arm: Text; Proc: Text; Ext: Text)
    begin
        ArmV := Arm;
        ProcV := Proc;
        ExtV := Ext;
    end;
    procedure Arm(): Text
    begin
        exit(ArmV);
    end;
    procedure Proc(): Text
    begin
        exit(ProcV);
    end;
    procedure Ext(): Text
    begin
        exit(ExtV);
    end;
}

table 99886 "XSX Row"
{
    fields
    {
        field(1; Code; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Val; Code[20]) { DataClassification = SystemMetadata; }
        field(3; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(10; FAn; Text[30]) { DataClassification = SystemMetadata; }
        field(11; FAt; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('T'); ReadX('T');
            end;
        }
        field(12; FBn; Text[30]) { DataClassification = SystemMetadata; }
        field(13; FBt; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('T'); ReadX('T');
            end;
        }
        field(14; FCn; Text[30]) { DataClassification = SystemMetadata; }
        field(15; FCt; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('T'); ReadX('T');
            end;
        }
        field(16; FDn; Text[30]) { DataClassification = SystemMetadata; }
        field(17; FDt; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('T'); ReadX('T');
            end;
        }
        field(18; E1; Text[30]) { DataClassification = SystemMetadata; }
        field(19; E2; Text[30]) { DataClassification = SystemMetadata; }
        field(20; E3; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('E3'); Validate(E2, 'inner'); ReadX('E3n');
            end;
        }
        field(21; N1; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('N1'); Validate(N2, 'n2v'); ReadX('N1n');
            end;
        }
        field(22; N2; Text[30])
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('N2'); ReadX('N2a'); NestWrite(); ReadX('N2b');
            end;
        }
        field(23; NB1; BigInteger)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NB1'); Validate(NB2, 7); ReadX('NB1n');
            end;
        }
        field(24; NB2; BigInteger)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NB2'); ReadX('NB2a'); NestWrite(); ReadX('NB2b');
            end;
        }
        field(25; NT1; Time)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NT1'); Validate(NT2, 130000T); ReadX('NT1n');
            end;
        }
        field(26; NT2; Time)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NT2'); ReadX('NT2a'); NestWrite(); ReadX('NT2b');
            end;
        }
        field(27; NF1; DateFormula)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NF1'); Validate(NF2, DF); ReadX('NF1n');
            end;
        }
        field(28; NF2; DateFormula)
        {
    DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                DF: DateFormula;
            begin
                Evaluate(DF, '<1D>');
                L.Put('NF2'); ReadX('NF2a'); NestWrite(); ReadX('NF2b');
            end;
        }
        field(29; TyB; BigInteger) { DataClassification = SystemMetadata; }
        field(30; TyT; Time) { DataClassification = SystemMetadata; }
        field(31; TyF; DateFormula) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }
    var
        L: Codeunit "XSX Log";

    procedure Snap() s: Text
    begin
        s := '[' + GetFilters() + '] ' + "Code" + '/' + Val + '/' + Name;
        s += Add('FAn', FAn);
        s += Add('FAt', FAt);
        s += Add('FBn', FBn);
        s += Add('FBt', FBt);
        s += Add('FCn', FCn);
        s += Add('FCt', FCt);
        s += Add('FDn', FDn);
        s += Add('FDt', FDt);
        s += Add('E1', E1);
        s += Add('E2', E2);
        s += Add('E3', E3);
        s += Add('N1', N1);
        s += Add('N2', N2);
        if NB1 <> 0 then s += ' NB1=' + Format(NB1);
        if NB2 <> 0 then s += ' NB2=' + Format(NB2);
        if TyB <> 0 then s += ' TyB=' + Format(TyB);
        if NT1 <> 0T then s += ' NT1=' + Format(NT1, 0, '<Hours24,2>:<Minutes,2>:<Seconds,2>');
        if NT2 <> 0T then s += ' NT2=' + Format(NT2, 0, '<Hours24,2>:<Minutes,2>:<Seconds,2>');
        if TyT <> 0T then s += ' TyT=' + Format(TyT, 0, '<Hours24,2>:<Minutes,2>:<Seconds,2>');
        if CalcDate(NF1, 20260101D) <> 20260101D then s += ' NF1=' + Format(CalcDate(NF1, 20260101D), 0, 9);
        if CalcDate(NF2, 20260101D) <> 20260101D then s += ' NF2=' + Format(CalcDate(NF2, 20260101D), 0, 9);
        if CalcDate(TyF, 20260101D) <> 20260101D then s += ' TyF=' + Format(CalcDate(TyF, 20260101D), 0, 9);
    end;

    local procedure Add(N: Text; V: Text): Text
    begin
        if V = '' then
            exit('');
        exit(' ' + N + '=' + V);
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' x{' + xRec.Snap() + '} r{' + Snap() + '}');
    end;

    procedure StoreRc()
    begin
        xRec := Rec;
    end;

    procedure StoreNm()
    begin
        xRec.Name := 'sx';
    end;

    procedure ViewX()
    begin
        xRec.SetRange(Val, 'zz');
    end;

    local procedure NestWrite()
    begin
        case L.Proc() of
            'NM':
                xRec.Name := 'sx';
            'RC':
                xRec := Rec;
            'VW':
                xRec.SetRange(Val, 'zz');
        end;
    end;
}

tableextension 99892 "XSX Row Ext" extends "XSX Row"
{
    fields
    {
        modify(E1)
        {
            trigger OnBeforeValidate()
            var
                Other: Record "XSX Row";
            begin
                L.Put('EB');
                case L.Ext() of
                    'EBrec':
                        Validate(E2, 'inner');
                    'EBvar':
                        begin
                            Other := Rec;
                            Other.Validate(E2, 'inner');
                        end;
                end;
                ReadX('EBn');
            end;

            trigger OnAfterValidate()
            var
                Other: Record "XSX Row";
            begin
                L.Put('EA');
                case L.Ext() of
                    'EArec':
                        Validate(E2, 'inner');
                    'EAvar':
                        begin
                            Other := Rec;
                            Other.Validate(E2, 'inner');
                        end;
                end;
                ReadX('EAn');
            end;
        }
    }
    var
        L: Codeunit "XSX Log";
}

codeunit 99887 "XSX Subs A"
{
    var
        L: Codeunit "XSX Log";

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FAn', false, false)]
    local procedure BFAn(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FAt', false, false)]
    local procedure BFAt(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FAn', false, false)]
    local procedure AFAn(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FAt', false, false)]
    local procedure AFAt(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
    end;
}

codeunit 99888 "XSX Subs B"
{
    SingleInstance = true;
    var
        L: Codeunit "XSX Log";

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FBn', false, false)]
    local procedure BFBn(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FBt', false, false)]
    local procedure BFBt(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FBn', false, false)]
    local procedure AFBn(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FBt', false, false)]
    local procedure AFBt(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
    end;
}

codeunit 99889 "XSX Subs C"
{
    var
        L: Codeunit "XSX Log";

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FCn', false, false)]
    local procedure BFCn(var Rec: Record "XSX Row"; var xRec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
        L.Put('Bx {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FCt', false, false)]
    local procedure BFCt(var Rec: Record "XSX Row"; var xRec: Record "XSX Row")
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
        L.Put('Bx {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FCn', false, false)]
    local procedure AFCn(var Rec: Record "XSX Row"; var xRec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
        L.Put('Ax {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FCt', false, false)]
    local procedure AFCt(var Rec: Record "XSX Row"; var xRec: Record "XSX Row")
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
        L.Put('Ax {' + xRec.Snap() + '}');
    end;
}

codeunit 99890 "XSX Subs D"
{
    var
        L: Codeunit "XSX Log";

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FDn', false, false)]
    local procedure BFDn(var Rec: Record "XSX Row"; var xRec: Record "XSX Row"; CurrFieldNo: Integer)
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
        L.Put('Bx {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'FDt', false, false)]
    local procedure BFDt(var Rec: Record "XSX Row"; var xRec: Record "XSX Row"; CurrFieldNo: Integer)
    begin
        Rec.ReadX('B0');
        if L.Arm() = 'B' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('B1');
        L.Put('Bx {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FDn', false, false)]
    local procedure AFDn(var Rec: Record "XSX Row"; var xRec: Record "XSX Row"; CurrFieldNo: Integer)
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
        L.Put('Ax {' + xRec.Snap() + '}');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'FDt', false, false)]
    local procedure AFDt(var Rec: Record "XSX Row"; var xRec: Record "XSX Row"; CurrFieldNo: Integer)
    begin
        Rec.ReadX('A0');
        if L.Arm() = 'A' then
            case L.Proc() of
                'RC':
                    Rec.StoreRc();
                'NM':
                    Rec.StoreNm();
                'VW':
                    Rec.ViewX();
            end;
        Rec.ReadX('A1');
        L.Put('Ax {' + xRec.Snap() + '}');
    end;
}

codeunit 99891 "XSX Subs R"
{
    var
        L: Codeunit "XSX Log";

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'N1', false, false)]
    local procedure RAN1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RAN1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'N2', false, false)]
    local procedure RAN2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RAN2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NB1', false, false)]
    local procedure RANB1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANB1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NB2', false, false)]
    local procedure RANB2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANB2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NT1', false, false)]
    local procedure RANT1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANT1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NT2', false, false)]
    local procedure RANT2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANT2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NF1', false, false)]
    local procedure RANF1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANF1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'NF2', false, false)]
    local procedure RANF2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RANF2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'TyB', false, false)]
    local procedure RATyB(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RATyB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'TyT', false, false)]
    local procedure RATyT(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RATyT');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'TyF', false, false)]
    local procedure RATyF(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RATyF');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'E1', false, false)]
    local procedure RAE1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RAE1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'E2', false, false)]
    local procedure RAE2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RAE2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnAfterValidateEvent', 'E3', false, false)]
    local procedure RAE3(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RAE3');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'N1', false, false)]
    local procedure RBN1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RBN1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'E1', false, false)]
    local procedure RBE1(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RBE1');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XSX Row", 'OnBeforeValidateEvent', 'E2', false, false)]
    local procedure RBE2(var Rec: Record "XSX Row")
    begin
        Rec.ReadX('RBE2');
    end;
}

codeunit 99893 "XSX Tests H1"
{
    Subtype = Test;
    var
        L: Codeunit "XSX Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: V] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: V] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: V] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAn=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAn=new} ## after {[Val: ZZ] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: V] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAn=new} ## after {[Val: ZZ] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: V] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: V] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: V] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: V] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAt=new} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAt=new} ## after {[Val: ZZ] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: V] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FAt=new} ## after {[Val: ZZ] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: V] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: V] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: V] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBn=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBn=new} ## after {[Val: ZZ] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: V] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBn=new} ## after {[Val: ZZ] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: V] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: V] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: V] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: V] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBt=new} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBt=new} ## after {[Val: ZZ] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: V] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FBt=new} ## after {[Val: ZZ] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: V] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: V] A/V/orig FCn=new} ## A0 x{[Val: V] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: V] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: V] A/V/orig FCn=new} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: V] A/V/sx} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCn=new} ## Bx {[Val: ZZ] A/V/orig} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: V] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: V] A/V/orig FCn=new} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: V] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: V] A/V/orig FCt=new} ## T ## T x{[Val: V] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: V] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: V] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: V] A/V/orig FCt=new} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: V] A/V/sx} ## T ## T x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCt=new} ## Bx {[Val: ZZ] A/V/orig} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: V] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: V] A/V/orig FCt=new} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FCt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: V] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: V] A/V/orig FDn=new} ## A0 x{[Val: V] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: V] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: V] A/V/orig FDn=new} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: V] A/V/sx} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDn=new} ## Bx {[Val: ZZ] A/V/orig} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: V] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: V] A/V/orig FDn=new} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: V] A/V/orig} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: V] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: V] A/V/orig FDt=new} ## T ## T x{[Val: V] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: V] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: V] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: V] A/V/orig FDt=new} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: V] A/V/sx} ## T ## T x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDt=new} ## Bx {[Val: ZZ] A/V/orig} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: V] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: V] A/V/orig FDt=new} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: V] A/V/sx} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecSharesView()
    // CLAIM: On a stored record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec has the same view (shared on a stored record).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: V] A/V/orig} ## T ## T x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig FDt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: ZZ] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## A0 x{[] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## A1 x{[] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[] A/V/orig FAn=new} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FAn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAn=new} ## after {[Val: V] A/V/orig FAn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## A0 x{[] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## A1 x{[] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[] A/V/orig FAt=new} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_PlainSubscriber_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a plain subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FAt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FAt=new} ## after {[Val: V] A/V/orig FAt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## A0 x{[] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## A1 x{[] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[] A/V/orig FBn=new} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FBn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBn=new} ## after {[Val: V] A/V/orig FBn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## A0 x{[] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## A1 x{[] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[] A/V/orig FBt=new} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SingleInstanceSubscriber_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a SingleInstance subscriber: after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FBt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FBt=new} ## after {[Val: V] A/V/orig FBt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Bx {[] A/V/orig FCn=new} ## A0 x{[] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## A1 x{[] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Ax {[] A/V/orig FCn=new} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Bx {[] A/V/sx} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[Val: ZZ] A/V/orig} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[] A/V/orig FCn=new} r{[Val: V] A/V/orig FCn=new} ## Ax {[] A/V/orig FCn=new} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FCn=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FCn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FCn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Bx {[] A/V/orig FCt=new} ## T ## T x{[] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## A0 x{[] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## A1 x{[] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Ax {[] A/V/orig FCt=new} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Bx {[] A/V/sx} ## T ## T x{[] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[Val: ZZ] A/V/orig} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[] A/V/orig FCt=new} r{[Val: V] A/V/orig FCt=new} ## Ax {[] A/V/orig FCt=new} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FCt=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithVarRecAndVarXRec_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (var Rec; var xRec): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FCt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FCt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FCt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Bx {[] A/V/orig FDn=new} ## A0 x{[] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## A1 x{[] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Ax {[] A/V/orig FDn=new} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Bx {[] A/V/sx} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[Val: ZZ] A/V/orig} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[] A/V/orig FDn=new} r{[Val: V] A/V/orig FDn=new} ## Ax {[] A/V/orig FDn=new} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FDn=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithoutOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field without an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FDn, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Bx {[] A/V/orig} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDn=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FDn=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'RC', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Bx {[] A/V/orig FDt=new} ## T ## T x{[] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## A0 x{[] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## A1 x{[] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Ax {[] A/V/orig FDt=new} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'NM', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Bx {[] A/V/sx} ## T ## T x{[] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## A0 x{[] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnBeforeValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnBeforeValidateEvent subscriber, the OnAfterValidateEvent subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('B', 'VW', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[Val: ZZ] A/V/orig} ## T ## T x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesWholeRecordOfXRec_ReaderAfterItSeesTheCopy_RecKeepsOwnValues()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after `xRec := Rec` is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the values of Rec there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'RC', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[] A/V/orig FDt=new} r{[Val: V] A/V/orig FDt=new} ## Ax {[] A/V/orig FDt=new} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesFieldOfXRec_ReaderAfterItSeesTheValue_RecKeepsOwnValue()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a field of xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, it is the value xRec holds there, and Rec keeps its own values.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'NM', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[] A/V/sx} r{[Val: V] A/V/orig FDt=new} ## Ax {[] A/V/sx} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_SubscriberWithRecXRecCurrFieldNo_WithOnValidateTrigger_OnAfterValidateWritesViewOfXRec_ReaderAfterItSeesTheView_RecKeepsOwnView()
    // CLAIM: On a temporary record, Validate of a field with an OnValidate trigger read by a subscriber with (Rec; xRec; CurrFieldNo): after a SetRange on xRec is written in the OnAfterValidateEvent subscriber, the same subscriber, which reads it afterwards, xRec holds the view there and Rec keeps its own view (a temporary record keeps no shared view).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('A', 'VW', '');
        R.Validate(FDt, 'new');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'B0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## B1 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Bx {[] A/V/orig} ## T ## T x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A0 x{[] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## A1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig FDt=new} ## Ax {[Val: ZZ] A/V/orig} ## after {[Val: V] A/V/orig FDt=new}');
        Observer.Verify();
    end;
}

codeunit 99894 "XSX Tests H2"
{
    Subtype = Test;
    var
        L: Codeunit "XSX Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TemporaryRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TemporaryRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TemporaryRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## after {[Val: V] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshTemporaryRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshTemporaryRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshTemporaryRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh temporary record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## after {[Val: V] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh Init record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh Init record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FreshRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a fresh Init record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_InsertedRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On an inserted record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_InsertedRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On an inserted record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_InsertedRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On an inserted record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FindFirstRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a FindFirst record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.FindFirst();
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FindFirstRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a FindFirst record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.FindFirst();
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_FindFirstRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a FindFirst record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.FindFirst();
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_ModifiedRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a modified record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.Name := 'm';
        R.Modify();
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/m} r{[] A/V/m N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/m} r{[] A/V/m N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/m N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/m N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/m N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/m N1=n1v N2=n2v} ## after {[] A/V/m N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_ModifiedRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a modified record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.Name := 'm';
        R.Modify();
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/m} r{[] A/V/m N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/m} r{[] A/V/m N1=n1v N2=n2v} ## N2b x{[] A/V/m N1=n1v N2=n2v} r{[] A/V/m N1=n1v N2=n2v} ## RAN2 x{[] A/V/m N1=n1v N2=n2v} r{[] A/V/m N1=n1v N2=n2v} ## N1n x{[] A/V/m N1=n1v N2=n2v} r{[] A/V/m N1=n1v N2=n2v} ## RAN1 x{[] A/V/m N1=n1v N2=n2v} r{[] A/V/m N1=n1v N2=n2v} ## after {[] A/V/m N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_ModifiedRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a modified record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.Name := 'm';
        R.Modify();
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/m} r{[Val: V] A/V/m N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/m} r{[Val: V] A/V/m N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/m} r{[Val: ZZ] A/V/m N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/m} r{[Val: ZZ] A/V/m N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/m} r{[Val: ZZ] A/V/m N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/m} r{[Val: ZZ] A/V/m N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/m N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_AssignedRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On an assigned record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R := R0;
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_AssignedRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On an assigned record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R := R0;
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_AssignedRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On an assigned record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R := R0;
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_CopiedRecord_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a copied record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R.Copy(R0);
        L.Set('X', 'NM', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/sx} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_CopiedRecord_InnerTriggerWritesWholeRecordOfXRec_OuterLevelSeesIt()
    // CLAIM: On a copied record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes `xRec := Rec`, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R.Copy(R0);
        L.Set('X', 'RC', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[] A/V/orig} r{[] A/V/orig N1=n1v N2=n2v} ## N2b x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## N1n x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[] A/V/orig N1=n1v N2=n2v} r{[] A/V/orig N1=n1v N2=n2v} ## after {[] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_CopiedRecord_InnerTriggerWritesViewOfXRec_OuterLevelSeesIt()
    // CLAIM: On a copied record, a Validate nested by the table's own OnValidate trigger: after the inner trigger writes a SetRange on xRec, the outer trigger and every later reader read the written xRec (one xRec for both levels, written by the inner level).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R0.Init();
        R0."Code" := 'A';
        R0.Val := 'v';
        R0.Name := 'orig';
        R0.Insert();
        R0.Get('A');
        R.Copy(R0);
        R.SetRange(Val, 'v');
        L.Set('X', 'VW', '');
        R.Validate(N1, 'n1v');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v} ## N1 ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=n1v N2=n2v} ## N2b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=n1v N2=n2v} ## after {[Val: ZZ] A/V/orig N1=n1v N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_BigIntegerField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate of a BigInteger field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NB1, 5);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NB1 ## NB2 ## NB2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig NB1=5 NB2=7} ## NB2b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## RANB2 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## NB1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## RANB1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## after {[Val: V] A/V/orig NB1=5 NB2=7}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_TimeField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate of a Time field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NT1, 120000T);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NT1 ## NT2 ## NT2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## NT2b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## RANT2 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## NT1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## RANT1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## after {[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_StoredRecord_DateFormulaField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a stored record, a Validate of a DateFormula field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NF1, DF);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NF1 ## NF2 ## NF2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## NF2b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## RANF2 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## NF1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## RANF1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## after {[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_BigIntegerField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a stored record, a Validate of a BigInteger field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyB, 5);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyB x{[Val: V] A/V/orig} r{[Val: V] A/V/orig TyB=5} ## after {[Val: V] A/V/orig TyB=5}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TimeField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a stored record, a Validate of a Time field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyT, 120000T);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyT x{[Val: V] A/V/orig} r{[Val: V] A/V/orig TyT=12:00:00} ## after {[Val: V] A/V/orig TyT=12:00:00}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_DateFormulaField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a stored record, a Validate of a DateFormula field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyF, DF);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyF x{[Val: V] A/V/orig} r{[Val: V] A/V/orig TyF=2026-01-03} ## after {[Val: V] A/V/orig TyF=2026-01-03}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TmpRecord_BigIntegerField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate of a BigInteger field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NB1, 5);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NB1 ## NB2 ## NB2a x{[] A/V/orig} r{[Val: V] A/V/orig NB1=5 NB2=7} ## NB2b x{[] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## RANB2 x{[] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## NB1n x{[] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## RANB1 x{[] A/V/sx} r{[Val: V] A/V/orig NB1=5 NB2=7} ## after {[Val: V] A/V/orig NB1=5 NB2=7}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TmpRecord_TimeField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate of a Time field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NT1, 120000T);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NT1 ## NT2 ## NT2a x{[] A/V/orig} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## NT2b x{[] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## RANT2 x{[] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## NT1n x{[] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## RANT1 x{[] A/V/sx} r{[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00} ## after {[Val: V] A/V/orig NT1=12:00:00 NT2=13:00:00}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_NestedByOwnTrigger_TmpRecord_DateFormulaField_InnerTriggerWritesFieldOfXRec_OuterLevelSeesIt()
    // CLAIM: On a temporary record, a Validate of a DateFormula field nested by the table's own OnValidate trigger: after the inner trigger writes a field of xRec, the outer trigger reads the written xRec.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(NF1, DF);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'NF1 ## NF2 ## NF2a x{[] A/V/orig} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## NF2b x{[] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## RANF2 x{[] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## NF1n x{[] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## RANF1 x{[] A/V/sx} r{[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02} ## after {[Val: V] A/V/orig NF1=2026-01-03 NF2=2026-01-02}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_BigIntegerField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a temporary record, a Validate of a BigInteger field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyB, 5);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyB x{[] A/V/orig} r{[Val: V] A/V/orig TyB=5} ## after {[Val: V] A/V/orig TyB=5}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_TimeField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a temporary record, a Validate of a Time field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyT, 120000T);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyT x{[] A/V/orig} r{[Val: V] A/V/orig TyT=12:00:00} ## after {[Val: V] A/V/orig TyT=12:00:00}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_DateFormulaField_NoNestNoWrite_ReadersShowEqualContent()
    // CLAIM: On a temporary record, a Validate of a DateFormula field with no nest and no write: the readers read the same xRec content.
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(TyF, DF);
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RATyF x{[] A/V/orig} r{[Val: V] A/V/orig TyF=2026-01-03} ## after {[Val: V] A/V/orig TyF=2026-01-03}');
        Observer.Verify();
    end;
}

codeunit 99895 "XSX Tests H3"
{
    Subtype = Test;
    var
        L: Codeunit "XSX Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Validate_StoredRecord_ExtOnBeforeValidateNestOnRec_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with ExtOnBeforeValidateNestOnRec: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EBrec');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## RBE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## after {[Val: V] A/V/orig E1=outer E2=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_ExtOnBeforeValidateNestOnCopy_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with ExtOnBeforeValidateNestOnCopy: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EBvar');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## RBE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_ExtOnAfterValidateNestOnRec_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with ExtOnAfterValidateNestOnRec: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EArec');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## RBE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## after {[Val: V] A/V/orig E1=outer E2=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_ExtOnAfterValidateNestOnCopy_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with ExtOnAfterValidateNestOnCopy: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EAvar');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## RBE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_BaseTriggerNest_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with BaseTriggerNest: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(E3, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'E3 ## RBE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## RAE2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## E3n x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## RAE3 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## after {[Val: V] A/V/orig E2=inner E3=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_ExtTriggersWithoutNest_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a stored record, the readers of a Validate with ExtTriggersWithoutNest: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row";
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        Clear(R);
        R.Get('A');
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'none');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_ExtOnBeforeValidateNestOnRec_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with ExtOnBeforeValidateNestOnRec: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EBrec');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## RBE2 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## after {[Val: V] A/V/orig E1=outer E2=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_ExtOnBeforeValidateNestOnCopy_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with ExtOnBeforeValidateNestOnCopy: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EBvar');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## RBE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_ExtOnAfterValidateNestOnRec_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with ExtOnAfterValidateNestOnRec: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EArec');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## RBE2 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## RAE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer E2=inner} ## after {[Val: V] A/V/orig E1=outer E2=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_ExtOnAfterValidateNestOnCopy_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with ExtOnAfterValidateNestOnCopy: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'EAvar');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## RBE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## RAE2 x{[] A/V/orig E1=outer} r{[] A/V/orig E1=outer E2=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_BaseTriggerNest_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with BaseTriggerNest: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', '');
        R.Validate(E3, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'E3 ## RBE2 x{[] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## RAE2 x{[] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## E3n x{[] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## RAE3 x{[] A/V/orig} r{[Val: V] A/V/orig E2=inner E3=outer} ## after {[Val: V] A/V/orig E2=inner E3=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TmpRecord_ExtTriggersWithoutNest_NoWriter_ReadersShowEqualContent()
    // CLAIM: On a temporary record, the readers of a Validate with ExtTriggersWithoutNest: no write into xRec runs, so the cell shows the content of xRec that each reader reads, not whether the levels share one xRec object (XRecExtNestWrites.al has the writers).
    var
        R: Record "XSX Row" temporary;
        R0: Record "XSX Row";
        DF: DateFormula;
    begin
        Evaluate(DF, '<2D>');
        L.Take();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v';
        R.Name := 'orig';
        R.Insert();
        R.SetRange(Val, 'v');
        L.Set('X', 'NM', 'none');
        R.Validate(E1, 'outer');
        L.Put('after {' + R.Snap() + '}');
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'RBE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## RAE1 x{[] A/V/orig} r{[Val: V] A/V/orig E1=outer} ## after {[Val: V] A/V/orig E1=outer}');
        Observer.Verify();
    end;
}
