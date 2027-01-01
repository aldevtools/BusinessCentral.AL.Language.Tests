// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 95930..95937 (XEN Log, XEN Row, XEN Row Ext, XEN Subs, XEN Runner, XEN Tests Direct, XEN Tests Via, XEN Tests Base)
// local object: the nested Validate, the three writers into xRec and the code sites around the nest are what is under test; every cell has its own procedure.
// Probe (al-runner issue 6924, runner PR 10963): a Validate of a field of XEN Row whose extension trigger (OnBeforeValidate or OnAfterValidate of a
//   modified field) nests a Validate of another field, on Rec (EBrec, EArec) or on a copy of Rec (EBvar, EAvar); and a Validate nested by the table's
//   own OnValidate trigger (N1). Writers into xRec: a field (NM), `xRec := Rec` after Name := 'rc' on Rec (RC), a SetRange on xRec (VW). Write
//   sites: before, inside and after the nest, in the extension trigger, in a table procedure the trigger calls, in the OnBeforeValidateEvent
//   subscriber of the nested field, in the OnValidate trigger of the nested field, before the extension trigger (subscriber of the outer field);
//   N1: in the subscriber before the table trigger, in the table trigger before and after the nest. The copy sets Name := 'cp', so a shared xRec and
//   a copy show different values. Every cell on a stored and on a temporary record; every cell logs what the readers of both levels read.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. A write that runs before or inside a nest on Rec is read by the readers
//   of both levels (one xRec); a write after the nest is read by the outer level only. A nest on a copy of Rec hands the nested Validate the copy's own
//   xRec: a write before the nest reaches the outer level only, a write inside the nest (subscriber or field trigger of the nested field) reaches the
//   nested level only. Same on a stored and a temporary record, for all three writers; the caller's Rec never receives the field write.
// Same shape, different input: XRecNestedValidateShapes.al and XRecViewOfHandedXRec.al (other tables, fields and rows, so no cell here repeats one there).
// Not measured: a write site in a page, a Validate through a page, a nest two levels deep, other field types.
// BC versions: 27, 28, 29

// singleinstance-shared-on-purpose: the event subscribers are other instances than the test codeunit, so they write their lines into one SingleInstance log (XEN Log);
// the three test codeunits use the same subscribers. Every test starts with L.Take() (empties the log) and L.Set(..) (sets nest, writer and site), so no test reads
// state of an earlier one.


codeunit 95930 "XEN Log"
{
    SingleInstance = true;
    var
        Lines: Text;
        NestV: Text;
        WriterV: Text;
        WhereV: Text;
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
    procedure Set(Nest: Text; Writer: Text; Where: Text)
    begin
        NestV := Nest;
        WriterV := Writer;
        WhereV := Where;
    end;
    procedure Nest(): Text
    begin
        exit(NestV);
    end;
    procedure Writer(): Text
    begin
        exit(WriterV);
    end;
    procedure Where(): Text
    begin
        exit(WhereV);
    end;
}

