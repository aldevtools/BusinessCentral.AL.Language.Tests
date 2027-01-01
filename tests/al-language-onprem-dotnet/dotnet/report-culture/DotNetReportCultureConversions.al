// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// local object: the FormatRegion property and the triggers of the reports 99442, 99443 and 99446 are under test
// Probe: which AL operations change the .NET culture of the code around them. After CurrReport.FormatRegion := in OnPreReport the next
// trigger has the culture of the property again (DotNetReportCulture.al), but AL's own texts keep the region that was set. An AL operation
// that formats in that region leaves .NET in it.
// Area: 92 operations, one report run each, in OnAfterGetRecord of a report without the property that set de-DE, of a report with de-DE that
// set en-GB, and after AL code set CultureInfo.CurrentCulture to ja-JP; where the change counts (the caller, a called procedure, the next
// trigger); the same in a test outside a report.
// Measured on BC on Linux 29.0; the three versions of the CI run the same cells.
//   - Format of any type and with any format, ToText except ToText(true), StrSubstNo with a value that is no Text, Evaluate of a Date or
//     DateTime text, Time, Boolean and Duration, CalcDate, GetFilter, GetFilters and GetPosition set the culture to the region of AL's
//     texts; the other operations leave it.
//   - It counts for the rest of the procedure or trigger and for the procedures called from there. The caller and the next trigger do not see it.
//   - It replaces a culture that AL code set, in a report and outside one.
// Not covered: a report that set a region on its request page or in OnInitReport, a Language that was set, operations not in the list.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.Globalization.CultureInfo"; LtRvCulture) { }
    }
}

codeunit 99444 "DOT RcConv Log"
{
    SingleInstance = true;

    var
        AlCulture: Boolean;
        Operations: Text;
        Seen: Text;

    procedure Start(NewOperation: Text; AlCodeSetsTheCulture: Boolean)
    begin
        Operations := NewOperation;
        AlCulture := AlCodeSetsTheCulture;
        Seen := '';
    end;

    procedure Operation(): Text
    begin
        exit(Operations);
    end;

    procedure AlCodeSetsCulture(): Boolean
    begin
        exit(AlCulture);
    end;

    procedure NewCulture(var Culture: DotNet LtRvCulture)
    begin
        Culture := Culture.GetCultureInfo('ja-JP');
    end;

    procedure Note()
    begin
        if Seen <> '' then
            Seen += ', ';
        Seen += Name();
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;

    procedure Name(): Text
    var
        Culture: DotNet LtRvCulture;
    begin
        exit(Culture.CurrentCulture.Name);
    end;

    procedure FormatHere()
    begin
        if Format(1) = '' then;
    end;

    procedure NoteAfterFormat()
    begin
        FormatHere();
        Note();
        if Format(1) = '' then;
        Note();
    end;

    [TryFunction]
    procedure TryError()
    begin
        Error('x');
    end;
}

