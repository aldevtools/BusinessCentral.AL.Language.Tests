// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup; own table 95938, table extension 95938, table 95939, codeunits 95942 (cells),
//   95940 (callees and events), 95941 (subscribers), page 95938, report 95938, test codeunit 95943
// local object: table 95938 and its extension hold a Decimal field with each property, a FlowField and a FlowFilter, the declarations
//   under test; table 95939 is TableType = Temporary, the property under test.
// local object: the codeunits, page and report are the callers and callees under test (object kind, attribute, event kind).
// Area: a Decimal past -999,999,999,999,999.99 .. 999,999,999,999,999.99 written by AL code into a Decimal field of a record.
//   Codeunits "LT DOV Boundary Tests", "LT DOX Overflow Tests", "LT DOX Var Tests" and "DEC FieldShapes Tests" measure 1E15, 1E16
//   and .995 for some writers, signs and properties; this file measures each writer, record, property, caller and callee with the same five values:
//   10,000,000,000,000,000, -10,000,000,000,000,000, 999,999,999,999,999.991, -999,999,999,999,999.995 and
//   999,999,999,999,999.99, the largest value in range.
//   - Direct_*: `:=`, +=, -=, *=, /=, the explicit forms, Validate, FieldRef.Value and Validate, a Variant, List.Get and
//     Dictionary.Get into the field, as a statement and with the result used, on a normal and a temporary record;
//   - Var_*: the same writes and others inside a procedure to its var Decimal parameter, bound to the field; writes after an
//     earlier write; foreach and for; the parameter passed on;
//   - Property_*: `:=` and a var argument into a field with each property, two properties, of a table extension, a FlowField and
//     a FlowFilter, and into a field of a TableType = Temporary table;
//   - Route_*: the var argument with each caller, callee, attribute, event kind and record holder;
//   - Holder_*: direct writes to an element of a record array, a by-value Record parameter, a global record and the table's own record in a
//     procedure and a trigger; Loop_*: `for` with the field, or a var parameter bound to it, as its variable, also stepping past
//     the range, with whole numbers; BigInteger_*: the direct writers and a var argument with a BigInteger;
//   - Stored_*: the field shown after an error is the preset of a local, not read from the table; ModifyAll, also over no row; CalcFields, SetAutoCalcFields and CalcSums of two rows whose sum is past the range, and
//     what takes that value on (`big <X> e15`: the field holds X * 10^15); Other_*: ModifyAll of a temporary record, OutStream.Write
//     and InStream.Read, Evaluate into the field of a text of 22 digits and of one with digit groups;
//   - German_*: the error text with the global language 1031; Languages_*: the text under each of 29 languages;
//   - Text_*: Format and Evaluate of a value between the limit and 1,000,000,000,000,000.
//   A cell presets the field to 1, runs the write once per value and records for each value `<field>` when nothing raises, or
//   `raises <value in the text>, <field>` for the range error (text and code compared whole; any other error is written out).
//   Every write past the range raises, and the field keeps what it had just before that write. List.Get and Dictionary.Get with
//   the result used answer false instead (the cell then writes 7 when the last error is the range error, 8 for another one).
//   `/=` divides by 1 / value, so its result is the value to 18 digits (1,000,000,000,000,000 for the last three).
//   Measured on a local BC 28.5.54976.60507 (Linux, W1, en-US session).
//   Not in this file: `foreach Rec.Field in ..` (does not compile, AL0104); the field passed to a
//   `var X: Variant` parameter (does not compile, AL0133); DataTransfer (runs only in install and upgrade code); DotNet by-reference arguments (not in
//   Cloud); page controls and XMLports (another writer than AL code).
// BC versions: 27, 28, 29 by CI
table 95938 "DEC FieldWrite Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Capt; Decimal) { Caption = 'Captioned'; }
        field(4; Max100; Decimal) { MaxValue = 100; }
        field(5; MinM100; Decimal) { MinValue = -100; }
        field(6; Dp02; Decimal) { DecimalPlaces = 0 : 2; }
        field(7; Dp00; Decimal) { DecimalPlaces = 0 : 0; }
        field(8; Blank; Decimal) { BlankZero = true; }
        field(9; Init; Decimal) { InitValue = 3; }
        field(10; AutoF; Decimal) { AutoFormatType = 1; }
        field(11; NoEdit; Decimal) { Editable = false; }
        field(12; MinMax; Decimal) { MinValue = 0; MaxValue = 100; }
        field(13; CaptDp; Decimal) { Caption = 'Both'; DecimalPlaces = 0 : 2; }
        field(14; Trig; Decimal)
        {
            trigger OnValidate()
            begin
                Id := 9;
            end;
        }
        field(15; Total; Decimal) { FieldClass = FlowField; CalcFormula = sum("DEC FieldWrite Row".Amount); }
        field(16; Flt; Decimal) { FieldClass = FlowFilter; }
        field(18; Picture; Blob) { }
        field(17; Echo; Integer)
        {
            trigger OnValidate()
            begin
                Amount := Next;
            end;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    var
        Next: Decimal;

    procedure SetTo(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    procedure AssignOwn(V: Decimal)
    begin
        Amount := V;
    end;

    procedure AssignInTrigger(V: Decimal)
    begin
        Next := V;
        Validate(Echo, 1);
    end;

    procedure OwnField(V: Decimal)
    begin
        SetTo(Amount, V);
    end;

    procedure OwnRec(V: Decimal)
    begin
        SetTo(Rec.Amount, V);
    end;
}

tableextension 95938 "DEC FieldWrite Row Ext" extends "DEC FieldWrite Row"
{
    fields
    {
        field(95938; ExtAmount; Decimal) { }
    }
}

table 95939 "DEC FieldWrite Temp Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Dp02; Decimal) { DecimalPlaces = 0 : 2; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

interface "DEC FieldWrite Setter"
{
    procedure SetTo(var X: Decimal; V: Decimal);
}

codeunit 95940 "DEC FieldWrite Host" implements "DEC FieldWrite Setter"
{
    procedure SetTo(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    [TryFunction]
    procedure TrySetTo(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    [NonDebuggable]
    procedure SetToNonDebuggable(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    procedure SetToReturning(var X: Decimal; V: Decimal): Boolean
    begin
        X := V;
        exit(true);
    end;

    procedure SetBoth(var X: Decimal; var Y: Decimal; V: Decimal)
    begin
        X := V;
        Y := V;
    end;

    [NonDebuggable]
    procedure RowNonDebuggable(var Row: Record "DEC FieldWrite Row"; V: Decimal)
    begin
        SetTo(Row.Amount, V);
    end;

    [TryFunction]
    procedure TryRowByValue(Row: Record "DEC FieldWrite Row"; V: Decimal; var After: Decimal)
    begin
        SetTo(Row.Amount, V);
        After := Row.Amount;
    end;

    [IntegrationEvent(false, false)]
    procedure OnIntegration(var X: Decimal; V: Decimal)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnWithSender(var X: Decimal; V: Decimal)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBusiness(var X: Decimal; V: Decimal)
    begin
    end;

    procedure RaiseBusiness(var X: Decimal; V: Decimal)
    begin
        OnBusiness(X, V);
    end;

    [InternalEvent(false)]
    local procedure OnInternal(var X: Decimal; V: Decimal)
    begin
    end;

    procedure RaiseInternal(var X: Decimal; V: Decimal)
    begin
        OnInternal(X, V);
    end;
}

codeunit 95941 "DEC FieldWrite Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DEC FieldWrite Host", 'OnIntegration', '', false, false)]
    local procedure SetOnIntegration(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DEC FieldWrite Host", 'OnWithSender', '', false, false)]
    local procedure SetOnWithSender(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DEC FieldWrite Host", 'OnBusiness', '', false, false)]
    local procedure SetOnBusiness(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DEC FieldWrite Host", 'OnInternal', '', false, false)]
    local procedure SetOnInternal(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;
}

page 95938 "DEC FieldWrite Page"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "DEC FieldWrite Row";

    procedure SetTo(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    procedure CallHost(var Row: Record "DEC FieldWrite Row"; V: Decimal)
    var
        Host: Codeunit "DEC FieldWrite Host";
    begin
        Host.SetTo(Row.Amount, V);
    end;
}

report 95938 "DEC FieldWrite Report"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    procedure SetTo(var X: Decimal; V: Decimal)
    begin
        X := V;
    end;

    procedure CallHost(var Row: Record "DEC FieldWrite Row"; V: Decimal)
    var
        Host: Codeunit "DEC FieldWrite Host";
    begin
        Host.SetTo(Row.Amount, V);
    end;
}

codeunit 95942 "DEC FieldWrite Probe"
{
    var
        Host: Codeunit "DEC FieldWrite Host";
        GRow: Record "DEC FieldWrite Row";
        CopyAmount: Decimal;

    procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Result: TextBuilder;
        V: Decimal;
    begin
        foreach V in Values() do begin
            if Result.Length() > 0 then
                Result.Append(' | ');
            Result.Append(OneValue(Name, V));
        end;
        Observer.Observe(Name, Result.ToText());
    end;

    procedure TempCell(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        TempRow: Record "DEC FieldWrite Row" temporary;
        Result: TextBuilder;
        V: Decimal;
        Ok: Boolean;
    begin
        foreach V in Values() do begin
            if Result.Length() > 0 then
                Result.Append(' | ');
            Clear(TempRow);
            TempRow.Amount := 1;
            ClearLastError();
            Ok := TryRow(Name, V, TempRow);
            Result.Append(Outcome(Ok, TempRow.Amount));
        end;
        Observer.Observe('temp ' + Name, Result.ToText());
    end;

    // The whole error text of a field write under each global language, for -10,000,000,000,000,000.
    procedure LanguageText(var Observer: Codeunit "Probe Observer"; Language: Integer)
    var
        Row: Record "DEC FieldWrite Row";
        Ok: Boolean;
    begin
        Row.Amount := 1;
        GlobalLanguage(Language);
        Ok := TryRow('direct assign', -10000000000000000.0, Row);
        GlobalLanguage(1033);
        if Ok then
            Observer.Observe('text ' + Format(Language), 'no error')
        else
            Observer.Observe('text ' + Format(Language), GetLastErrorText());
    end;

    local procedure Values() L: List of [Decimal]
    begin
        L.Add(10000000000000000.0);
        L.Add(-10000000000000000.0);
        L.Add(999999999999999.991);
        L.Add(-999999999999999.995);
        L.Add(999999999999999.99);
    end;

    local procedure OneValue(Name: Text; V: Decimal): Text
    var
        Row: Record "DEC FieldWrite Row";
        TT: Record "DEC FieldWrite Temp Row";
        RR: RecordRef;
        FR: FieldRef;
        Field: Text;
        Ok: Boolean;
    begin
        GRow.Amount := 1;
        if Name.StartsWith('stored ') then
            exit(Stored(Name, V));
        if Name.StartsWith('temptable ') then begin
            TT.Amount := 1;
            TT.Dp02 := 1;
            ClearLastError();
            Ok := TryTempTable(Name, V, TT);
            if Name.Contains('Dp02') then
                exit(Outcome(Ok, TT.Dp02));
            exit(Outcome(Ok, TT.Amount));
        end;
        if Name.StartsWith('property ') then begin
            // The field through a FieldRef: set to 1 before, read after.
            Field := Name.Split(' ').Get(2);
            RR.GetTable(Row);
            FR := RR.Field(FieldNo(Field));
            FR.Value := 1;
            RR.SetTable(Row);
            ClearLastError();
            Ok := TryProperty(Name, V, Row);
            RR.GetTable(Row);
            FR := RR.Field(FieldNo(Field));
            exit(Outcome(Ok, FR.Value()));
        end;
        Row.Amount := 1;
        ClearLastError();
        Ok := TryRow(Name, V, Row);
        GlobalLanguage(1033);
        exit(Outcome(Ok, Row.Amount));
    end;

    local procedure FieldNo(Field: Text): Integer
    var
        Names: List of [Text];
    begin
        if Field = 'ExtAmount' then
            exit(95938);
        Names.AddRange('Id', 'Amount', 'Capt', 'Max100', 'MinM100', 'Dp02', 'Dp00', 'Blank', 'Init', 'AutoF', 'NoEdit', 'MinMax', 'CaptDp', 'Trig', 'Total', 'Flt');
        exit(Names.IndexOf(Field));
    end;

    local procedure Outcome(Ok: Boolean; After: Decimal): Text
    var
        T: Text;
        Before: Text;
        Behind: Text;
    begin
        if Ok then
            exit(Show(After));
        T := GetLastErrorText();
        Before := 'The value of Decimal parameter  is outside of the permitted range. The current value is: ';
        Behind := '. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.';
        if (GetLastErrorCode() = 'OutsidePermittedRange') and T.StartsWith(Before) and T.EndsWith(Behind) then
            exit('raises ' + CopyStr(T, StrLen(Before) + 1, StrLen(T) - StrLen(Before) - StrLen(Behind)) + ', ' + Show(After));
        Before := 'Der Wert des Decimal-Parameters  liegt außerhalb des zulässigen Bereichs. Der aktuelle Wert ist: ';
        Behind := '. Der zulässige Bereich ist: -999,999,999,999,999.99 bis 999,999,999,999,999.99.';
        if (GetLastErrorCode() = 'OutsidePermittedRange') and T.StartsWith(Before) and T.EndsWith(Behind) then
            exit('raises in German ' + CopyStr(T, StrLen(Before) + 1, StrLen(T) - StrLen(Before) - StrLen(Behind)) + ', ' + Show(After));
        Before := 'The value of Numeric parameter  is outside of the permitted range. The current value is: ';
        Behind := '. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.';
        if (GetLastErrorCode() = 'OutsidePermittedRange') and T.StartsWith(Before) and T.EndsWith(Behind) then
            exit('raises for a Numeric ' + CopyStr(T, StrLen(Before) + 1, StrLen(T) - StrLen(Before) - StrLen(Behind)) + ', ' + Show(After));
        exit('E: ' + T + ' [' + GetLastErrorCode() + '], ' + Show(After));
    end;

    // Format raises past the range, so such a value is shown divided by 10^15.
    local procedure Show(X: Decimal): Text
    begin
        if (X > 999999999999999.99) or (X < -999999999999999.99) then
            exit('big ' + Format(X / 1000000000000000.0, 0, 9) + ' e15');
        exit(Format(X, 0, 9));
    end;

    [TryFunction]
    local procedure TryRow(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    begin
        case Name.Split(' ').Get(1) of
            'direct':
                Direct(Name, V, Row);
            'var':
                VarWrite(Name, Row.Amount, V);
            'route':
                Route(Name, V, Row);
            'text':
                Texts(Name, V, Row);
            'other':
                Others(Name, V, Row);
            'holder':
                Holders(Name, V, Row);
            'loop':
                Loops(Name, V, Row);
            'biginteger':
                BigIntegers(Name, V, Row);
            'language':
                begin
                    GlobalLanguage(1031);
                    Languages(Name, V, Row);
                end;
        end;
    end;

    local procedure Direct(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        L: List of [Decimal];
        M: Dictionary of [Integer, Decimal];
        RR: RecordRef;
        FR: FieldRef;
        A: Variant;
        D: Decimal;
    begin
        L.Add(V);
        M.Add(1, V);
        case Name of
            'direct assign':
                Row.Amount := V;
            'direct plus':
                Row.Amount += V;
            'direct minus':
                Row.Amount -= -V;
            'direct times':
                Row.Amount *= V;
            'direct divide':
                Row.Amount /= 1 / V;
            'direct plus explicit':
                Row.Amount := Row.Amount + V;
            'direct minus explicit':
                Row.Amount := Row.Amount - (-V);
            'direct validate':
                Row.Validate(Amount, V);
            'direct validate variant':
                begin
                    A := V;
                    Row.Validate(Amount, A);
                end;
            'direct fieldref value':
                begin
                    RR.GetTable(Row);
                    FR := RR.Field(2);
                    FR.Value := V;
                    RR.SetTable(Row);
                end;
            'direct fieldref validate':
                begin
                    RR.GetTable(Row);
                    FR := RR.Field(2);
                    FR.Validate(V);
                    RR.SetTable(Row);
                end;
            'direct variant':
                begin
                    A := V;
                    Row.Amount := A;
                end;
            'direct list get':
                L.Get(1, Row.Amount);
            'direct list get used':
                if not L.Get(1, Row.Amount) then
                    Row.Amount := LastErrorMark();
            'direct list set':
                L.Set(1, 5, Row.Amount);
            'direct list set used':
                if not L.Set(1, 5, Row.Amount) then
                    Row.Amount := LastErrorMark();
            'direct list set element':
                begin
                    if not L.Set(1, 5, Row.Amount) then;
                    L.Get(1, D);
                    Row.Amount := D;
                end;
            'direct dictionary set':
                M.Set(1, 5, Row.Amount);
            'direct dictionary set used':
                if not M.Set(1, 5, Row.Amount) then
                    Row.Amount := LastErrorMark();
            'direct dictionary get':
                M.Get(1, Row.Amount);
            'direct dictionary get used':
                if not M.Get(1, Row.Amount) then
                    Row.Amount := LastErrorMark();
        end;
    end;

    // 7 when the last error is the range error, the mark of a Get that answered false; 8 for any other last error.
    local procedure LastErrorMark(): Decimal
    begin
        if GetLastErrorCode() = 'OutsidePermittedRange' then
            exit(7);
        exit(8);
    end;

    local procedure VarWrite(Name: Text; var X: Decimal; V: Decimal)
    var
        L: List of [Decimal];
        M: Dictionary of [Integer, Decimal];
        A: Variant;
        D: Decimal;
        I: Integer;
    begin
        L.Add(V);
        L.Add(V);
        M.Add(1, V);
        case Name of
            'var param':
                X := V;
            'var literal':
                X := -10000000000000000.0;
            'var local':
                begin
                    D := V;
                    X := D;
                end;
            'var expression':
                X := V + 0;
            'var negated':
                X := -V;
            'var function result':
                X := Same(V);
            'var variant':
                begin
                    A := V;
                    X := A;
                end;
            'var plus':
                X += V;
            'var minus':
                X -= -V;
            'var times':
                X *= V;
            'var divide':
                X /= 1 / V;
            'var plus reversed':
                X := V + X;
            'var list get':
                L.Get(1, X);
            'var list get second':
                L.Get(2, X);
            'var list get used':
                if not L.Get(1, X) then
                    X := LastErrorMark();
            'var list set':
                L.Set(1, 5, X);
            'var list set used':
                if not L.Set(1, 5, X) then
                    X := LastErrorMark();
            'var dictionary set':
                M.Set(1, 5, X);
            'var dictionary set used':
                if not M.Set(1, 5, X) then
                    X := LastErrorMark();
            'var dictionary get':
                M.Get(1, X);
            'var dictionary get used':
                if not M.Get(1, X) then
                    X := LastErrorMark();
            'var foreach':
                foreach X in L do;
            'var for':
                for X := Round(V, 1) to Round(V, 1) do;
            'var in range then past':
                begin
                    X := 5;
                    X := V;
                end;
            'var same then past':
                begin
                    X := 1;
                    X := V;
                end;
            'var clear then past':
                begin
                    Clear(X);
                    X := V;
                end;
            'var evaluate then past':
                begin
                    Evaluate(X, '4');
                    X := V;
                end;
            'var loop then past':
                begin
                    for I := 1 to 3 do
                        X := I;
                    X := V;
                end;
            'var past then back':
                begin
                    X := V;
                    X := 5;
                end;
            'var trapped then back':
                begin
                    if Host.TrySetTo(X, V) then;
                    X += 6;
                end;
            'var passed on':
                Host.SetTo(X, V);
            'var passed on twice':
                begin
                    Host.SetTo(X, 5);
                    Host.SetTo(X, V);
                end;
            'var passed on then past':
                begin
                    Host.SetTo(X, 5);
                    X := V;
                end;
        end;
    end;

    local procedure Same(V: Decimal): Decimal
    begin
        exit(V);
    end;

    [TryFunction]
    local procedure TryProperty(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    begin
        case Name of
            'property Capt var':
                Host.SetTo(Row.Capt, V);
            'property Capt assign':
                Row.Capt := V;
            'property Max100 var':
                Host.SetTo(Row.Max100, V);
            'property Max100 assign':
                Row.Max100 := V;
            'property MinM100 var':
                Host.SetTo(Row.MinM100, V);
            'property MinM100 assign':
                Row.MinM100 := V;
            'property Dp02 var':
                Host.SetTo(Row.Dp02, V);
            'property Dp02 assign':
                Row.Dp02 := V;
            'property Dp00 var':
                Host.SetTo(Row.Dp00, V);
            'property Dp00 assign':
                Row.Dp00 := V;
            'property Blank var':
                Host.SetTo(Row.Blank, V);
            'property Blank assign':
                Row.Blank := V;
            'property Init var':
                Host.SetTo(Row.Init, V);
            'property Init assign':
                Row.Init := V;
            'property AutoF var':
                Host.SetTo(Row.AutoF, V);
            'property AutoF assign':
                Row.AutoF := V;
            'property NoEdit var':
                Host.SetTo(Row.NoEdit, V);
            'property NoEdit assign':
                Row.NoEdit := V;
            'property MinMax var':
                Host.SetTo(Row.MinMax, V);
            'property MinMax assign':
                Row.MinMax := V;
            'property CaptDp var':
                Host.SetTo(Row.CaptDp, V);
            'property CaptDp assign':
                Row.CaptDp := V;
            'property Trig var':
                Host.SetTo(Row.Trig, V);
            'property Trig assign':
                Row.Trig := V;
            'property Total var':
                Host.SetTo(Row.Total, V);
            'property Total assign':
                Row.Total := V;
            'property Flt var':
                Host.SetTo(Row.Flt, V);
            'property Flt assign':
                Row.Flt := V;
            'property ExtAmount var':
                Host.SetTo(Row.ExtAmount, V);
            'property ExtAmount assign':
                Row.ExtAmount := V;
        end;
    end;

    [TryFunction]
    local procedure TryTempTable(Name: Text; V: Decimal; var TT: Record "DEC FieldWrite Temp Row")
    begin
        case Name of
            'temptable Amount var':
                Host.SetTo(TT.Amount, V);
            'temptable Amount assign':
                TT.Amount := V;
            'temptable Amount plus':
                TT.Amount += V;
            'temptable Dp02 var':
                Host.SetTo(TT.Dp02, V);
            'temptable Dp02 assign':
                TT.Dp02 := V;
        end;
    end;

    local procedure Route(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        Rows: array[2] of Record "DEC FieldWrite Row";
        SetterI: Interface "DEC FieldWrite Setter";
        SetterPage: Page "DEC FieldWrite Page";
        SetterReport: Report "DEC FieldWrite Report";
        D: Decimal;
    begin
        case Name of
            'route codeunit':
                Host.SetTo(Row.Amount, V);
            'route interface':
                begin
                    SetterI := Host;
                    SetterI.SetTo(Row.Amount, V);
                end;
            'route try statement':
                Host.TrySetTo(Row.Amount, V);
            'route try used':
                if not Host.TrySetTo(Row.Amount, V) then
                    Row.Amount += 1 + LastErrorMark();
            'route nondebuggable callee':
                Host.SetToNonDebuggable(Row.Amount, V);
            'route nondebuggable caller':
                Host.RowNonDebuggable(Row, V);
            'route returning':
                if Host.SetToReturning(Row.Amount, V) then;
            'route second parameter':
                Host.SetBoth(D, Row.Amount, V);
            'route integration event':
                Host.OnIntegration(Row.Amount, V);
            'route event with sender':
                Host.OnWithSender(Row.Amount, V);
            'route business event':
                Host.RaiseBusiness(Row.Amount, V);
            'route internal event':
                Host.RaiseInternal(Row.Amount, V);
            'route table callee':
                Row.SetTo(Row.Amount, V);
            'route table own field':
                Row.OwnField(V);
            'route table own rec':
                Row.OwnRec(V);
            'route page callee':
                SetterPage.SetTo(Row.Amount, V);
            'route page caller':
                SetterPage.CallHost(Row, V);
            'route report callee':
                SetterReport.SetTo(Row.Amount, V);
            'route report caller':
                SetterReport.CallHost(Row, V);
            'route record by value':
                if Host.TryRowByValue(Row, V, D) then
                    Row.Amount := D
                else
                    Row.Amount := LastErrorMark();
            'route record array':
                begin
                    Rows[2].Amount := 1;
                    if Host.TrySetTo(Rows[2].Amount, V) then
                        Row.Amount := Rows[2].Amount
                    else
                        Row.Amount := 10 * Rows[2].Amount + LastErrorMark();
                end;
            'route global record':
                if Host.TrySetTo(GRow.Amount, V) then
                    Row.Amount := GRow.Amount
                else
                    Row.Amount := 10 * GRow.Amount + LastErrorMark();
        end;
    end;

    // Writes into a field that no assignment does. A `var X: Variant` parameter takes no Decimal field: AL0133.
    local procedure Others(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        TempBlobRow: Record "DEC FieldWrite Row" temporary;
        InStr: InStream;
        OutStr: OutStream;
        Sign: Text;
    begin
        if V < 0 then
            Sign := '-';
        case Name of
            'other modifyall temporary':
                begin
                    TempBlobRow.Amount := 1;
                    TempBlobRow.Insert();
                    TempBlobRow.ModifyAll(Amount, V);
                    TempBlobRow.FindFirst();
                    Row.Amount := TempBlobRow.Amount;
                end;
            'other modifyall temporary no row':
                TempBlobRow.ModifyAll(Amount, V);
            'other outstream write':
                begin
                    TempBlobRow.Picture.CreateOutStream(OutStr);
                    OutStr.Write(V);
                end;
            'other instream read':
                begin
                    TempBlobRow.Picture.CreateOutStream(OutStr);
                    OutStr.Write(V);
                    TempBlobRow.Picture.CreateInStream(InStr);
                    InStr.Read(Row.Amount);
                end;
            'other evaluate 22 digits':
                Evaluate(Row.Amount, Sign + '1000000000000000000000', 9);
            'other evaluate groups':
                Evaluate(Row.Amount, Sign + '10,000,000,000,000,000');
        end;
    end;

    // Cells with stored rows. The error at the end rolls the rows back.
    local procedure Stored(Name: Text; V: Decimal): Text
    var
        After: Decimal;
        Ok: Boolean;
    begin
        After := 1;
        ClearLastError();
        asserterror
        begin
            StoredCell(Name, V, After);
            Ok := true;
            Error('done');
        end;
        exit(Outcome(Ok, After));
    end;

    // Two rows with the largest value in range, of the sign of V, or with 1 when V is in range. After is 3 when a value past the
    // range was read into the record and the next write starts.
    local procedure StoredCell(Name: Text; V: Decimal; var After: Decimal)
    var
        Row: Record "DEC FieldWrite Row";
        Target: Record "DEC FieldWrite Row";
        TempRow: Record "DEC FieldWrite Row" temporary;
    begin
        Row.Amount := 1;
        if V > 999999999999999.99 then
            Row.Amount := 999999999999999.99;
        if V < 0 then
            Row.Amount := -999999999999999.99;
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        case Name of
            'stored modifyall',
            'stored modifyall trigger',
            'stored modifyall no row',
            'stored modifyall no row trigger':
                begin
                    if Name.StartsWith('stored modifyall no row') then
                        Row.SetRange(Id, 7);
                    Row.ModifyAll(Amount, V, Name.EndsWith(' trigger'));
                    Row.Reset();
                    Row.FindFirst();
                    After := Row.Amount;
                    exit;
                end;
            'stored calcfields',
            'stored calcfields assign':
                begin
                    Row.CalcFields(Total);
                    After := Row.Total;
                    if Name = 'stored calcfields assign' then begin
                        After := 3;
                        Target.Capt := Row.Total;
                        After := Target.Capt;
                    end;
                    exit;
                end;
            'stored autocalcfields':
                begin
                    Row.SetAutoCalcFields(Total);
                    Row.FindFirst();
                    After := Row.Total;
                    exit;
                end;
        end;
        Row.CalcSums(Amount);
        After := Row.Amount;
        case Name of
            'stored calcsums':
                exit;
        end;
        After := 3;
        case Name of
            'stored calcsums assign':
                Target.Amount := Row.Amount;
            'stored calcsums transferfields':
                Target.TransferFields(Row);
            'stored calcsums record assign':
                Target := Row;
            'stored calcsums insert':
                begin
                    Row.Id := 3;
                    Row.Insert();
                    Target.Get(3);
                end;
            'stored calcsums modify':
                begin
                    Row.FindFirst();
                    Target.Copy(Row);
                    Target.CalcSums(Amount);
                    Target.Modify();
                    Target.Get(Row.Id);
                end;
            'stored calcsums insert temporary':
                begin
                    TempRow.TransferFields(Row);
                    TempRow.Insert();
                    Clear(TempRow);
                    TempRow.FindFirst();
                    Target.Amount := 5;
                    Target.TransferFields(TempRow);
                end;
        end;
        After := Target.Amount;
    end;

    local procedure Holders(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        Rows: array[2] of Record "DEC FieldWrite Row";
    begin
        Rows[2].Amount := 1;
        case Name of
            'holder global assign',
            'holder global plus',
            'holder global minus',
            'holder global validate':
                if TryGlobal(Name, V) then
                    Row.Amount := GRow.Amount
                else
                    Row.Amount := 10 * GRow.Amount + LastErrorMark();
            'holder table procedure':
                Row.AssignOwn(V);
            'holder table trigger':
                Row.AssignInTrigger(V);
            'holder by value assign',
            'holder by value plus',
            'holder by value validate',
            'holder by value fieldref':
                if TryByValue(Name, V, Row) then
                    Row.Amount := CopyAmount
                else
                    Row.Amount := LastErrorMark();
            else
                if TryElement(Name, V, Rows) then
                    Row.Amount := Rows[2].Amount
                else
                    Row.Amount := 10 * Rows[2].Amount + LastErrorMark();
        end;
    end;

    [TryFunction]
    local procedure TryGlobal(Name: Text; V: Decimal)
    begin
        case Name of
            'holder global assign':
                GRow.Amount := V;
            'holder global plus':
                GRow.Amount += V;
            'holder global minus':
                GRow.Amount -= -V;
            'holder global validate':
                GRow.Validate(Amount, V);
        end;
    end;

    [TryFunction]
    local procedure TryElement(Name: Text; V: Decimal; var Rows: array[2] of Record "DEC FieldWrite Row")
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        case Name of
            'holder element assign':
                Rows[2].Amount := V;
            'holder element plus':
                Rows[2].Amount += V;
            'holder element validate':
                Rows[2].Validate(Amount, V);
            'holder element fieldref':
                begin
                    RR.GetTable(Rows[2]);
                    FR := RR.Field(2);
                    FR.Value := V;
                    RR.SetTable(Rows[2]);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryByValue(Name: Text; V: Decimal; Row: Record "DEC FieldWrite Row")
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        case Name of
            'holder by value assign':
                Row.Amount := V;
            'holder by value plus':
                Row.Amount += V;
            'holder by value validate':
                Row.Validate(Amount, V);
            'holder by value fieldref':
                begin
                    RR.GetTable(Row);
                    FR := RR.Field(2);
                    FR.Value := V;
                    RR.SetTable(Row);
                end;
        end;
        CopyAmount := Row.Amount;
    end;

    local procedure Loops(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    begin
        case Name of
            'loop for field':
                for Row.Amount := Round(V, 1) to Round(V, 1) do;
            'loop for field step':
                for Row.Amount := 999999999999998.0 to 1000000000000001.0 do;
            'loop for field downto':
                for Row.Amount := -999999999999998.0 downto -1000000000000001.0 do;
            'loop for var step':
                ForUp(Row.Amount);
            'loop for var downto':
                ForDown(Row.Amount);
        end;
    end;

    local procedure ForUp(var X: Decimal)
    begin
        for X := 999999999999998.0 to 1000000000000001.0 do;
    end;

    local procedure ForDown(var X: Decimal)
    begin
        for X := -999999999999998.0 downto -1000000000000001.0 do;
    end;

    // The value is 10,000,000,000,000,000 with the sign of V.
    local procedure BigIntegers(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        RR: RecordRef;
        FR: FieldRef;
        B: BigInteger;
    begin
        B := 10000000000000000L;
        if V < 0 then
            B := -B;
        case Name of
            'biginteger assign':
                Row.Amount := B;
            'biginteger plus':
                Row.Amount += B;
            'biginteger validate':
                Row.Validate(Amount, B);
            'biginteger fieldref value':
                begin
                    RR.GetTable(Row);
                    FR := RR.Field(2);
                    FR.Value := B;
                    RR.SetTable(Row);
                end;
            'biginteger fieldref validate':
                begin
                    RR.GetTable(Row);
                    FR := RR.Field(2);
                    FR.Validate(B);
                    RR.SetTable(Row);
                end;
            'biginteger var':
                Host.SetTo(Row.Amount, B);
        end;
    end;

    // With the global language 1031 (German) at the write.
    local procedure Languages(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        L: List of [Decimal];
        T: Text;
    begin
        L.Add(V);
        case Name of
            'language assign':
                Row.Amount := V;
            'language plus':
                Row.Amount += V;
            'language validate':
                Row.Validate(Amount, V);
            'language var':
                Host.SetTo(Row.Amount, V);
            'language list get':
                L.Get(1, Row.Amount);
            'language format':
                begin
                    T := Format(V, 0, 9);
                    Evaluate(Row.Amount, T, 9);
                end;
        end;
    end;

    local procedure Texts(Name: Text; V: Decimal; var Row: Record "DEC FieldWrite Row")
    var
        D: Decimal;
        T: Text;
    begin
        case Name of
            'text format':
                begin
                    T := Format(V);
                    Evaluate(Row.Amount, T.Trim());
                end;
            'text format 1':
                begin
                    T := Format(V, 0, 1);
                    Evaluate(Row.Amount, T.Trim());
                end;
            'text format 2':
                begin
                    T := Format(V, 0, 2);
                    Evaluate(Row.Amount, T.Trim());
                end;
            'text format 9':
                begin
                    T := Format(V, 0, 9);
                    Evaluate(Row.Amount, T, 9);
                end;
            'text format length':
                begin
                    T := Format(V, 30);
                    Evaluate(Row.Amount, T.Trim());
                end;
            'text evaluate':
                begin
                    Evaluate(D, Written(V), 9);
                    Row.Amount := D;
                end;
            'text evaluate 0':
                begin
                    Evaluate(D, Written(V));
                    Row.Amount := D;
                end;
            'text evaluate used':
                if Evaluate(D, Written(V), 9) then
                    Row.Amount := D
                else
                    Row.Amount := 6;
            'text evaluate field':
                Evaluate(Row.Amount, Written(V), 9);
            'text evaluate plus':
                begin
                    Evaluate(D, WrittenAs('plus', V));
                    Row.Amount := D;
                end;
            'text evaluate plus field':
                Evaluate(Row.Amount, WrittenAs('plus', V));
            'text evaluate groups':
                begin
                    Evaluate(D, WrittenAs('groups', V));
                    Row.Amount := D;
                end;
            'text evaluate groups field':
                Evaluate(Row.Amount, WrittenAs('groups', V));
            'text evaluate blanks':
                begin
                    Evaluate(D, WrittenAs('blanks', V));
                    Row.Amount := D;
                end;
            'text evaluate blanks field':
                Evaluate(Row.Amount, WrittenAs('blanks', V));
            'text evaluate digits':
                begin
                    Evaluate(D, WrittenAs('digits', V));
                    Row.Amount := D;
                end;
            'text evaluate digits field':
                Evaluate(Row.Amount, WrittenAs('digits', V));
        end;
    end;

    // The digits of a value of Values.
    // Other texts of a value: a plus sign instead of a minus or nothing, digit groups, blanks around it, more than 18 digits.
    local procedure WrittenAs(Form: Text; V: Decimal): Text
    var
        T: Text;
        I: Integer;
    begin
        T := Written(V);
        case Form of
            'plus':
                exit('+' + T.TrimStart('-'));
            'blanks':
                exit('  ' + T + '  ');
            'digits':
                if T.Contains('.') then
                    exit(T + '00001')
                else
                    exit(T + '.00001');
        end;
        I := StrPos(T + '.', '.') - 3;
        while I > 1 + StrLen(T) - StrLen(T.TrimStart('-')) do begin
            T := CopyStr(T, 1, I - 1) + ',' + CopyStr(T, I);
            I -= 3;
        end;
        exit(T);
    end;

    local procedure Written(V: Decimal): Text
    begin
        case V of
            10000000000000000.0:
                exit('10000000000000000');
            -10000000000000000.0:
                exit('-10000000000000000');
            999999999999999.991:
                exit('999999999999999.991');
            -999999999999999.995:
                exit('-999999999999999.995');
        end;
        exit('999999999999999.99');
    end;
}

codeunit 95943 "DEC FieldWrite Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Direct_Assign_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct assign');
        Probe.Cell(Observer, 'direct variant');
        Probe.TempCell(Observer, 'direct assign');
        Probe.TempCell(Observer, 'direct variant');

        Observer.Expect('direct assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Direct_Operators_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct plus');
        Probe.Cell(Observer, 'direct minus');
        Probe.Cell(Observer, 'direct times');
        Probe.Cell(Observer, 'direct divide');
        Probe.Cell(Observer, 'direct plus explicit');
        Probe.Cell(Observer, 'direct minus explicit');
        Probe.TempCell(Observer, 'direct plus');
        Probe.TempCell(Observer, 'direct minus');
        Probe.TempCell(Observer, 'direct times');
        Probe.TempCell(Observer, 'direct divide');
        Probe.TempCell(Observer, 'direct plus explicit');
        Probe.TempCell(Observer, 'direct minus explicit');

        Observer.Expect('direct plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('direct minus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('direct times', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct divide', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Expect('direct plus explicit', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('direct minus explicit', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp direct plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp direct minus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp direct times', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct divide', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Expect('temp direct plus explicit', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp direct minus explicit', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Direct_ValidateAndFieldRef_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct validate');
        Probe.Cell(Observer, 'direct validate variant');
        Probe.Cell(Observer, 'direct fieldref value');
        Probe.Cell(Observer, 'direct fieldref validate');
        Probe.TempCell(Observer, 'direct validate');
        Probe.TempCell(Observer, 'direct validate variant');
        Probe.TempCell(Observer, 'direct fieldref value');
        Probe.TempCell(Observer, 'direct fieldref validate');

        Observer.Expect('direct validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct validate variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct fieldref value', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct fieldref validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct validate variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct fieldref value', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct fieldref validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Direct_ListGet_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct list get');
        Probe.Cell(Observer, 'direct list get used');
        Probe.TempCell(Observer, 'direct list get');
        Probe.TempCell(Observer, 'direct list get used');

        Observer.Expect('direct list get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct list get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp direct list get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct list get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Direct_DictionaryGet_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct dictionary get');
        Probe.Cell(Observer, 'direct dictionary get used');
        Probe.TempCell(Observer, 'direct dictionary get');
        Probe.TempCell(Observer, 'direct dictionary get used');

        Observer.Expect('direct dictionary get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct dictionary get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp direct dictionary get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct dictionary get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_Values_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var param');
        Probe.Cell(Observer, 'var literal');
        Probe.Cell(Observer, 'var local');
        Probe.Cell(Observer, 'var expression');
        Probe.Cell(Observer, 'var negated');
        Probe.Cell(Observer, 'var function result');
        Probe.Cell(Observer, 'var variant');
        Probe.TempCell(Observer, 'var param');
        Probe.TempCell(Observer, 'var literal');
        Probe.TempCell(Observer, 'var local');
        Probe.TempCell(Observer, 'var expression');
        Probe.TempCell(Observer, 'var negated');
        Probe.TempCell(Observer, 'var function result');
        Probe.TempCell(Observer, 'var variant');

        Observer.Expect('var param', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var literal', 'raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1');
        Observer.Expect('var local', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var expression', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var negated', 'raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -999,999,999,999,999.991, 1 | raises 999,999,999,999,999.995, 1 | -999999999999999.99');
        Observer.Expect('var function result', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var param', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var literal', 'raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1');
        Observer.Expect('temp var local', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var expression', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var negated', 'raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -999,999,999,999,999.991, 1 | raises 999,999,999,999,999.995, 1 | -999999999999999.99');
        Observer.Expect('temp var function result', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var variant', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_Operators_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var plus');
        Probe.Cell(Observer, 'var minus');
        Probe.Cell(Observer, 'var times');
        Probe.Cell(Observer, 'var divide');
        Probe.Cell(Observer, 'var plus reversed');
        Probe.TempCell(Observer, 'var plus');
        Probe.TempCell(Observer, 'var minus');
        Probe.TempCell(Observer, 'var times');
        Probe.TempCell(Observer, 'var divide');
        Probe.TempCell(Observer, 'var plus reversed');

        Observer.Expect('var plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('var minus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('var times', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var divide', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Expect('var plus reversed', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp var plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp var minus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temp var times', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var divide', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Expect('temp var plus reversed', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_ListGet_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var list get');
        Probe.Cell(Observer, 'var list get second');
        Probe.Cell(Observer, 'var list get used');
        Probe.TempCell(Observer, 'var list get');
        Probe.TempCell(Observer, 'var list get second');
        Probe.TempCell(Observer, 'var list get used');

        Observer.Expect('var list get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var list get second', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var list get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp var list get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var list get second', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var list get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_DictionaryGet_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var dictionary get');
        Probe.Cell(Observer, 'var dictionary get used');
        Probe.TempCell(Observer, 'var dictionary get');
        Probe.TempCell(Observer, 'var dictionary get used');

        Observer.Expect('var dictionary get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var dictionary get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp var dictionary get', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var dictionary get used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_ForeachVariable_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var foreach');
        Probe.TempCell(Observer, 'var foreach');

        Observer.Expect('var foreach', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var foreach', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_ForVariable_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var for');
        Probe.TempCell(Observer, 'var for');

        Observer.Expect('var for', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Expect('temp var for', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_AfterEarlierWrite_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var in range then past');
        Probe.Cell(Observer, 'var same then past');
        Probe.Cell(Observer, 'var clear then past');
        Probe.Cell(Observer, 'var evaluate then past');
        Probe.Cell(Observer, 'var loop then past');
        Probe.TempCell(Observer, 'var in range then past');
        Probe.TempCell(Observer, 'var same then past');
        Probe.TempCell(Observer, 'var clear then past');
        Probe.TempCell(Observer, 'var evaluate then past');
        Probe.TempCell(Observer, 'var loop then past');

        Observer.Expect('var in range then past', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Expect('var same then past', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var clear then past', 'raises 10,000,000,000,000,000, 0 | raises -10,000,000,000,000,000, 0 | raises 999,999,999,999,999.991, 0 | raises -999,999,999,999,999.995, 0 | 999999999999999.99');
        Observer.Expect('var evaluate then past', 'raises 10,000,000,000,000,000, 4 | raises -10,000,000,000,000,000, 4 | raises 999,999,999,999,999.991, 4 | raises -999,999,999,999,999.995, 4 | 999999999999999.99');
        Observer.Expect('var loop then past', 'raises 10,000,000,000,000,000, 3 | raises -10,000,000,000,000,000, 3 | raises 999,999,999,999,999.991, 3 | raises -999,999,999,999,999.995, 3 | 999999999999999.99');
        Observer.Expect('temp var in range then past', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Expect('temp var same then past', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var clear then past', 'raises 10,000,000,000,000,000, 0 | raises -10,000,000,000,000,000, 0 | raises 999,999,999,999,999.991, 0 | raises -999,999,999,999,999.995, 0 | 999999999999999.99');
        Observer.Expect('temp var evaluate then past', 'raises 10,000,000,000,000,000, 4 | raises -10,000,000,000,000,000, 4 | raises 999,999,999,999,999.991, 4 | raises -999,999,999,999,999.995, 4 | 999999999999999.99');
        Observer.Expect('temp var loop then past', 'raises 10,000,000,000,000,000, 3 | raises -10,000,000,000,000,000, 3 | raises 999,999,999,999,999.991, 3 | raises -999,999,999,999,999.995, 3 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_WriteAfterThePastRangeWrite_NeverRuns()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var past then back');
        Probe.Cell(Observer, 'var trapped then back');
        Probe.TempCell(Observer, 'var past then back');
        Probe.TempCell(Observer, 'var trapped then back');

        Observer.Expect('var past then back', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 5');
        Observer.Expect('var trapped then back', '7 | 7 | 7 | 7 | raises 1,000,000,000,000,005.99, 999999999999999.99');
        Observer.Expect('temp var past then back', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 5');
        Observer.Expect('temp var trapped then back', '7 | 7 | 7 | 7 | raises 1,000,000,000,000,005.99, 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Var_PassedOn_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var passed on');
        Probe.Cell(Observer, 'var passed on twice');
        Probe.Cell(Observer, 'var passed on then past');
        Probe.TempCell(Observer, 'var passed on');
        Probe.TempCell(Observer, 'var passed on twice');
        Probe.TempCell(Observer, 'var passed on then past');

        Observer.Expect('var passed on', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var passed on twice', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Expect('var passed on then past', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Expect('temp var passed on', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var passed on twice', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Expect('temp var passed on then past', 'raises 10,000,000,000,000,000, 5 | raises -10,000,000,000,000,000, 5 | raises 999,999,999,999,999.991, 5 | raises -999,999,999,999,999.995, 5 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_Caption_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Capt assign');
        Probe.Cell(Observer, 'property Capt var');

        Observer.Expect('property Capt assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Capt var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_MaxValue_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Max100 assign');
        Probe.Cell(Observer, 'property Max100 var');

        Observer.Expect('property Max100 assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Max100 var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_MinValue_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property MinM100 assign');
        Probe.Cell(Observer, 'property MinM100 var');

        Observer.Expect('property MinM100 assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property MinM100 var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_DecimalPlaces02_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Dp02 assign');
        Probe.Cell(Observer, 'property Dp02 var');

        Observer.Expect('property Dp02 assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Dp02 var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_DecimalPlaces00_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Dp00 assign');
        Probe.Cell(Observer, 'property Dp00 var');

        Observer.Expect('property Dp00 assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Dp00 var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_BlankZero_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Blank assign');
        Probe.Cell(Observer, 'property Blank var');

        Observer.Expect('property Blank assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Blank var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_InitValue_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Init assign');
        Probe.Cell(Observer, 'property Init var');

        Observer.Expect('property Init assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Init var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_AutoFormatType_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property AutoF assign');
        Probe.Cell(Observer, 'property AutoF var');

        Observer.Expect('property AutoF assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property AutoF var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_NotEditable_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property NoEdit assign');
        Probe.Cell(Observer, 'property NoEdit var');

        Observer.Expect('property NoEdit assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property NoEdit var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_MinAndMaxValue_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property MinMax assign');
        Probe.Cell(Observer, 'property MinMax var');

        Observer.Expect('property MinMax assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property MinMax var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_CaptionAndDecimalPlaces_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property CaptDp assign');
        Probe.Cell(Observer, 'property CaptDp var');

        Observer.Expect('property CaptDp assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property CaptDp var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_OnValidateTrigger_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Trig assign');
        Probe.Cell(Observer, 'property Trig var');

        Observer.Expect('property Trig assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Trig var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_FlowField_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Total assign');
        Probe.Cell(Observer, 'property Total var');

        Observer.Expect('property Total assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Total var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_FlowFilter_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property Flt assign');
        Probe.Cell(Observer, 'property Flt var');

        Observer.Expect('property Flt assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property Flt var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Property_TableExtensionField_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'property ExtAmount assign');
        Probe.Cell(Observer, 'property ExtAmount var');

        Observer.Expect('property ExtAmount assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('property ExtAmount var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure TemporaryTableType_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'temptable Amount assign');
        Probe.Cell(Observer, 'temptable Amount plus');
        Probe.Cell(Observer, 'temptable Amount var');
        Probe.Cell(Observer, 'temptable Dp02 assign');
        Probe.Cell(Observer, 'temptable Dp02 var');

        Observer.Expect('temptable Amount assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temptable Amount plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises 1,000,000,000,000,000.99, 1');
        Observer.Expect('temptable Amount var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temptable Dp02 assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temptable Dp02 var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_CodeunitAndInterface_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route codeunit');
        Probe.Cell(Observer, 'route interface');
        Probe.Cell(Observer, 'route returning');
        Probe.Cell(Observer, 'route second parameter');
        Probe.TempCell(Observer, 'route codeunit');
        Probe.TempCell(Observer, 'route interface');
        Probe.TempCell(Observer, 'route returning');
        Probe.TempCell(Observer, 'route second parameter');

        Observer.Expect('route codeunit', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route interface', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route returning', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route second parameter', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route codeunit', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route interface', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route returning', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route second parameter', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a TryFunction whose var parameter is the field raises for a value past the range; with its result used it answers false, and the field keeps its value.
    procedure Route_TryFunction_PastRange_IsTrapped()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route try statement');
        Probe.Cell(Observer, 'route try used');
        Probe.TempCell(Observer, 'route try statement');
        Probe.TempCell(Observer, 'route try used');

        Observer.Expect('route try statement', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route try used', '9 | 9 | 9 | 9 | 999999999999999.99');
        Observer.Expect('temp route try statement', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route try used', '9 | 9 | 9 | 9 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_NonDebuggable_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route nondebuggable callee');
        Probe.Cell(Observer, 'route nondebuggable caller');
        Probe.TempCell(Observer, 'route nondebuggable callee');
        Probe.TempCell(Observer, 'route nondebuggable caller');

        Observer.Expect('route nondebuggable callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route nondebuggable caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route nondebuggable callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route nondebuggable caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_Events_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route integration event');
        Probe.Cell(Observer, 'route event with sender');
        Probe.Cell(Observer, 'route business event');
        Probe.Cell(Observer, 'route internal event');
        Probe.TempCell(Observer, 'route integration event');
        Probe.TempCell(Observer, 'route event with sender');
        Probe.TempCell(Observer, 'route business event');
        Probe.TempCell(Observer, 'route internal event');

        Observer.Expect('route integration event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route event with sender', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route business event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route internal event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route integration event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route event with sender', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route business event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route internal event', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_TableProcedure_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route table callee');
        Probe.Cell(Observer, 'route table own field');
        Probe.Cell(Observer, 'route table own rec');
        Probe.TempCell(Observer, 'route table callee');
        Probe.TempCell(Observer, 'route table own field');
        Probe.TempCell(Observer, 'route table own rec');

        Observer.Expect('route table callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route table own field', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route table own rec', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route table callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route table own field', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route table own rec', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_PageAndReport_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route page callee');
        Probe.Cell(Observer, 'route page caller');
        Probe.Cell(Observer, 'route report callee');
        Probe.Cell(Observer, 'route report caller');
        Probe.TempCell(Observer, 'route page callee');
        Probe.TempCell(Observer, 'route page caller');
        Probe.TempCell(Observer, 'route report callee');
        Probe.TempCell(Observer, 'route report caller');

        Observer.Expect('route page callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route page caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route report callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('route report caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route page callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route page caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route report callee', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp route report caller', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Route_OtherRecordHolders_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'route record by value');
        Probe.Cell(Observer, 'route record array');
        Probe.Cell(Observer, 'route global record');

        Observer.Expect('route record by value', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('route record array', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Expect('route global record', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Format of a Decimal past the range raises the range error; the largest value in range is formatted and reads back.
    procedure Text_Format_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'text format');
        Probe.Cell(Observer, 'text format 1');
        Probe.Cell(Observer, 'text format 2');
        Probe.Cell(Observer, 'text format 9');
        Probe.Cell(Observer, 'text format length');

        Observer.Expect('text format', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('text format 1', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('text format 2', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('text format 9', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('text format length', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Evaluate rejects a text past the range, also with its result used; the largest value in range is read.
    procedure Text_Evaluate_PastRange_Fails()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'text evaluate');
        Probe.Cell(Observer, 'text evaluate 0');
        Probe.Cell(Observer, 'text evaluate used');
        Probe.Cell(Observer, 'text evaluate field');

        Observer.Expect('text evaluate', 'E: The value "10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999999999999999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999999999999999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate 0', 'E: The value "10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999999999999999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999999999999999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate used', '6 | 6 | 6 | 6 | 999999999999999.99');
        Observer.Expect('text evaluate field', 'E: The value "10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999999999999999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999999999999999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Holder_ArrayElement_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'holder element assign');
        Probe.Cell(Observer, 'holder element plus');
        Probe.Cell(Observer, 'holder element validate');
        Probe.Cell(Observer, 'holder element fieldref');

        Observer.Expect('holder element assign', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Expect('holder element plus', '17 | 17 | 17 | -999999999999998.995 | 17');
        Observer.Expect('holder element validate', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Expect('holder element fieldref', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Holder_ByValueParameter_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'holder by value assign');
        Probe.Cell(Observer, 'holder by value plus');
        Probe.Cell(Observer, 'holder by value validate');
        Probe.Cell(Observer, 'holder by value fieldref');

        Observer.Expect('holder by value assign', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('holder by value plus', '7 | 7 | 7 | -999999999999998.995 | 7');
        Observer.Expect('holder by value validate', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('holder by value fieldref', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Holder_TableOwnRecord_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'holder table procedure');
        Probe.Cell(Observer, 'holder table trigger');

        Observer.Expect('holder table procedure', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('holder table trigger', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Holder_GlobalRecord_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'holder global assign');
        Probe.Cell(Observer, 'holder global plus');
        Probe.Cell(Observer, 'holder global minus');
        Probe.Cell(Observer, 'holder global validate');

        Observer.Expect('holder global assign', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Expect('holder global plus', '17 | 17 | 17 | -999999999999998.995 | 17');
        Observer.Expect('holder global minus', '17 | 17 | 17 | -999999999999998.995 | 17');
        Observer.Expect('holder global validate', '17 | 17 | 17 | 17 | 999999999999999.99');
        Observer.Verify();
    end;

    // The "no row" value depends on the environment: CI raises on BC 27.5, 28.5 and 29.0; a local BC 28.5 with only this file
    // installed raised no error, also not for a table with OnDatabaseModify turned on. The reason is not known.
    [Test]
    // CLAIM: ModifyAll of a value past the range raises the range error, with and without triggers, also when no row is in the filter.
    procedure Stored_ModifyAll_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stored modifyall');
        Probe.Cell(Observer, 'stored modifyall trigger');
        Probe.Cell(Observer, 'stored modifyall no row');

        Observer.Expect('stored modifyall', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('stored modifyall trigger', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('stored modifyall no row', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: CalcFields and SetAutoCalcFields read a sum past the range into the FlowField without an error; assigning it to another field raises.
    procedure Stored_CalcFields_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stored calcfields');
        Probe.Cell(Observer, 'stored calcfields assign');
        Probe.Cell(Observer, 'stored autocalcfields');

        Observer.Expect('stored calcfields', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Expect('stored calcfields assign', 'raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | 2');
        Observer.Expect('stored autocalcfields', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: CalcSums reads a sum past the range into the field, and TransferFields, a record assignment and a temporary Insert take it along; an assignment to another field raises.
    procedure Stored_CalcSums_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stored calcsums');
        Probe.Cell(Observer, 'stored calcsums assign');
        Probe.Cell(Observer, 'stored calcsums transferfields');
        Probe.Cell(Observer, 'stored calcsums record assign');
        Probe.Cell(Observer, 'stored calcsums insert temporary');

        Observer.Expect('stored calcsums', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Expect('stored calcsums assign', 'raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | 2');
        Observer.Expect('stored calcsums transferfields', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Expect('stored calcsums record assign', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Expect('stored calcsums insert temporary', 'big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | big 1.99999999999999998 e15 | big -1.99999999999999998 e15 | 2');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Insert and Modify of a database row whose field holds a sum past the range raise the range error, at the statement or at the Get behind it.
    procedure Stored_InsertAndModify_PastRange_Raise()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stored calcsums insert');
        Probe.Cell(Observer, 'stored calcsums modify');

        Observer.Expect('stored calcsums insert', 'raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | 2');
        Observer.Expect('stored calcsums modify', 'raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | raises 1,999,999,999,999,999.98, 3 | raises -1,999,999,999,999,999.98, 3 | 2');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: OutStream.Write of a Decimal past the range raises the range error of a Numeric parameter, so InStream.Read never meets one; the largest value in range is read into the field.
    procedure Other_OutStreamWrite_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'other outstream write');
        Probe.Cell(Observer, 'other instream read');

        Observer.Expect('other outstream write', 'raises for a Numeric 10,000,000,000,000,000, 1 | raises for a Numeric -10,000,000,000,000,000, 1 | raises for a Numeric 999,999,999,999,999.991, 1 | raises for a Numeric -999,999,999,999,999.995, 1 | 1');
        Observer.Expect('other instream read', 'raises for a Numeric 10,000,000,000,000,000, 1 | raises for a Numeric -10,000,000,000,000,000, 1 | raises for a Numeric 999,999,999,999,999.991, 1 | raises for a Numeric -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Evaluate into the field rejects a text of 22 digits and one with digit groups past the range, and the field keeps its value.
    procedure Other_EvaluateIntoTheField_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'other evaluate 22 digits');
        Probe.Cell(Observer, 'other evaluate groups');

        Observer.Expect('other evaluate 22 digits', 'E: The value "1000000000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-1000000000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "1000000000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-1000000000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "1000000000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1');
        Observer.Expect('other evaluate groups', 'E: The value "10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: ModifyAll of a value past the range on a temporary record raises the range error.
    procedure Other_ModifyAllOnATemporaryRecord_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'other modifyall temporary');

        Observer.Expect('other modifyall temporary', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Loop_ForWithTheField_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'loop for field');

        Observer.Expect('loop for field', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1 | raises -1,000,000,000,000,000, 1 | raises 1,000,000,000,000,000, 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure Loop_ForSteppingPastTheRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'loop for field step');
        Probe.Cell(Observer, 'loop for field downto');
        Probe.Cell(Observer, 'loop for var step');
        Probe.Cell(Observer, 'loop for var downto');

        Observer.Expect('loop for field step', 'raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999');
        Observer.Expect('loop for field downto', 'raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999');
        Observer.Expect('loop for var step', 'raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999 | raises 1,000,000,000,000,000, 999999999999999');
        Observer.Expect('loop for var downto', 'raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999 | raises -1,000,000,000,000,000, -999999999999999');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: a result past the range of a Decimal field raises the range error here, and the field keeps its value; a result in range is written.
    procedure BigInteger_PastRange_Raises()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'biginteger assign');
        Probe.Cell(Observer, 'biginteger plus');
        Probe.Cell(Observer, 'biginteger validate');
        Probe.Cell(Observer, 'biginteger fieldref value');
        Probe.Cell(Observer, 'biginteger fieldref validate');
        Probe.Cell(Observer, 'biginteger var');

        Observer.Expect('biginteger assign', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1');
        Observer.Expect('biginteger plus', 'raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 10,000,000,000,000,001, 1 | raises -9,999,999,999,999,999, 1 | raises 10,000,000,000,000,001, 1');
        Observer.Expect('biginteger validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1');
        Observer.Expect('biginteger fieldref value', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1');
        Observer.Expect('biginteger fieldref validate', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1');
        Observer.Expect('biginteger var', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 10,000,000,000,000,000, 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: under the global language 1031 the range error has the German text; the numbers stay in English format.
    procedure German_PastRange_ErrorText()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'language assign');
        Probe.Cell(Observer, 'language plus');
        Probe.Cell(Observer, 'language validate');
        Probe.Cell(Observer, 'language var');
        Probe.Cell(Observer, 'language list get');
        Probe.Cell(Observer, 'language format');

        Observer.Expect('language assign', 'raises in German 10,000,000,000,000,000, 1 | raises in German -10,000,000,000,000,000, 1 | raises in German 999,999,999,999,999.991, 1 | raises in German -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('language plus', 'raises in German 10,000,000,000,000,001, 1 | raises in German -9,999,999,999,999,999, 1 | raises in German 1,000,000,000,000,000.99, 1 | -999999999999998.995 | raises in German 1,000,000,000,000,000.99, 1');
        Observer.Expect('language validate', 'raises in German 10,000,000,000,000,000, 1 | raises in German -10,000,000,000,000,000, 1 | raises in German 999,999,999,999,999.991, 1 | raises in German -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('language var', 'raises in German 10,000,000,000,000,000, 1 | raises in German -10,000,000,000,000,000, 1 | raises in German 999,999,999,999,999.991, 1 | raises in German -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('language list get', 'raises in German 10,000,000,000,000,000, 1 | raises in German -10,000,000,000,000,000, 1 | raises in German 999,999,999,999,999.991, 1 | raises in German -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('language format', 'raises in German 10,000,000,000,000,000, 1 | raises in German -10,000,000,000,000,000, 1 | raises in German 999,999,999,999,999.991, 1 | raises in German -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: List.Set with the field as old value raises the range error when the old element is past the range; with its result used it answers false, the field keeps its value and the list its element, which still raises when it is assigned to the field.
    procedure Direct_ListSetOldValue_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct list set');
        Probe.Cell(Observer, 'direct list set used');
        Probe.Cell(Observer, 'direct list set element');
        Probe.TempCell(Observer, 'direct list set');
        Probe.TempCell(Observer, 'direct list set used');
        Probe.TempCell(Observer, 'direct list set element');

        Observer.Expect('direct list set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct list set used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('direct list set element', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 5');
        Observer.Expect('temp direct list set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct list set used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp direct list set element', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 5');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Dictionary.Set with the field as old value raises the range error when the old value is past the range, also with its result used.
    procedure Direct_DictionarySetOldValue_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'direct dictionary set');
        Probe.Cell(Observer, 'direct dictionary set used');
        Probe.TempCell(Observer, 'direct dictionary set');
        Probe.TempCell(Observer, 'direct dictionary set used');

        Observer.Expect('direct dictionary set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('direct dictionary set used', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct dictionary set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp direct dictionary set used', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: List.Set and Dictionary.Set with a var parameter bound to the field as old value raise the range error; List.Set with its result used answers false.
    procedure Var_ListAndDictionarySetOldValue_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'var list set');
        Probe.Cell(Observer, 'var list set used');
        Probe.Cell(Observer, 'var dictionary set');
        Probe.Cell(Observer, 'var dictionary set used');
        Probe.TempCell(Observer, 'var list set');
        Probe.TempCell(Observer, 'var list set used');
        Probe.TempCell(Observer, 'var dictionary set');
        Probe.TempCell(Observer, 'var dictionary set used');

        Observer.Expect('var list set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var list set used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('var dictionary set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('var dictionary set used', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var list set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var list set used', '7 | 7 | 7 | 7 | 999999999999999.99');
        Observer.Expect('temp var dictionary set', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Expect('temp var dictionary set used', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 999999999999999.99');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: Evaluate rejects a text past the range with a plus sign, digit groups, blanks around it or more than 18 digits, into a variable and into the field, with its own error; the largest value in range is read in each form.
    procedure Text_EvaluateOtherForms_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'text evaluate plus');
        Probe.Cell(Observer, 'text evaluate plus field');
        Probe.Cell(Observer, 'text evaluate groups');
        Probe.Cell(Observer, 'text evaluate groups field');
        Probe.Cell(Observer, 'text evaluate blanks');
        Probe.Cell(Observer, 'text evaluate blanks field');
        Probe.Cell(Observer, 'text evaluate digits');
        Probe.Cell(Observer, 'text evaluate digits field');

        Observer.Expect('text evaluate plus', 'E: The value "+10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+999999999999999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+999999999999999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate plus field', 'E: The value "+10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+10000000000000000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+999999999999999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "+999999999999999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate groups', 'E: The value "10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999,999,999,999,999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999,999,999,999,999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate groups field', 'E: The value "10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10,000,000,000,000,000" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999,999,999,999,999.991" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999,999,999,999,999.995" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate blanks', 'E: The value "  10000000000000000  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  -10000000000000000  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  999999999999999.991  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  -999999999999999.995  " can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate blanks field', 'E: The value "  10000000000000000  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  -10000000000000000  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  999999999999999.991  " can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "  -999999999999999.995  " can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate digits', 'E: The value "10000000000000000.00001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10000000000000000.00001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999999999999999.99100001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999999999999999.99500001" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Expect('text evaluate digits field', 'E: The value "10000000000000000.00001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-10000000000000000.00001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "999999999999999.99100001" can''t be evaluated into type Decimal. [Evaluate], 1 | E: The value "-999999999999999.99500001" can''t be evaluated into type Decimal. [Evaluate], 1 | 999999999999999.99');
        Observer.Verify();
    end;

    // The "no row" value depends on the environment: CI raises on BC 27.5, 28.5 and 29.0; a local BC 28.5 with only this file
    // installed raised no error, also not for a table with OnDatabaseModify turned on. The reason is not known.
    [Test]
    // CLAIM: ModifyAll over no row with a value past the range raises on a stored record, with RunTrigger true, and does nothing on a temporary record.
    procedure ModifyAll_NoRow_TemporaryAndRunTrigger_PastRange()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.Cell(Observer, 'stored modifyall no row trigger');
        Probe.Cell(Observer, 'other modifyall temporary no row');

        Observer.Expect('stored modifyall no row trigger', 'raises 10,000,000,000,000,000, 1 | raises -10,000,000,000,000,000, 1 | raises 999,999,999,999,999.991, 1 | raises -999,999,999,999,999.995, 1 | 1');
        Observer.Expect('other modifyall temporary no row', '1 | 1 | 1 | 1 | 1');
        Observer.Verify();
    end;

    [Test]
    // CLAIM: the range error text is translated by the global language: 25 of these 29 languages have their own text, four the English one.
    procedure Languages_PastRange_ErrorText()
    var
        Probe: Codeunit "DEC FieldWrite Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Probe.LanguageText(Observer, 1025);
        Probe.LanguageText(Observer, 1026);
        Probe.LanguageText(Observer, 1027);
        Probe.LanguageText(Observer, 1028);
        Probe.LanguageText(Observer, 1029);
        Probe.LanguageText(Observer, 1030);
        Probe.LanguageText(Observer, 1031);
        Probe.LanguageText(Observer, 1032);
        Probe.LanguageText(Observer, 1033);
        Probe.LanguageText(Observer, 1034);
        Probe.LanguageText(Observer, 1035);
        Probe.LanguageText(Observer, 1036);
        Probe.LanguageText(Observer, 1037);
        Probe.LanguageText(Observer, 1038);
        Probe.LanguageText(Observer, 1039);
        Probe.LanguageText(Observer, 1040);
        Probe.LanguageText(Observer, 1041);
        Probe.LanguageText(Observer, 1042);
        Probe.LanguageText(Observer, 1043);
        Probe.LanguageText(Observer, 1044);
        Probe.LanguageText(Observer, 1045);
        Probe.LanguageText(Observer, 1046);
        Probe.LanguageText(Observer, 1048);
        Probe.LanguageText(Observer, 1049);
        Probe.LanguageText(Observer, 1050);
        Probe.LanguageText(Observer, 1051);
        Probe.LanguageText(Observer, 1053);
        Probe.LanguageText(Observer, 1054);
        Probe.LanguageText(Observer, 1055);

        Observer.Expect('text 1025', 'The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('text 1026', 'Стойността на параметъра Decimal  е извън допустимия диапазон. Текущата стойност е: -10,000,000,000,000,000. Допустимият диапазон е: от -999,999,999,999,999.99 до 999,999,999,999,999.99.');
        Observer.Expect('text 1027', 'The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('text 1028', 'Decimal 參數  的值超出允許的範圍。目前值為: -10,000,000,000,000,000。允許的範圍: 從 -999,999,999,999,999.99 到 999,999,999,999,999.99。');
        Observer.Expect('text 1029', 'Hodnota Decimal parametru  leží mimo definovaný interval. Aktuální hodnota je: -10,000,000,000,000,000. Definovaný interval je: od -999,999,999,999,999.99 do 999,999,999,999,999.99.');
        Observer.Expect('text 1030', 'Værdien af Decimal-parameteren  er ikke inden for det tilladte interval. Den aktuelle værdi er: -10,000,000,000,000,000. Det tilladte interval er: Fra -999,999,999,999,999.99 til 999,999,999,999,999.99.');
        Observer.Expect('text 1031', 'Der Wert des Decimal-Parameters  liegt außerhalb des zulässigen Bereichs. Der aktuelle Wert ist: -10,000,000,000,000,000. Der zulässige Bereich ist: -999,999,999,999,999.99 bis 999,999,999,999,999.99.');
        Observer.Expect('text 1032', 'Η τιμή Decimal παραμέτρου  δεν εμπίπτει στο επιτρεπόμενο εύρος. Η τρέχουσα τιμή είναι: -10,000,000,000,000,000. Το επιτρεπόμενο εύρος είναι: από -999,999,999,999,999.99 έως 999,999,999,999,999.99.');
        Observer.Expect('text 1033', 'The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('text 1034', 'El valor del parámetro  de Decimal está fuera del intervalo permitido. El valor actual es: -10,000,000,000,000,000. El intervalo permitido es: de -999,999,999,999,999.99 a 999,999,999,999,999.99.');
        Observer.Expect('text 1035', 'Kohteen Decimal parametrin  arvo on sallitun alueen ulkopuolella. Nykyinen arvo on -10,000,000,000,000,000. Sallittu arvoalue on -999,999,999,999,999.99 - 999,999,999,999,999.99.');
        Observer.Expect('text 1036', 'La valeur du paramètre Decimal  se situe en dehors de l''intervalle autorisé. La valeur actuelle est : -10,000,000,000,000,000. L''intervalle autorisé est : de -999,999,999,999,999.99 à 999,999,999,999,999.99.');
        Observer.Expect('text 1037', 'The value of Decimal parameter  is outside of the permitted range. The current value is: -10,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.');
        Observer.Expect('text 1038', 'A(z) Decimal paraméter  értéke kívül esik a megengedett tartományon. A jelenlegi érték: -10,000,000,000,000,000. A megengedett tartomány: -999,999,999,999,999.99–999,999,999,999,999.99.');
        Observer.Expect('text 1039', 'Gildi færibreytunnar Decimal, , er utan leyfilegs sviðs. Núverandi gildi er: -10,000,000,000,000,000. Leyfilegt gildi er: frá -999,999,999,999,999.99 til 999,999,999,999,999.99.');
        Observer.Expect('text 1040', 'Il valore  del parametro Decimal non è compreso nell''intervallo consentito. Valore corrente: -10,000,000,000,000,000. Intervallo consentito: da -999,999,999,999,999.99 a 999,999,999,999,999.99.');
        Observer.Expect('text 1041', 'Decimal パラメーター  の値が許容範囲外です。現在の値は -10,000,000,000,000,000 です。許容範囲は -999,999,999,999,999.99 から 999,999,999,999,999.99 までです。');
        Observer.Expect('text 1042', 'Decimal 매개 변수 의 값은 허용된 범위를 벗어났습니다. 현재 값은 -10,000,000,000,000,000입니다. 허용된 범위는 -999,999,999,999,999.99에서 999,999,999,999,999.99까지입니다.');
        Observer.Expect('text 1043', 'De waarde van Decimal parameter  valt buiten het toegestane bereik. De huidige waarde is: -10,000,000,000,000,000. Het toegestane bereik is: van -999,999,999,999,999.99 tot 999,999,999,999,999.99.');
        Observer.Expect('text 1044', 'Verdien for Decimal-parameteren  er utenfor det tillatte området. Gjeldende verdi er -10,000,000,000,000,000. Det tillatte området er fra -999,999,999,999,999.99 til 999,999,999,999,999.99.');
        Observer.Expect('text 1045', 'Wartość Decimal parametru  znajduje się poza dozwolonym zakresem. Bieżąca wartość: -10,000,000,000,000,000. Dozwolony zakres: od -999,999,999,999,999.99 do 999,999,999,999,999.99.');
        Observer.Expect('text 1046', 'O valor  do parâmetro Decimal está fora do intervalo permitido. O valor atual é -10,000,000,000,000,000. O intervalo permitido é: de -999,999,999,999,999.99 a 999,999,999,999,999.99.');
        Observer.Expect('text 1048', 'Valoarea  a parametrului Decimal este în afara intervalului permis. Valoarea curentă este: -10,000,000,000,000,000. Intervalul permis este: între -999,999,999,999,999.99 și 999,999,999,999,999.99.');
        Observer.Expect('text 1049', 'Значение Decimal параметра  вне разрешенного диапазона. Текущее значение: -10,000,000,000,000,000. Разрешенный диапазон: от -999,999,999,999,999.99 до 999,999,999,999,999.99.');
        Observer.Expect('text 1050', 'Vrijednost Decimal za parametar  nalazi se izvan dopuštenog raspona. Trenutna vrijednost je: -10,000,000,000,000,000. Dopušteni raspon je: od -999,999,999,999,999.99 do 999,999,999,999,999.99.');
        Observer.Expect('text 1051', 'Hodnota parametra Decimal  je mimo povoleného rozsahu. Aktuálna hodnota je: -10,000,000,000,000,000. Povolený rozsah je od -999,999,999,999,999.99 do 999,999,999,999,999.99.');
        Observer.Expect('text 1053', 'Värdet för Decimal-parametern  ligger utanför det tillåtna intervallet. Det aktuella värdet är -10,000,000,000,000,000. Det tillåtna intervallet är: från -999,999,999,999,999.99 till 999,999,999,999,999.99.');
        Observer.Expect('text 1054', 'ค่าของพารามิเตอร์ Decimal จำนวน  รายการอยู่นอกช่วงที่อนุญาต ค่าปัจจุบันคือ: -10,000,000,000,000,000 ช่วงที่อนุญาตคือ: ตั้งแต่ -999,999,999,999,999.99 ถึง 999,999,999,999,999.99');
        Observer.Expect('text 1055', 'Decimal parametresi  değeri izin verilen aralığın dışında. Geçerli değer: -10,000,000,000,000,000. İzin verilen aralık: -999,999,999,999,999.99 ile 999,999,999,999,999.99 arasında.');
        Observer.Verify();
    end;
}