table 95931 "XEN Row"
{
    fields
    {
        field(1; Code; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Val; Code[20]) { DataClassification = SystemMetadata; }
        field(3; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(10; E7; Text[30]) { DataClassification = SystemMetadata; }
        field(11; E8; Text[30]) { DataClassification = SystemMetadata; }
        field(12; E9; Text[30])
        {
            DataClassification = SystemMetadata;
            trigger OnValidate()
            begin
                L.Put('E9');
                ReadX('E9a');
                if L.Where() = 'ft' then begin
                    case L.Writer() of
                        'NM':
                            xRec.Name := 'sx';
                        'RC':
                            begin
                                Name := 'rc';
                                xRec := Rec;
                            end;
                        'VW':
                            xRec.SetRange(Val, 'zz');
                    end;
                    ReadX('E9b');
                end;
            end;
        }
        field(13; N1; Text[30])
        {
            DataClassification = SystemMetadata;
            trigger OnValidate()
            begin
                L.Put('N1');
                if L.Where() = 'nt' then begin
                    case L.Writer() of
                        'NM':
                            xRec.Name := 'sx';
                        'RC':
                            begin
                                Name := 'rc';
                                xRec := Rec;
                            end;
                        'VW':
                            xRec.SetRange(Val, 'zz');
                    end;
                end;
                ReadX('N1b');
                Validate(N2, 'n2v');
                if L.Where() = 'na' then begin
                    case L.Writer() of
                        'NM':
                            xRec.Name := 'sx';
                        'RC':
                            begin
                                Name := 'rc';
                                xRec := Rec;
                            end;
                        'VW':
                            xRec.SetRange(Val, 'zz');
                    end;
                end;
                ReadX('N1n');
            end;
        }
        field(14; N2; Text[30])
        {
            DataClassification = SystemMetadata;
            trigger OnValidate()
            begin
                L.Put('N2');
                ReadX('N2a');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }
    var
        L: Codeunit "XEN Log";

    procedure Snap() s: Text
    begin
        s := '[' + GetFilters() + '] ' + "Code" + '/' + Val + '/' + Name;
        s += Add('E7', E7);
        s += Add('E8', E8);
        s += Add('E9', E9);
        s += Add('N1', N1);
        s += Add('N2', N2);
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

    procedure WriteX()
    begin
        case L.Writer() of
            'NM':
                xRec.Name := 'sx';
            'RC':
                begin
                    Name := 'rc';
                    xRec := Rec;
                end;
            'VW':
                xRec.SetRange(Val, 'zz');
        end;
    end;
}

tableextension 95932 "XEN Row Ext" extends "XEN Row"
{
    fields
    {
        modify(E7)
        {
            trigger OnBeforeValidate()
            var
                Other: Record "XEN Row";
            begin
                L.Put('EB');
                if (L.Nest() = 'EBrec') or (L.Nest() = 'EBvar') then begin
                    if L.Where() = 'b' then
                        case L.Writer() of
                            'NM':
                                xRec.Name := 'sx';
                            'RC':
                                begin
                                    Name := 'rc';
                                    xRec := Rec;
                                end;
                            'VW':
                                xRec.SetRange(Val, 'zz');
                        end;
                    if L.Where() = 'bp' then
                        WriteX();
                end;
                if L.Nest() = 'EBrec' then
                    if L.Where() = 'ft' then
                        Validate(E9, 'inner')
                    else
                        Validate(E8, 'inner');
                if L.Nest() = 'EBvar' then begin
                    Other := Rec;
                    Other.Name := 'cp';
                    if L.Where() = 'ft' then
                        Other.Validate(E9, 'inner')
                    else
                        Other.Validate(E8, 'inner');
                end;
                if (L.Nest() = 'EBrec') or (L.Nest() = 'EBvar') then begin
                    if L.Where() = 'a' then
                        case L.Writer() of
                            'NM':
                                xRec.Name := 'sx';
                            'RC':
                                begin
                                    Name := 'rc';
                                    xRec := Rec;
                                end;
                            'VW':
                                xRec.SetRange(Val, 'zz');
                        end;
                    if L.Where() = 'ap' then
                        WriteX();
                end;
                ReadX('EBn');
            end;

            trigger OnAfterValidate()
            var
                Other: Record "XEN Row";
            begin
                L.Put('EA');
                if (L.Nest() = 'EArec') or (L.Nest() = 'EAvar') then begin
                    if L.Where() = 'b' then
                        case L.Writer() of
                            'NM':
                                xRec.Name := 'sx';
                            'RC':
                                begin
                                    Name := 'rc';
                                    xRec := Rec;
                                end;
                            'VW':
                                xRec.SetRange(Val, 'zz');
                        end;
                    if L.Where() = 'bp' then
                        WriteX();
                end;
                if L.Nest() = 'EArec' then
                    if L.Where() = 'ft' then
                        Validate(E9, 'inner')
                    else
                        Validate(E8, 'inner');
                if L.Nest() = 'EAvar' then begin
                    Other := Rec;
                    Other.Name := 'cp';
                    if L.Where() = 'ft' then
                        Other.Validate(E9, 'inner')
                    else
                        Other.Validate(E8, 'inner');
                end;
                if (L.Nest() = 'EArec') or (L.Nest() = 'EAvar') then begin
                    if L.Where() = 'a' then
                        case L.Writer() of
                            'NM':
                                xRec.Name := 'sx';
                            'RC':
                                begin
                                    Name := 'rc';
                                    xRec := Rec;
                                end;
                            'VW':
                                xRec.SetRange(Val, 'zz');
                        end;
                    if L.Where() = 'ap' then
                        WriteX();
                end;
                ReadX('EAn');
            end;
        }
    }
    var
        L: Codeunit "XEN Log";
}

codeunit 95933 "XEN Subs"
{
    var
        L: Codeunit "XEN Log";

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnBeforeValidateEvent', 'E7', false, false)]
    local procedure RB7(var Rec: Record "XEN Row"; var xRec: Record "XEN Row")
    begin
        Rec.ReadX('RB7');
        if L.Where() = 'sb' then begin
            case L.Writer() of
                'NM':
                    xRec.Name := 'sx';
                'RC':
                    begin
                        Rec.Name := 'rc';
                        xRec := Rec;
                    end;
                'VW':
                    xRec.SetRange(Val, 'zz');
            end;
            Rec.ReadX('RB7w');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnAfterValidateEvent', 'E7', false, false)]
    local procedure RA7(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RA7');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnBeforeValidateEvent', 'E8', false, false)]
    local procedure RB8(var Rec: Record "XEN Row"; var xRec: Record "XEN Row")
    begin
        Rec.ReadX('RB8');
        if L.Where() = 'i' then begin
            case L.Writer() of
                'NM':
                    xRec.Name := 'sx';
                'RC':
                    begin
                        Rec.Name := 'rc';
                        xRec := Rec;
                    end;
                'VW':
                    xRec.SetRange(Val, 'zz');
            end;
            Rec.ReadX('RB8w');
        end;
        if L.Where() = 'ip' then begin
            Rec.WriteX();
            Rec.ReadX('RB8w');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnAfterValidateEvent', 'E8', false, false)]
    local procedure RA8(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RA8');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnBeforeValidateEvent', 'E9', false, false)]
    local procedure RB9(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RB9');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnAfterValidateEvent', 'E9', false, false)]
    local procedure RA9(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RA9');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnBeforeValidateEvent', 'N1', false, false)]
    local procedure RBN1(var Rec: Record "XEN Row"; var xRec: Record "XEN Row")
    begin
        Rec.ReadX('RBN1');
        if L.Where() = 'nb' then begin
            case L.Writer() of
                'NM':
                    xRec.Name := 'sx';
                'RC':
                    begin
                        Rec.Name := 'rc';
                        xRec := Rec;
                    end;
                'VW':
                    xRec.SetRange(Val, 'zz');
            end;
            Rec.ReadX('RBN1w');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnAfterValidateEvent', 'N2', false, false)]
    local procedure RAN2(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RAN2');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XEN Row", 'OnAfterValidateEvent', 'N1', false, false)]
    local procedure RAN1(var Rec: Record "XEN Row")
    begin
        Rec.ReadX('RAN1');
    end;
}