report 99442 "DOT RcConv None"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                B: Boolean;
                By: Byte;
                Ch: Char;
                Co: Code[10];
                D: Decimal;
                Da: Date;
                Df: DateFormula;
                Dt: DateTime;
                Du: Duration;
                E: Enum "Sales Document Type";
                G: Guid;
                I: Integer;
                J: JsonObject;
                Jv: JsonValue;
                L2: List of [Text];
                O: Option a,b;
                Rec: Record Integer;
                Rr: RecordRef;
                S: Text;
                Tb: TextBuilder;
                Ti: Time;
                V: Variant;
            begin
                if C.AlCodeSetsCulture() then
                    C.NewCulture(Culture);
                if C.AlCodeSetsCulture() then
                    Culture.CurrentCulture := Culture;
                case C.Operation() of
                    'Format Integer':
                        S := Format(1);
                    'Format BigInteger':
                        S := Format(1L);
                    'Format Decimal':
                        S := Format(1.5);
                    'Format Text':
                        S := Format('a');
                    'Format Code':
                        S := Format(Co);
                    'Format Boolean':
                        S := Format(true);
                    'Format Date':
                        S := Format(20230115D);
                    'Format Time':
                        S := Format(150405T);
                    'Format DateTime':
                        S := Format(CreateDateTime(20230115D, 150405T));
                    'Format Guid':
                        S := Format(G);
                    'Format Option':
                        S := Format(O);
                    'Format Enum':
                        S := Format(E);
                    'Format Duration':
                        S := Format(Du);
                    'Format DateFormula':
                        S := Format(Df);
                    'Format Char':
                        S := Format(Ch);
                    'Format Byte':
                        S := Format(By);
                    'Format Variant':
                        begin
                            V := 1;
                            S := Format(V);
                        end;
                    'Format RecordId':
                        S := Format(Rec.RecordId());
                    'Format Record':
                        S := Format(Rec);
                    'Format JsonObject':
                        S := Format(J);
                    'Format field':
                        S := Format(Rec.Number);
                    'Format Decimal, 0, 9':
                        S := Format(1.5, 0, 9);
                    'Format Decimal, 8':
                        S := Format(1.5, 8);
                    'Format Date, format text':
                        S := Format(20230115D, 0, '<Year4>');
                    'ToText Integer':
                        begin
                            I := 1;
                            S := I.ToText();
                        end;
                    'ToText Decimal':
                        begin
                            D := 1.5;
                            S := D.ToText();
                        end;
                    'ToText Decimal invariant':
                        begin
                            D := 1.5;
                            S := D.ToText(true);
                        end;
                    'ToText Date':
                        begin
                            Da := 20230115D;
                            S := Da.ToText();
                        end;
                    'ToText Boolean':
                        begin
                            B := true;
                            S := B.ToText();
                        end;
                    'ToText Guid':
                        S := G.ToText();
                    'StrSubstNo Text':
                        S := StrSubstNo('%1', 'a');
                    'StrSubstNo Integer':
                        S := StrSubstNo('%1', 1);
                    'StrSubstNo Decimal':
                        S := StrSubstNo('%1', 1.5);
                    'StrSubstNo no value':
                        S := StrSubstNo('a');
                    'Evaluate Integer':
                        B := Evaluate(I, '5');
                    'Evaluate Decimal':
                        B := Evaluate(D, '5');
                    'Evaluate Date':
                        B := Evaluate(Da, '2023-01-15', 9);
                    'Evaluate Date, no format':
                        B := Evaluate(Da, '010223');
                    'Evaluate Time':
                        B := Evaluate(Ti, '150405');
                    'Evaluate DateTime':
                        B := Evaluate(Dt, '010223 150405');
                    'Evaluate Boolean':
                        B := Evaluate(B, 'true');
                    'Evaluate Guid':
                        B := Evaluate(G, '{00000000-0000-0000-0000-000000000001}');
                    'Evaluate DateFormula':
                        B := Evaluate(Df, '<1D>');
                    'Evaluate Duration':
                        B := Evaluate(Du, '5');
                    'CalcDate':
                        Da := CalcDate('<1D>', 20230115D);
                    'Date2DMY':
                        I := Date2DMY(20230115D, 1);
                    'CreateDateTime':
                        Dt := CreateDateTime(20230115D, 150405T);
                    'DT2Date':
                        Da := DT2Date(CreateDateTime(20230115D, 150405T));
                    'Today':
                        Da := Today();
                    'CurrentDateTime':
                        Dt := CurrentDateTime();
                    'WorkDate':
                        Da := WorkDate();
                    'Round':
                        D := Round(1.55, 0.1);
                    'arithmetic':
                        begin
                            D := 1.5;
                            D := D * 2 + 1;
                        end;
                    'text addition':
                        begin
                            S := 'a';
                            S += 'b';
                        end;
                    'StrLen, CopyStr, StrPos':
                        begin
                            I := StrLen('abc') + StrPos('abc', 'b');
                            S := CopyStr('abc', 2);
                        end;
                    'UpperCase':
                        S := UpperCase('a');
                    'ConvertStr, DelChr, PadStr':
                        S := ConvertStr('abc', 'a', 'b') + DelChr(' a ') + PadStr('a', 3);
                    'IncStr':
                        S := IncStr('A1');
                    'SelectStr':
                        S := SelectStr(1, 'a,b');
                    'Text.Split, Replace, Contains':
                        B := S.Replace('a', 'b').Split(',').Contains('b');
                    'TextBuilder':
                        begin
                            Tb.Append('a');
                            Tb.AppendLine('b');
                            S := Tb.ToText();
                        end;
                    'List, Dictionary':
                        begin
                            L2.Add('a');
                            I := L2.Count();
                        end;
                    'SetRange':
                        Rec.SetRange(Number, 1);
                    'SetFilter Text':
                        Rec.SetFilter(Number, '1');
                    'SetFilter value':
                        Rec.SetFilter(Number, '%1', 1);
                    'GetFilter':
                        begin
                            Rec.SetRange(Number, 1);
                            S := Rec.GetFilter(Number);
                        end;
                    'GetFilters':
                        begin
                            Rec.SetRange(Number, 1);
                            S := Rec.GetFilters();
                        end;
                    'GetView':
                        S := Rec.GetView();
                    'SetView':
                        Rec.SetView('');
                    'GetPosition':
                        S := Rec.GetPosition();
                    'FindFirst':
                        B := Rec.FindFirst();
                    'FindSet, Next':
                        begin
                            B := Rec.FindSet();
                            I := Rec.Next();
                        end;
                    'Get':
                        B := Rec.Get(1);
                    'Count':
                        I := Rec.Count();
                    'FieldCaption':
                        S := Rec.FieldCaption(Number);
                    'TableCaption':
                        S := Rec.TableCaption();
                    'TestField':
                        begin
                            Rec.Number := 1;
                            Rec.TestField(Number);
                        end;
                    'RecordRef field value':
                        begin
                            Rr.GetTable(Rec);
                            S := Format(Rr.Field(1).Value());
                        end;
                    'FieldRef.SetRange':
                        begin
                            Rr.GetTable(Rec);
                            Rr.Field(1).SetRange(1);
                        end;
                    'JsonObject.Add, WriteTo':
                        begin
                            J.Add('a', 1.5);
                            J.WriteTo(S);
                        end;
                    'JsonValue.SetValue, AsText':
                        begin
                            Jv.SetValue(1.5);
                            S := Jv.AsText();
                        end;
                    'CreateGuid':
                        G := CreateGuid();
                    'CompanyName, UserId':
                        S := CompanyName() + UserId();
                    'GlobalLanguage':
                        I := GlobalLanguage();
                    'Sleep':
                        Sleep(1);
                    'Random':
                        I := Random(5);
                    'Error in a TryFunction':
                        B := C.TryError();
                    'Format in a codeunit':
                        C.FormatHere();
                    'CurrReport.Language read':
                        I := CurrReport.Language();
                    'CurrReport.FormatRegion read':
                        S := CurrReport.FormatRegion();
                    'CurrReport.ObjectId':
                        S := CurrReport.ObjectId(false);
                end;
                C.Note();
            end;
        }
    }

    trigger OnPreReport()
    begin
        CurrReport.FormatRegion := 'de-DE';
    end;

    var
        C: Codeunit "DOT RcConv Log";
        Culture: DotNet LtRvCulture;
}

