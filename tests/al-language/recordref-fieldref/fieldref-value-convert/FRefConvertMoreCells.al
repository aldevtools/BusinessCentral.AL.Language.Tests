// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009); own table "REC FRef Convert More Row"
// BC versions: 27.5+
// The helper of "REC FRef Convert Object/System/German Tests" (their headers say what is covered). It holds the calls and reads the outcomes
// in the form of "REC FRef Convert Cells".

// local object: no shared fixture has a DateFormula field, a RecordId field or an Option field with the members Größe, Level 1 and A-1.
table 96149 "REC FRef Convert More Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; "DateFormula Field"; DateFormula) { }
        field(3; "RecordId Field"; RecordId) { }
        field(4; "Members Field"; Option) { OptionMembers = None,"Größe","Level 1","A-1"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 96149 "REC FRef Convert More Cells"
{
    // One value into one field by the eight calls of "REC FRef Convert Cells": r SetRange(X), f SetFilter('%1', X), v Value := X,
    // d Validate(X), each with the typed value (t) and with a Variant that holds it (v), on a new record and on a filled one.
    var
        Base: Codeunit "REC FRef Convert Cells";
        Language: Integer;
        Held: Text;
        Failed: Boolean;

    procedure Cell(Field: Text; Kind: Text; V: Variant): Text
    begin
        Language := 1033;
        exit(EightCalls(Field, Kind, V));
    end;

    procedure GermanCell(Field: Text; Kind: Text; V: Variant): Text
    begin
        Language := 1031;
        exit(EightCalls(Field, Kind, V));
    end;

    procedure RowId(): RecordId
    var
        Row: Record "ALT Universal";
    begin
        Row."Entry No." := 7;
        exit(Row.RecordId());
    end;

    local procedure EightCalls(Field: Text; Kind: Text; V: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        R: array[4, 2] of Text;
        M: Text;
        I: Integer;
        J: Integer;
    begin
        for I := 1 to 4 do
            for J := 1 to 2 do begin
                M := CopyStr('rfvd', I, 1);
                Open(Rec, F, Field, false);
                R[I, J] := Run(F, M, Kind, V, J = 1);
                Open(Rec, F, Field, true);
                R[I, J] += Again(F, Run(F, M, Kind, V, J = 1), R[I, J]);
            end;
        exit(Base.Merge(R));
    end;

    // The call and its outcome, both under Language.
    local procedure Run(var F: FieldRef; M: Text; Kind: Text; V: Variant; Typed: Boolean) Result: Text
    begin
        GlobalLanguage(Language);
        ClearLastError();
        if Typed then
            Failed := not TryKind(F, M, Kind, V)
        else
            Failed := not Base.TryVar(F, M, V);
        Result := Base.Outcome(F, M, not Failed);
        GlobalLanguage(1033);
    end;

    // The second run of a call: nothing when it agrees with the first, else what it gave.
    local procedure Again(var F: FieldRef; Second: Text; First: Text): Text
    begin
        if Second <> First then
            exit(' [filled field: ' + Second + ']');
        if Failed and (Format(F.Value, 0, 9) <> Held) then
            exit(' [filled field: the error left ' + Format(F.Value, 0, 9) + ']');
    end;

    local procedure TryKind(var F: FieldRef; M: Text; Kind: Text; V: Variant): Boolean
    var
        BoolX: Boolean;
        IntX: Integer;
        BigX: BigInteger;
        DecX: Decimal;
        OptX: Option " ",One,Two;
        EnumX: Enum "ALT Status";
        ChrX: Char;
        BytX: Byte;
        DatX: Date;
        TimX: Time;
        DTX: DateTime;
        DurX: Duration;
        GuiX: Guid;
        TxtX: Text;
        CodX: Code[50];
        DfmX: DateFormula;
        RidX: RecordId;
        N: Integer;
    begin
        case Kind of
            'Enum':
                begin
                    N := V;
                    EnumX := Enum::"ALT Status".FromInteger(N);
                    exit(Base.TryEnum(F, M, EnumX));
                end;
            'Bool':
                begin
                    BoolX := V;
                    exit(Base.TryBool(F, M, BoolX));
                end;
            'Int':
                begin
                    IntX := V;
                    exit(Base.TryInt(F, M, IntX));
                end;
            'Big':
                begin
                    BigX := V;
                    exit(Base.TryBig(F, M, BigX));
                end;
            'Dec':
                begin
                    DecX := V;
                    exit(Base.TryDec(F, M, DecX));
                end;
            'Opt':
                begin
                    OptX := V;
                    exit(Base.TryOpt(F, M, OptX));
                end;
            'Chr':
                begin
                    ChrX := V;
                    exit(Base.TryChr(F, M, ChrX));
                end;
            'Byt':
                begin
                    BytX := V;
                    exit(Base.TryByt(F, M, BytX));
                end;
            'Dat':
                begin
                    DatX := V;
                    exit(Base.TryDat(F, M, DatX));
                end;
            'Tim':
                begin
                    TimX := V;
                    exit(Base.TryTim(F, M, TimX));
                end;
            'DT':
                begin
                    DTX := V;
                    exit(Base.TryDT(F, M, DTX));
                end;
            'Dur':
                begin
                    DurX := V;
                    exit(Base.TryDur(F, M, DurX));
                end;
            'Gui':
                begin
                    GuiX := V;
                    exit(Base.TryGui(F, M, GuiX));
                end;
            'Txt':
                begin
                    TxtX := V;
                    exit(Base.TryTxt(F, M, TxtX));
                end;
            'Cod':
                begin
                    CodX := V;
                    exit(Base.TryCod(F, M, CodX));
                end;
            'Dfm':
                begin
                    DfmX := V;
                    exit(TryDfm(F, M, DfmX));
                end;
            'Rid':
                begin
                    RidX := V;
                    exit(TryRid(F, M, RidX));
                end;
        end;
    end;

    [TryFunction]
    local procedure TryDfm(var F: FieldRef; M: Text; X: DateFormula)
    begin
        case M of
            'r':
                F.SetRange(X);
            'f':
                F.SetFilter('%1', X);
            'v':
                F.Value := X;
            'd':
                F.Validate(X);
        end;
    end;

    [TryFunction]
    local procedure TryRid(var F: FieldRef; M: Text; X: RecordId)
    begin
        case M of
            'r':
                F.SetRange(X);
            'f':
                F.SetFilter('%1', X);
            'v':
                F.Value := X;
            'd':
                F.Validate(X);
        end;
    end;

    local procedure Open(var Rec: RecordRef; var F: FieldRef; Field: Text; Filled: Boolean)
    var
        Row: Record "ALT Universal";
        Own: Record "REC FRef Convert More Row";
    begin
        if Filled then begin
            Fill(Row);
            Evaluate(Own."DateFormula Field", '<7D>');
            Own."RecordId Field" := Row.RecordId();
            Own."Members Field" := Own."Members Field"::"A-1";
        end;
        Clear(Rec);
        if Field in ['DateFormula', 'RecordId', 'Members'] then
            Rec.GetTable(Own)
        else
            Rec.GetTable(Row);
        F := Rec.Field(FieldNo(Field));
        Held := Format(F.Value, 0, 9);
    end;

    local procedure FieldNo(Field: Text): Integer
    begin
        case Field of
            'DateFormula':
                exit(2);
            'RecordId':
                exit(3);
            'Members':
                exit(4);
            'SystemRowVersion':
                exit(0);
            'SystemId':
                exit(2000000000);
            'SystemCreatedAt':
                exit(2000000001);
            'SystemCreatedBy':
                exit(2000000002);
            'SystemModifiedAt':
                exit(2000000003);
            'SystemModifiedBy':
                exit(2000000004);
        end;
        exit(Base.FieldNo(Field));
    end;

    local procedure Fill(var Row: Record "ALT Universal")
    begin
        Row."Integer Field" := 77;
        Row."BigInteger Field" := 77000000000L;
        Row."Decimal Field" := 77.25;
        Row."Duration Field" := 77;
        Row."Boolean Field" := true;
        Row."Option Field" := Row."Option Field"::Closed;
        Row."Status Field" := Row."Status Field"::Closed;
        Row."Date Field" := 19770707D;
        Row."Time Field" := 070707T;
        Row."DateTime Field" := CreateDateTime(19770707D, 070707T);
        Row."Guid Field" := '{77777777-7777-7777-7777-777777777777}';
        Row."Code Field" := 'FILLED';
        Row."Text Field" := 'filled';
        Row.SystemId := '{77777777-7777-7777-7777-777777777777}';
        Row.SystemCreatedAt := CreateDateTime(19770707D, 070707T);
        Row.SystemCreatedBy := '{77777777-7777-7777-7777-777777777777}';
        Row.SystemModifiedAt := CreateDateTime(19770707D, 070707T);
        Row.SystemModifiedBy := '{77777777-7777-7777-7777-777777777777}';
    end;

    // SetRange(A, B) / SetFilter('%1..%2', A, B) / SetFilter('%1|%2', A, B), each with Variants.
    procedure TwoValues(Field: Text; A: Variant; B: Variant) Result: Text
    var
        Rec: RecordRef;
        F: FieldRef;
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Open(Rec, F, Field, false);
            ClearLastError();
            Failed := not TryTwo(F, I, A, B);
            if I > 1 then
                Result += ' / ';
            Result += Base.Outcome(F, 'f', not Failed);
        end;
    end;

    [TryFunction]
    local procedure TryTwo(var F: FieldRef; I: Integer; A: Variant; B: Variant)
    begin
        case I of
            1:
                F.SetRange(A, B);
            2:
                F.SetFilter('%1..%2', A, B);
            3:
                F.SetFilter('%1|%2', A, B);
        end;
    end;

    // Record.SetRange(V) / Record.SetFilter('%1', V) / Record.Validate(V); a system field has the first two alone.
    procedure RecordCalls(Field: Text; V: Variant) Result: Text
    var
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        I: Integer;
        Last: Integer;
    begin
        Last := 3;
        if Field.StartsWith('System') then
            Last := 2;
        for I := 1 to Last do begin
            Clear(Row);
            ClearLastError();
            Failed := not TryRecord(Row, Field, I, V);
            if I > 1 then
                Result += ' / ';
            if Failed then
                Result += Base.Outcome(F, 'f', false)
            else begin
                Rec.GetTable(Row);
                F := Rec.Field(FieldNo(Field));
                Result += Base.Outcome(F, CopyStr('ffv', I, 1), true);
            end;
        end;
    end;

    [TryFunction]
    local procedure TryRecord(var Row: Record "ALT Universal"; Field: Text; I: Integer; V: Variant)
    begin
        case Field + Format(I) of
            'Integer1':
                Row.SetRange("Integer Field", V);
            'Integer2':
                Row.SetFilter("Integer Field", '%1', V);
            'Integer3':
                Row.Validate("Integer Field", V);
            'Date1':
                Row.SetRange("Date Field", V);
            'Date2':
                Row.SetFilter("Date Field", '%1', V);
            'Date3':
                Row.Validate("Date Field", V);
            'DateTime1':
                Row.SetRange("DateTime Field", V);
            'DateTime2':
                Row.SetFilter("DateTime Field", '%1', V);
            'DateTime3':
                Row.Validate("DateTime Field", V);
            'Guid1':
                Row.SetRange("Guid Field", V);
            'Guid2':
                Row.SetFilter("Guid Field", '%1', V);
            'Guid3':
                Row.Validate("Guid Field", V);
            'SystemId1':
                Row.SetRange(SystemId, V);
            'SystemId2':
                Row.SetFilter(SystemId, '%1', V);
            'SystemCreatedAt1':
                Row.SetRange(SystemCreatedAt, V);
            'SystemCreatedAt2':
                Row.SetFilter(SystemCreatedAt, '%1', V);
            'SystemRowVersion1':
                Row.SetRange(SystemRowVersion, V);
            'SystemRowVersion2':
                Row.SetFilter(SystemRowVersion, '%1', V);
        end;
    end;
}