codeunit 95934 "XEN Runner"
{
    var
        L: Codeunit "XEN Log";

    procedure Cell(Temp: Boolean; Nest: Text; Writer: Text; Where: Text): Text
    var
        S: Record "XEN Row";
        T: Record "XEN Row" temporary;
    begin
        L.Take();
        L.Set(Nest, Writer, Where);
        if Temp then begin
            T.Init();
            T."Code" := 'A';
            T.Val := 'v';
            T.Name := 'orig';
            T.Insert();
            T.SetRange(Val, 'v');
            T.Validate(E7, 'outer');
            L.Put('after {' + T.Snap() + '}');
        end else begin
            S.DeleteAll();
            S.Init();
            S."Code" := 'A';
            S.Val := 'v';
            S.Name := 'orig';
            S.Insert();
            Clear(S);
            S.Get('A');
            S.SetRange(Val, 'v');
            S.Validate(E7, 'outer');
            L.Put('after {' + S.Snap() + '}');
        end;
        exit(L.Take());
    end;

    procedure CellN1(Temp: Boolean; Writer: Text; Where: Text): Text
    var
        S: Record "XEN Row";
        T: Record "XEN Row" temporary;
    begin
        L.Take();
        L.Set('', Writer, Where);
        if Temp then begin
            T.Init();
            T."Code" := 'A';
            T.Val := 'v';
            T.Name := 'orig';
            T.Insert();
            T.SetRange(Val, 'v');
            T.Validate(N1, 'outer');
            L.Put('after {' + T.Snap() + '}');
        end else begin
            S.DeleteAll();
            S.Init();
            S."Code" := 'A';
            S.Val := 'v';
            S.Name := 'orig';
            S.Insert();
            Clear(S);
            S.Get('A');
            S.SetRange(Val, 'v');
            S.Validate(N1, 'outer');
            L.Put('after {' + S.Snap() + '}');
        end;
        exit(L.Take());
    end;
}