report 99443 "DOT RcConv De"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                B: Boolean;
                By: Byte;
                Ch: Char;
                Co: Code[10];
                D: Decimal;
                Da: Date;
                Df: DateFormula;
                Dt: DateTime;
                Du: Duration;
                E: Enum "Sales Document Type";
                G: Guid;
                I: Integer;
                J: JsonObject;
                Jv: JsonValue;
                L2: List of [Text];
                O: Option a,b;
                Rec: Record Integer;
                Rr: RecordRef;
                S: Text;
                Tb: TextBuilder;
                Ti: Time;
                V: Variant;
            begin
                if C.AlCodeSetsCulture() then
                    C.NewCulture(Culture);
                if C.AlCodeSetsCulture() then
                    Culture.CurrentCulture := Culture;
                case C.Operation() of
                    'Format Integer':
                        S := Format(1);
                    'Format BigInteger':
                        S := Format(1L);
                    'Format Decimal':
                        S := Format(1.5);
                    'Format Text':
                        S := Format('a');
                    'Format Code':
                        S := Format(Co);
                    'Format Boolean':
                        S := Format(true);
                    'Format Date':
                        S := Format(20230115D);
                    'Format Time':
                        S := Format(150405T);
                    'Format DateTime':
                        S := Format(CreateDateTime(20230115D, 150405T));
                    'Format Guid':
                        S := Format(G);
                    'Format Option':
                        S := Format(O);
                    'Format Enum':
                        S := Format(E);
                    'Format Duration':
                        S := Format(Du);
                    'Format DateFormula':
                        S := Format(Df);
                    'Format Char':
                        S := Format(Ch);
                    'Format Byte':
                        S := Format(By);
                    'Format Variant':
                        begin
                            V := 1;
                            S := Format(V);
                        end;
                    'Format RecordId':
                        S := Format(Rec.RecordId());
                    'Format Record':
                        S := Format(Rec);
                    'Format JsonObject':
                        S := Format(J);
                    'Format field':
                        S := Format(Rec.Number);
                    'Format Decimal, 0, 9':
                        S := Format(1.5, 0, 9);
                    'Format Decimal, 8':
                        S := Format(1.5, 8);
                    'Format Date, format text':
                        S := Format(20230115D, 0, '<Year4>');
                    'ToText Integer':
                        begin
                            I := 1;
                            S := I.ToText();
                        end;
                    'ToText Decimal':
                        begin
                            D := 1.5;
                            S := D.ToText();
                        end;
                    'ToText Decimal invariant':
                        begin
                            D := 1.5;
                            S := D.ToText(true);
                        end;
                    'ToText Date':
                        begin
                            Da := 20230115D;
                            S := Da.ToText();
                        end;
                    'ToText Boolean':
                        begin
                            B := true;
                            S := B.ToText();
                        end;
                    'ToText Guid':
                        S := G.ToText();
                    'StrSubstNo Text':
                        S := StrSubstNo('%1', 'a');
                    'StrSubstNo Integer':
                        S := StrSubstNo('%1', 1);
                    'StrSubstNo Decimal':
                        S := StrSubstNo('%1', 1.5);
                    'StrSubstNo no value':
                        S := StrSubstNo('a');
                    'Evaluate Integer':
                        B := Evaluate(I, '5');
                    'Evaluate Decimal':
                        B := Evaluate(D, '5');
                    'Evaluate Date':
                        B := Evaluate(Da, '2023-01-15', 9);
                    'Evaluate Date, no format':
                        B := Evaluate(Da, '010223');
                    'Evaluate Time':
                        B := Evaluate(Ti, '150405');
                    'Evaluate DateTime':
                        B := Evaluate(Dt, '010223 150405');
                    'Evaluate Boolean':
                        B := Evaluate(B, 'true');
                    'Evaluate Guid':
                        B := Evaluate(G, '{00000000-0000-0000-0000-000000000001}');
                    'Evaluate DateFormula':
                        B := Evaluate(Df, '<1D>');
                    'Evaluate Duration':
                        B := Evaluate(Du, '5');
                    'CalcDate':
                        Da := CalcDate('<1D>', 20230115D);
                    'Date2DMY':
                        I := Date2DMY(20230115D, 1);
                    'CreateDateTime':
                        Dt := CreateDateTime(20230115D, 150405T);
                    'DT2Date':
                        Da := DT2Date(CreateDateTime(20230115D, 150405T));
                    'Today':
                        Da := Today();
                    'CurrentDateTime':
                        Dt := CurrentDateTime();
                    'WorkDate':
                        Da := WorkDate();
                    'Round':
                        D := Round(1.55, 0.1);
                    'arithmetic':
                        begin
                            D := 1.5;
                            D := D * 2 + 1;
                        end;
                    'text addition':
                        begin
                            S := 'a';
                            S += 'b';
                        end;
                    'StrLen, CopyStr, StrPos':
                        begin
                            I := StrLen('abc') + StrPos('abc', 'b');
                            S := CopyStr('abc', 2);
                        end;
                    'UpperCase':
                        S := UpperCase('a');
                    'ConvertStr, DelChr, PadStr':
                        S := ConvertStr('abc', 'a', 'b') + DelChr(' a ') + PadStr('a', 3);
                    'IncStr':
                        S := IncStr('A1');
                    'SelectStr':
                        S := SelectStr(1, 'a,b');
                    'Text.Split, Replace, Contains':
                        B := S.Replace('a', 'b').Split(',').Contains('b');
                    'TextBuilder':
                        begin
                            Tb.Append('a');
                            Tb.AppendLine('b');
                            S := Tb.ToText();
                        end;
                    'List, Dictionary':
                        begin
                            L2.Add('a');
                            I := L2.Count();
                        end;
                    'SetRange':
                        Rec.SetRange(Number, 1);
                    'SetFilter Text':
                        Rec.SetFilter(Number, '1');
                    'SetFilter value':
                        Rec.SetFilter(Number, '%1', 1);
                    'GetFilter':
                        begin
                            Rec.SetRange(Number, 1);
                            S := Rec.GetFilter(Number);
                        end;
                    'GetFilters':
                        begin
                            Rec.SetRange(Number, 1);
                            S := Rec.GetFilters();
                        end;
                    'GetView':
                        S := Rec.GetView();
                    'SetView':
                        Rec.SetView('');
                    'GetPosition':
                        S := Rec.GetPosition();
                    'FindFirst':
                        B := Rec.FindFirst();
                    'FindSet, Next':
                        begin
                            B := Rec.FindSet();
                            I := Rec.Next();
                        end;
                    'Get':
                        B := Rec.Get(1);
                    'Count':
                        I := Rec.Count();
                    'FieldCaption':
                        S := Rec.FieldCaption(Number);
                    'TableCaption':
                        S := Rec.TableCaption();
                    'TestField':
                        begin
                            Rec.Number := 1;
                            Rec.TestField(Number);
                        end;
                    'RecordRef field value':
                        begin
                            Rr.GetTable(Rec);
                            S := Format(Rr.Field(1).Value());
                        end;
                    'FieldRef.SetRange':
                        begin
                            Rr.GetTable(Rec);
                            Rr.Field(1).SetRange(1);
                        end;
                    'JsonObject.Add, WriteTo':
                        begin
                            J.Add('a', 1.5);
                            J.WriteTo(S);
                        end;
                    'JsonValue.SetValue, AsText':
                        begin
                            Jv.SetValue(1.5);
                            S := Jv.AsText();
                        end;
                    'CreateGuid':
                        G := CreateGuid();
                    'CompanyName, UserId':
                        S := CompanyName() + UserId();
                    'GlobalLanguage':
                        I := GlobalLanguage();
                    'Sleep':
                        Sleep(1);
                    'Random':
                        I := Random(5);
                    'Error in a TryFunction':
                        B := C.TryError();
                    'Format in a codeunit':
                        C.FormatHere();
                    'CurrReport.Language read':
                        I := CurrReport.Language();
                    'CurrReport.FormatRegion read':
                        S := CurrReport.FormatRegion();
                    'CurrReport.ObjectId':
                        S := CurrReport.ObjectId(false);
                end;
                C.Note();
            end;
        }
    }

    trigger OnPreReport()
    begin
        CurrReport.FormatRegion := 'en-GB';
    end;

    var
        C: Codeunit "DOT RcConv Log";
        Culture: DotNet LtRvCulture;
}