codeunit 95935 "XEN Tests Direct"
{
    Subtype = Test;
    var
        Runner: Codeunit "XEN Runner";

    [Test]
    procedure Validate_StoredRecord_EBrec_NoWriter_ReadersShowOneXRecContent()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension with no write into xRec: the readers of both levels read the same xRec content (no writer, so this does not tell a shared xRec from a copy).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', '', ''));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_WholeStore_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EBn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_ViewWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EBn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_NoWriter_NestedXRecIsTheCopyOuterXRecUnchanged()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension with no write into xRec: the readers of the nested Validate read the copy's own xRec content, and the readers of the outer Validate read the unchanged xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', '', ''));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_WholeStore_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## EA ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_ViewWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## after {[Val: ZZ] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## EA ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## after {[Val: ZZ] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_NoWriter_ReadersShowOneXRecContent()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension with no write into xRec: the readers of both levels read the same xRec content (no writer, so this does not tell a shared xRec from a copy).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', '', ''));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_WholeStore_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_ViewWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EAn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[Val: V] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer E8=inner} ## after {[Val: ZZ] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_NoWriter_NestedXRecIsTheCopyOuterXRecUnchanged()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension with no write into xRec: the readers of the nested Validate read the copy's own xRec content, and the readers of the outer Validate read the unchanged xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', '', ''));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_WholeStore_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_ViewWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## after {[Val: ZZ] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[Val: V] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig E7=outer} ## after {[Val: ZZ] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_NoWriter_ReadersShowOneXRecContent()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension with no write into xRec: the readers of both levels read the same xRec content (no writer, so this does not tell a shared xRec from a copy).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', '', ''));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_WholeStore_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EBn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_ViewWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EBn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EA ## EAn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_NoWriter_NestedXRecIsTheCopyOuterXRecUnchanged()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension with no write into xRec: the readers of the nested Validate read the copy's own xRec content, and the readers of the outer Validate read the unchanged xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', '', ''));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_WholeStore_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## EA ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_ViewWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## EA ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_NoWriter_ReadersShowOneXRecContent()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension with no write into xRec: the readers of both levels read the same xRec content (no writer, so this does not tell a shared xRec from a copy).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', '', ''));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_WholeStore_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_ViewWrite_ExtTriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## EAn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## RA7 x{[] A/V/rc E7=outer E8=inner} r{[Val: V] A/V/rc E7=outer E8=inner} ## after {[Val: V] A/V/rc E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_NoWriter_NestedXRecIsTheCopyOuterXRecUnchanged()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension with no write into xRec: the readers of the nested Validate read the copy's own xRec content, and the readers of the outer Validate read the unchanged xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', '', ''));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_WholeStore_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'RC', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_ViewWrite_ExtTriggerBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) before the nested Validate, in the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'VW', 'b'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_WholeStore_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'RC', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## RA8 x{[] A/V/rc E7=outer E8=inner} r{[] A/V/rc E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_ViewWrite_SubscriberInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) inside the nested Validate, in the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'VW', 'i'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## RA8 x{[Val: ZZ] A/V/cp E7=outer} r{[Val: ZZ] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_WholeStore_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (xRec := Rec) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'RC', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## RA7 x{[] A/V/rc E7=outer} r{[Val: V] A/V/rc E7=outer} ## after {[Val: V] A/V/rc E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_ViewWrite_ExtTriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (SetRange) after the nested Validate, in the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'VW', 'a'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;
}

codeunit 95936 "XEN Tests Via"
{
    Subtype = Test;
    var
        Runner: Codeunit "XEN Runner";

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_TableProcBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBrec_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBrec', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB9 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9 ## E9a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA9 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## after {[Val: V] A/V/orig E7=outer E9=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_TableProcBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_SubscriberBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EBvar_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EBvar', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB9 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9 ## E9a x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9b x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## RA9 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_TableProcBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EArec_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EArec', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB9 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9 ## E9a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA9 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## after {[Val: V] A/V/orig E7=outer E9=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_TableProcBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_SubscriberBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_EAvar_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a stored record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(false, 'EAvar', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB9 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9 ## E9a x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9b x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## RA9 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## EAn x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_TableProcBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBrec_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBrec', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB9 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9 ## E9a x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9b x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA9 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## after {[Val: V] A/V/orig E7=outer E9=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_TableProcBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_SubscriberBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EBvar_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnBeforeValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EBvar', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## RB9 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9 ## E9a x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9b x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## RA9 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_TableProcBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E8=inner} ## RB8w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA8 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E8=inner} ## after {[Val: V] A/V/orig E7=outer E8=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EArec_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EArec', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB9 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9 ## E9a x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer E9=inner} ## E9b x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA9 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer E9=inner} ## after {[Val: V] A/V/orig E7=outer E9=inner}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_TableProcBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the nested Validate, in a table procedure called by the extension trigger: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'bp'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_TableProcAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) after the nested Validate, in a table procedure called by the extension trigger: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'ap'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_TableProcInSubscriber_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in a table procedure called by the OnBeforeValidateEvent subscriber of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'ip'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RB8w x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_SubscriberBefore_NestedXRecMissesIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) before the extension trigger, in the OnBeforeValidateEvent subscriber of the outer field: the nested Validate's xRec does not show it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'sb'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RB7w x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## EA ## RB8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## RA8 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E8=inner} ## EAn x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/sx} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_EAvar_FieldWrite_FieldTriggerInside_NestedXRecShowsIt_OuterXRecMissesIt()
    // CLAIM: On a temporary record, a Validate nested on a copy of Rec by the OnAfterValidate trigger of a field modified in a table extension: a write into xRec (a field) inside the nested Validate, in the OnValidate trigger of the nested field: the nested Validate's xRec shows it and the outer Validate's xRec does not show it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.Cell(true, 'EAvar', 'NM', 'ft'));
        Observer.Expect('log', 'RB7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EB ## EBn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## EA ## RB9 x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9 ## E9a x{[] A/V/cp E7=outer} r{[] A/V/cp E7=outer E9=inner} ## E9b x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## RA9 x{[] A/V/sx E7=outer} r{[] A/V/cp E7=outer E9=inner} ## EAn x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## RA7 x{[] A/V/orig} r{[Val: V] A/V/orig E7=outer} ## after {[Val: V] A/V/orig E7=outer}');
        Observer.Verify();
    end;
}