// Where the culture that Format puts back counts.
report 99446 "DOT RcConv Scope"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                C.Note();
                if Format(1) = '' then;
                C.Note();
            end;

            trigger OnAfterGetRecord()
            begin
                C.Note();
                C.NoteAfterFormat();
                C.Note();
                FormatInTheReport();
                C.Note();
                if Format(1) = '' then;
                C.Note();
                NoteInTheReport();
                C.Note();
            end;

            trigger OnPostDataItem()
            begin
                C.Note();
            end;
        }
    }

    trigger OnPreReport()
    begin
        CurrReport.FormatRegion := 'de-DE';
        C.Note();
    end;

    trigger OnPostReport()
    begin
        C.Note();
        if Format(1) = '' then;
        C.Note();
    end;

    local procedure FormatInTheReport()
    begin
        if Format(1) = '' then;
        C.Note();
    end;

    local procedure NoteInTheReport()
    begin
        C.Note();
    end;

    var
        C: Codeunit "DOT RcConv Log";
}

codeunit 99448 "DOT RcConv Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        C: Codeunit "DOT RcConv Log";

    // Runs report `Id` once per operation and observes, per culture, the operations after which the trigger has it.
    local procedure ObserveOperations(Id: Integer; AlCodeSetsTheCulture: Boolean; var Obs: Codeunit "Probe Observer")
    var
        ByCulture: Dictionary of [Text, Text];
        Ops: List of [Text];
        Op: Text;
    begin
        Ops.Add('none');
        Ops.Add('Format Integer');
        Ops.Add('Format BigInteger');
        Ops.Add('Format Decimal');
        Ops.Add('Format Text');
        Ops.Add('Format Code');
        Ops.Add('Format Boolean');
        Ops.Add('Format Date');
        Ops.Add('Format Time');
        Ops.Add('Format DateTime');
        Ops.Add('Format Guid');
        Ops.Add('Format Option');
        Ops.Add('Format Enum');
        Ops.Add('Format Duration');
        Ops.Add('Format DateFormula');
        Ops.Add('Format Char');
        Ops.Add('Format Byte');
        Ops.Add('Format Variant');
        Ops.Add('Format RecordId');
        Ops.Add('Format Record');
        Ops.Add('Format JsonObject');
        Ops.Add('Format field');
        Ops.Add('Format Decimal, 0, 9');
        Ops.Add('Format Decimal, 8');
        Ops.Add('Format Date, format text');
        Ops.Add('ToText Integer');
        Ops.Add('ToText Decimal');
        Ops.Add('ToText Decimal invariant');
        Ops.Add('ToText Date');
        Ops.Add('ToText Boolean');
        Ops.Add('ToText Guid');
        Ops.Add('StrSubstNo Text');
        Ops.Add('StrSubstNo Integer');
        Ops.Add('StrSubstNo Decimal');
        Ops.Add('StrSubstNo no value');
        Ops.Add('Evaluate Integer');
        Ops.Add('Evaluate Decimal');
        Ops.Add('Evaluate Date');
        Ops.Add('Evaluate Date, no format');
        Ops.Add('Evaluate Time');
        Ops.Add('Evaluate DateTime');
        Ops.Add('Evaluate Boolean');
        Ops.Add('Evaluate Guid');
        Ops.Add('Evaluate DateFormula');
        Ops.Add('Evaluate Duration');
        Ops.Add('CalcDate');
        Ops.Add('Date2DMY');
        Ops.Add('CreateDateTime');
        Ops.Add('DT2Date');
        Ops.Add('Today');
        Ops.Add('CurrentDateTime');
        Ops.Add('WorkDate');
        Ops.Add('Round');
        Ops.Add('arithmetic');
        Ops.Add('text addition');
        Ops.Add('StrLen, CopyStr, StrPos');
        Ops.Add('UpperCase');
        Ops.Add('ConvertStr, DelChr, PadStr');
        Ops.Add('IncStr');
        Ops.Add('SelectStr');
        Ops.Add('Text.Split, Replace, Contains');
        Ops.Add('TextBuilder');
        Ops.Add('List, Dictionary');
        Ops.Add('SetRange');
        Ops.Add('SetFilter Text');
        Ops.Add('SetFilter value');
        Ops.Add('GetFilter');
        Ops.Add('GetFilters');
        Ops.Add('GetView');
        Ops.Add('SetView');
        Ops.Add('GetPosition');
        Ops.Add('FindFirst');
        Ops.Add('FindSet, Next');
        Ops.Add('Get');
        Ops.Add('Count');
        Ops.Add('FieldCaption');
        Ops.Add('TableCaption');
        Ops.Add('TestField');
        Ops.Add('RecordRef field value');
        Ops.Add('FieldRef.SetRange');
        Ops.Add('JsonObject.Add, WriteTo');
        Ops.Add('JsonValue.SetValue, AsText');
        Ops.Add('CreateGuid');
        Ops.Add('CompanyName, UserId');
        Ops.Add('GlobalLanguage');
        Ops.Add('Sleep');
        Ops.Add('Random');
        Ops.Add('Error in a TryFunction');
        Ops.Add('Format in a codeunit');
        Ops.Add('CurrReport.Language read');
        Ops.Add('CurrReport.FormatRegion read');
        Ops.Add('CurrReport.ObjectId');
        foreach Op in Ops do begin
            C.Start(Op, AlCodeSetsTheCulture);
            Report.Run(Id, false);
            if ByCulture.ContainsKey(C.Take()) then
                ByCulture.Set(C.Take(), ByCulture.Get(C.Take()) + ' | ' + Op)
            else
                ByCulture.Add(C.Take(), Op);
        end;
        foreach Op in ByCulture.Keys() do
            Obs.Observe(Op, ByCulture.Get(Op));
    end;

    [Test]
    procedure ReportCulture_RowAfterOperation_RegionSetInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOperations(Report::"DOT RcConv None", false, Obs);
        Obs.Expect('en-US', 'none | ToText Decimal invariant | StrSubstNo Text | StrSubstNo no value | Evaluate Integer | Evaluate Decimal | Evaluate Date | Evaluate Guid | Evaluate DateFormula | Date2DMY | CreateDateTime | DT2Date | Today | CurrentDateTime | WorkDate | Round | arithmetic | text addition | StrLen, CopyStr, StrPos | UpperCase | ConvertStr, DelChr, PadStr | IncStr | SelectStr | Text.Split, Replace, Contains | TextBuilder | List, Dictionary | SetRange | SetFilter Text | SetFilter value | GetView | SetView | FindFirst | FindSet, Next | Get | Count | FieldCaption | TableCaption | TestField | FieldRef.SetRange | JsonObject.Add, WriteTo | JsonValue.SetValue, AsText | CreateGuid | CompanyName, UserId | GlobalLanguage | Sleep | Random | Error in a TryFunction | Format in a codeunit | CurrReport.Language read | CurrReport.FormatRegion read | CurrReport.ObjectId');
        Obs.Expect('de-DE', 'Format Integer | Format BigInteger | Format Decimal | Format Text | Format Code | Format Boolean | Format Date | Format Time | Format DateTime | Format Guid | Format Option | Format Enum | Format Duration | Format DateFormula | Format Char | Format Byte | Format Variant | Format RecordId | Format Record | Format JsonObject | Format field | Format Decimal, 0, 9 | Format Decimal, 8 | Format Date, format text | ToText Integer | ToText Decimal | ToText Date | ToText Boolean | ToText Guid | StrSubstNo Integer | StrSubstNo Decimal | Evaluate Date, no format | Evaluate Time | Evaluate DateTime | Evaluate Boolean | Evaluate Duration | CalcDate | GetFilter | GetFilters | GetPosition | RecordRef field value');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_RowAfterOperation_PropertyAndOtherRegionSet()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOperations(Report::"DOT RcConv De", false, Obs);
        Obs.Expect('de-DE', 'none | ToText Decimal invariant | StrSubstNo Text | StrSubstNo no value | Evaluate Integer | Evaluate Decimal | Evaluate Date | Evaluate Guid | Evaluate DateFormula | Date2DMY | CreateDateTime | DT2Date | Today | CurrentDateTime | WorkDate | Round | arithmetic | text addition | StrLen, CopyStr, StrPos | UpperCase | ConvertStr, DelChr, PadStr | IncStr | SelectStr | Text.Split, Replace, Contains | TextBuilder | List, Dictionary | SetRange | SetFilter Text | SetFilter value | GetView | SetView | FindFirst | FindSet, Next | Get | Count | FieldCaption | TableCaption | TestField | FieldRef.SetRange | JsonObject.Add, WriteTo | JsonValue.SetValue, AsText | CreateGuid | CompanyName, UserId | GlobalLanguage | Sleep | Random | Error in a TryFunction | Format in a codeunit | CurrReport.Language read | CurrReport.FormatRegion read | CurrReport.ObjectId');
        Obs.Expect('en-GB', 'Format Integer | Format BigInteger | Format Decimal | Format Text | Format Code | Format Boolean | Format Date | Format Time | Format DateTime | Format Guid | Format Option | Format Enum | Format Duration | Format DateFormula | Format Char | Format Byte | Format Variant | Format RecordId | Format Record | Format JsonObject | Format field | Format Decimal, 0, 9 | Format Decimal, 8 | Format Date, format text | ToText Integer | ToText Decimal | ToText Date | ToText Boolean | ToText Guid | StrSubstNo Integer | StrSubstNo Decimal | Evaluate Date, no format | Evaluate Time | Evaluate DateTime | Evaluate Boolean | Evaluate Duration | CalcDate | GetFilter | GetFilters | GetPosition | RecordRef field value');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_RowAfterOperation_CultureSetByAlCode()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOperations(Report::"DOT RcConv None", true, Obs);
        Obs.Expect('ja-JP', 'none | ToText Decimal invariant | StrSubstNo Text | StrSubstNo no value | Evaluate Integer | Evaluate Decimal | Evaluate Date | Evaluate Guid | Evaluate DateFormula | Date2DMY | CreateDateTime | DT2Date | Today | CurrentDateTime | WorkDate | Round | arithmetic | text addition | StrLen, CopyStr, StrPos | UpperCase | ConvertStr, DelChr, PadStr | IncStr | SelectStr | Text.Split, Replace, Contains | TextBuilder | List, Dictionary | SetRange | SetFilter Text | SetFilter value | GetView | SetView | FindFirst | FindSet, Next | Get | Count | FieldCaption | TableCaption | TestField | FieldRef.SetRange | JsonObject.Add, WriteTo | JsonValue.SetValue, AsText | CreateGuid | CompanyName, UserId | GlobalLanguage | Sleep | Random | Error in a TryFunction | Format in a codeunit | CurrReport.Language read | CurrReport.FormatRegion read | CurrReport.ObjectId');
        Obs.Expect('de-DE', 'Format Integer | Format BigInteger | Format Decimal | Format Text | Format Code | Format Boolean | Format Date | Format Time | Format DateTime | Format Guid | Format Option | Format Enum | Format Duration | Format DateFormula | Format Char | Format Byte | Format Variant | Format RecordId | Format Record | Format JsonObject | Format field | Format Decimal, 0, 9 | Format Decimal, 8 | Format Date, format text | ToText Integer | ToText Decimal | ToText Date | ToText Boolean | ToText Guid | StrSubstNo Integer | StrSubstNo Decimal | Evaluate Date, no format | Evaluate Time | Evaluate DateTime | Evaluate Boolean | Evaluate Duration | CalcDate | GetFilter | GetFilters | GetPosition | RecordRef field value');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_ScopeOfFormat()
    var
        Obs: Codeunit "Probe Observer";
    begin
        C.Start('', false);
        Report.Run(Report::"DOT RcConv Scope", false);
        C.Note();
        Obs.Observe('places', C.Take());
        Obs.Expect('places', 'de-DE, en-US, de-DE, en-US, en-US, de-DE, en-US, de-DE, en-US, de-DE, de-DE, de-DE, en-US, en-US, de-DE, en-US, de-DE, en-US, de-DE, de-DE, de-DE, en-US, en-US, de-DE, en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_FormatInTest_CultureSetByAlCode()
    var
        Obs: Codeunit "Probe Observer";
        Culture: DotNet LtRvCulture;
        Old: DotNet LtRvCulture;
    begin
        Old := Culture.CurrentCulture;
        C.Start('', false);
        C.NewCulture(Culture);
        Culture.CurrentCulture := Culture;
        C.Note();
        C.FormatHere();
        C.Note();
        if Format(1) = '' then;
        C.Note();
        Culture.CurrentCulture := Old;
        Obs.Observe('set, Format in a procedure, Format here', C.Take());
        Obs.Expect('set, Format in a procedure, Format here', 'ja-JP, ja-JP, en-US');
        Obs.Verify();
    end;
}