codeunit 95937 "XEN Tests Base"
{
    Subtype = Test;
    var
        Runner: Codeunit "XEN Runner";

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_NoWriter_ReadersShowOneXRec()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger with no write into xRec: every reader of the two levels reads the same xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, '', ''));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'NM', 'nb'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_WholeStore_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'RC', 'nb'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N1 ## N1b x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N2 ## N2a x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## N1n x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_ViewWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'VW', 'nb'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer} ## N1 ## N1b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer} ## N2 ## N2a x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## after {[Val: ZZ] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_FieldWrite_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'NM', 'nt'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_WholeStore_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'RC', 'nt'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N2 ## N2a x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## N1n x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_ViewWrite_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'VW', 'nt'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer} ## N2 ## N2a x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## after {[Val: ZZ] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_FieldWrite_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'NM', 'na'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_WholeStore_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'RC', 'na'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: V] A/V/rc N1=outer N2=n2v} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[Val: V] A/V/rc N1=outer N2=n2v} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_StoredRecord_TableOnValidateNest_ViewWrite_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a stored record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller shows it too.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(false, 'VW', 'na'));
        Observer.Expect('log', 'RBN1 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: V] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: ZZ] A/V/orig N1=outer N2=n2v} ## after {[Val: ZZ] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_NoWriter_ReadersShowOneXRec()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger with no write into xRec: every reader of the two levels reads the same xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, '', ''));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_FieldWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'NM', 'nb'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_WholeStore_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'RC', 'nb'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N1 ## N1b x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N2 ## N2a x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN2 x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## N1n x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_ViewWrite_SubscriberBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) before the table's OnValidate trigger, in the OnBeforeValidateEvent subscriber: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'VW', 'nb'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## RBN1w x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_FieldWrite_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'NM', 'nt'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_WholeStore_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'RC', 'nt'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer} ## N2 ## N2a x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN2 x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## N1n x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[] A/V/rc N1=outer} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_ViewWrite_TriggerBefore_NestedXRecShowsIt_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) in the table's OnValidate trigger before the nested Validate: the nested Validate's xRec shows it and the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'VW', 'nt'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_FieldWrite_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (a field) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'NM', 'na'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[] A/V/sx} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_WholeStore_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (xRec := Rec) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller is not evidence here (the writer also assigns Rec).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'RC', 'na'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[] A/V/rc N1=outer N2=n2v} r{[Val: V] A/V/rc N1=outer N2=n2v} ## RAN1 x{[] A/V/rc N1=outer N2=n2v} r{[Val: V] A/V/rc N1=outer N2=n2v} ## after {[Val: V] A/V/rc N1=outer N2=n2v}');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_TemporaryRecord_TableOnValidateNest_ViewWrite_TriggerAfter_OuterXRecShowsIt()
    // CLAIM: On a temporary record, a Validate nested by the table's own OnValidate trigger: a write into xRec (SetRange) in the table's OnValidate trigger after the nested Validate: the outer Validate's xRec shows it afterwards, and the Rec of the caller does not show it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Runner.CellN1(true, 'VW', 'na'));
        Observer.Expect('log', 'RBN1 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N1 ## N1b x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer} ## N2 ## N2a x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN2 x{[] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## N1n x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## RAN1 x{[Val: ZZ] A/V/orig} r{[Val: V] A/V/orig N1=outer N2=n2v} ## after {[Val: V] A/V/orig N1=outer N2=n2v}');
        Observer.Verify();
    end;
}
