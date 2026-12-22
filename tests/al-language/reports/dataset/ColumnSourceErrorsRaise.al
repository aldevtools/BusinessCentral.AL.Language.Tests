// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the table 64073, codeunits 92662-92664, reports 92670-92678 and the test codeunits 92665-92667 of this file (92661 is not used).
// Probe (al-runtime issue 6924, runner pull request 11000): follow-up of ColumnSourceErrors.al, ColumnSourceErrorsMore.al,
//   ColumnSourceErrorsArgs.al and ColumnSourceErrorsFormats.al. Those measured a few error forms. This file measures every way a call
//   can fail that is the source of a report column, as a matrix: the same 74 raise sites for three call targets (Rep_<Site>: a
//   procedure of the report; Tab_<Site>: a procedure of a table, called on a global Record variable of the report; Cu_<Site>: a
//   procedure of a codeunit, called on a global Codeunit variable of the report), and the same 16 argument failures for the same
//   three targets (Rep_Arg_<Kind>, Tab_Arg_<Kind>, Cu_Arg_<Kind>: the error is raised while an argument of the call is evaluated,
//   one report with 16 columns per target). Every cell runs Report.SaveAs as Xml in a TryFunction, as a statement and as
//   Ok := Report.SaveAs; Scoped_<Site> cells run the site in a procedure with ErrorBehavior(Collect).
//   Sites: Error with a local Text, a concatenation, StrSubstNo, a literal with arguments, a global Label, Text, Text[20], Code;
//   FieldError with a global Label, Text, Code and a local Text; TestField and FieldError with ErrorInfo (collectible or not);
//   Error(ErrorInfo); operators and overflows in the body; Modify, Delete, Rename, FindFirst, FindSet, Get and GetBySystemId of
//   a missing or empty row; a Validate trigger that fails; Codeunit.Run; Evaluate of Decimal, Date, Boolean and Option; TestField,
//   FieldError and Get on a temporary record; the Id a record variable of the row table shows (see the last bullet).
// Result (measured on BC 27.5, 28.5 and 29.0; 28.5 and 29.0 are alike; the target and the site make no difference unless said):
//   - Every error raised inside the called procedure is wrapped: the error code is ReportSourceExpression and the text is
//     "The SourceExpr for report control '<column>' is not valid. The following error occurred: <original text>". The row count
//     is unchanged, as a statement the save raises, Ok := Report.SaveAs answers false and leaves the same error as the last error.
//     The call stack facts (frames of the test codeunit, a frame of an object of the target) are in the assertions.
//   - The wrapper does not depend on the form of the text (local, concatenated, StrSubstNo, literal arguments, global Label, Text,
//     Text[20], Code), on ErrorInfo (collectible or not) or on a procedure with ErrorBehavior(Collect) (Scoped_ cells: a
//     collectible error is rethrown with a frame of the target in the stack; two collected errors give "Multiple errors occurred
//     during the operation the first of which is: ..."; a collectible error with an empty message gives a wrapper with an empty
//     message; an Internal error gives the text with a Correlation Id).
//   - Insert of an existing row is not wrapped: the code is DB:RecordExists and the text is the Insert text of the table.
//     Substring(2, 5) of 'abc' raises nothing. A Code[3] parameter given a Code[20] value of length 8 raises the length error, wrapped.
//   - Errors while an argument is evaluated (division by zero, modulus, overflow of Integer, BigInteger, Decimal, Duration, a Code
//     value too long for a Code[3] parameter) are wrapped on BC 28 and 29. On BC 27 the operator and overflow errors are not wrapped:
//     the code is AL:DivideByZero or AL:Overflow, the text is the error text, and Ok := Report.SaveAs raises the error instead of
//     answering false (the keys of the test differ, see the #if BC28PLUS blocks).
//   - The Id of a record variable of the row table that is never assigned, read inside the call: in the report that holds the
//     procedure (Rep_), the first global variable (Setup) shows the Id of the row being processed (1), also when a table procedure
//     is called on it (Rep_GlobalMethodIdRead); a second global of the same table (Setup2), a local variable and a temporary
//     record show 0 (Rep_Global2IdRead, Rep_LocalIdRead, Rep_Global2MethodIdRead, Rep_TmpTestField). In the table and codeunit
//     targets every such variable, also the global record variable of the report that the method is called on (Tab_), shows 0.
//     TestField (also with a value or an ErrorInfo) shows this Id in its text ("...in RCE Row: Id=1." for Rep_TfPlain, Id=0 for
//     Tab_TfPlain and Cu_TfPlain); FieldError shows it as Id='1' or Id='0' the same way. The probe passes no record anywhere (no value, var or Init is involved); every variable is read as declared.
//     Why the first global of the report is bound to the row is not measured; this is the answer for these shapes only.
// Not measured: a second company, an error raised only on a later row, report
//   extensions, layouts other than none, formats other than Xml (ColumnSourceErrorsFormats.al).
// BC versions: 27-29

table 64073 "RCE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Mode; Integer) { DataClassification = SystemMetadata; }
        field(3; "Report Id"; Integer) { DataClassification = SystemMetadata; }
        field(4; Trig; Integer)
        {
            DataClassification = SystemMetadata;
            trigger OnValidate()
            begin
                Error('Validate trigger failure');
            end;
        }
        field(5; A; Integer) { DataClassification = SystemMetadata; }
        field(6; Dec; Decimal) { DataClassification = SystemMetadata; }
        field(7; Big; BigInteger) { DataClassification = SystemMetadata; }
        field(8; Dur; Duration) { DataClassification = SystemMetadata; }
        field(10; ZI1; Integer) { DataClassification = SystemMetadata; }
        field(11; ZI2; Integer) { DataClassification = SystemMetadata; }
        field(12; ZD1; Decimal) { DataClassification = SystemMetadata; }
        field(13; ZD2; Decimal) { DataClassification = SystemMetadata; }
        field(14; ZD3; Decimal) { DataClassification = SystemMetadata; }
        field(15; ZB1; BigInteger) { DataClassification = SystemMetadata; }
        field(16; ZB2; BigInteger) { DataClassification = SystemMetadata; }
        field(17; ZU1; Duration) { DataClassification = SystemMetadata; }
        field(18; ZU2; Duration) { DataClassification = SystemMetadata; }
        field(19; ZU3; Duration) { DataClassification = SystemMetadata; }
        field(20; IMax; Integer) { DataClassification = SystemMetadata; }
        field(21; IP; Integer) { DataClassification = SystemMetadata; }
        field(22; IMin; Integer) { DataClassification = SystemMetadata; }
        field(23; IN1; Integer) { DataClassification = SystemMetadata; }
        field(24; IN2; Integer) { DataClassification = SystemMetadata; }
        field(25; DMax; Decimal) { DataClassification = SystemMetadata; }
        field(26; DM; Decimal) { DataClassification = SystemMetadata; }
        field(27; BMax; BigInteger) { DataClassification = SystemMetadata; }
        field(28; BP; BigInteger) { DataClassification = SystemMetadata; }
        field(29; Cd; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure RaiseId()
    begin
        Error('Method Id %1', Rec.Id);
    end;

    var
        GText: Text;
        GText20: Text[20];
        GCode: Code[20];
        GLabel: Label 'Global label %1', Comment = '%1 = number';
        GLabel2: Label 'must be set from a label';
        Setup2: Record "RCE Row";

    procedure TakeInt(N: Integer): Text
    begin
        exit('I' + Format(N));
    end;

    procedure TakeDec(N: Decimal): Text
    begin
        exit('D' + Format(N));
    end;

    procedure TakeBig(N: BigInteger): Text
    begin
        exit('B' + Format(N));
    end;

    procedure TakeDur(N: Duration): Text
    begin
        exit('U' + Format(N));
    end;

    procedure TakeCode3(C: Code[3]): Text
    begin
        exit('C' + C);
    end;

    procedure Plain(Mode: Integer; No: Integer): Text
    var
        Err: ErrorInfo;
        Err2: ErrorInfo;
        Other: Record "RCE Row";
        TmpRec: Record "RCE Row" temporary;
        T: Text;
        I: Integer;
        ZI: Integer;
        D: Decimal;
        ZD: Decimal;
        BI: BigInteger;
        ZBI: BigInteger;
        By: Byte;
        ZBy: Byte;
        Ch: Char;
        ZCh: Char;
        Du: Duration;
        ZDu: Duration;
        Op: Option A,B;
        Gd: Guid;
        Dt: Date;
        Bo: Boolean;
    begin
        case Mode of
            1:
                begin
                    T := 'Local text failure';
                    Error(T);
                end;
            2:
                begin
                    Error('Concat ' + Format(No));
                end;
            3:
                begin
                    Error(StrSubstNo('Subst %1', No));
                end;
            4:
                begin
                    Error('Literal %1 and %2', No, 'x');
                end;
            5:
                begin
                    Error(GLabel, No);
                end;
            6:
                begin
                    GText := 'Global text failure';
                    Error(GText);
                end;
            7:
                begin
                    GText := 'Global text %1';
                    Error(GText, No);
                end;
            8:
                begin
                    GText20 := 'Global text twenty';
                    Error(GText20);
                end;
            9:
                begin
                    GCode := 'GLOBALCODE';
                    Error(GCode);
                end;
            10:
                begin
                    GCode := 'CODE %1';
                    Error(GCode, No);
                end;
            11:
                begin
                    Rec.FieldError("Report Id", GLabel2);
                end;
            12:
                begin
                    GText := 'must be set globally';
                    Rec.FieldError("Report Id", GText);
                end;
            13:
                begin
                    GCode := 'MUSTBESET';
                    Rec.FieldError("Report Id", GCode);
                end;
            14:
                begin
                    T := 'must be set locally';
                    Rec.FieldError("Report Id", T);
                end;
            15:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Rec.TestField("Report Id", Err);
                end;
            16:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Rec.TestField("Report Id", Err);
                end;
            17:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Rec.TestField("Report Id", 5, Err);
                end;
            18:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Rec.TestField("Report Id", 5, Err);
                end;
            19:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Rec.FieldError("Report Id", Err);
                end;
            20:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Rec.FieldError("Report Id", Err);
                end;
            21:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Error(Err);
                end;
            22:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                end;
            23:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Err2.Message := 'Second message';
                    Err2.Collectible := true;
                    Error(Err2);
                end;
            24:
                begin
                    Err.Collectible := true;
                    Error(Err);
                end;
            25:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Error('Plain after collected');
                end;
            26:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            27:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            28:
                begin
                    Error('Plain failure');
                end;
            29:
                begin
                    Rec.TestField("Report Id");
                end;
            30:
                begin
                    Other.Get(999);
                end;
            31:
                begin
                    I := No div ZI;
                end;
            32:
                begin
                    I := No mod ZI;
                end;
            33:
                begin
                    D := 5 / ZD;
                end;
            34:
                begin
                    I := 5.5 div ZD;
                end;
            35:
                begin
                    I := No div ZD;
                end;
            36:
                begin
                    BI := 5 div ZBI;
                end;
            37:
                begin
                    BI := 5 mod ZBI;
                end;
            38:
                begin
                    By := 7;
                    By := By div ZBy;
                end;
            39:
                begin
                    By := 7;
                    By := By mod ZBy;
                end;
            40:
                begin
                    Ch := 'a';
                    I := Ch div ZCh;
                end;
            41:
                begin
                    Op := Op::B;
                    I := Op div ZI;
                end;
            42:
                begin
                    Du := 5000;
                    Du := Du / ZI;
                end;
            43:
                begin
                    Du := 5000;
                    Du := Du div ZI;
                end;
            44:
                begin
                    Du := 5000;
                    Du := Du mod ZI;
                end;
            45:
                begin
                    Du := 5000;
                    ZDu := 0;
                    Du := Du / ZDu;
                end;
            46:
                begin
                    I := 2147483647;
                    I := I + No;
                end;
            47:
                begin
                    I := -2147483647 - 1;
                    I := I div -No;
                end;
            48:
                begin
                    I := -2147483647 - 1;
                    I := I mod -No;
                end;
            49:
                begin
                    D := 1000000000000000000.0;
                    D := D * D * D;
                end;
            50:
                begin
                    BI := 9223372036854775807L;
                    BI := BI + No;
                end;
            51:
                begin
                    Other.Id := 999;
                    Other.Modify();
                end;
            52:
                begin
                    Other.Id := 1;
                    Other.Insert();
                end;
            53:
                begin
                    Other.Id := 999;
                    Other.Delete();
                end;
            54:
                begin
                    Other.Id := 999;
                    Other.Rename(1000);
                end;
            55:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindFirst();
                end;
            56:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindSet();
                end;
            57:
                begin
                    Evaluate(Gd, '{00000000-0000-0000-0000-000000000001}');
                    Other.GetBySystemId(Gd);
                end;
            58:
                begin
                    Rec.Validate(Trig, 1);
                end;
            59:
                begin
                    Codeunit.Run(Codeunit::"RCE Fail");
                end;
            60:
                begin
                    Evaluate(D, 'x');
                end;
            61:
                begin
                    Evaluate(Dt, 'x');
                end;
            62:
                begin
                    Evaluate(Bo, 'x');
                end;
            63:
                begin
                    Evaluate(Op, 'zzz');
                end;
            64:
                begin
                    T := 'abc';
                    T := T.Substring(2, 5);
                end;
            65:
                begin
                    TmpRec.TestField("Report Id");
                end;
            66:
                begin
                    TmpRec.FieldError("Report Id", 'must be set');
                end;
            67:
                begin
                    TmpRec.Get(999);
                end;
            68:
                begin
                    Error('Global Id %1', Rec.Id);
                end;
            69:
                begin
                    Error('Second global Id %1', Setup2.Id);
                end;
            70:
                begin
                    Error('Local Id %1', Other.Id);
                end;
            71:
                begin
                    Other.TestField("Report Id");
                end;
            72:
                begin
                    Rec.RaiseId();
                end;
            73:
                begin
                    Setup2.RaiseId();
                end;
            74:
                begin
                    Setup2.TestField("Report Id");
                end;
        end;
        exit('Value ' + Format(No));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure Scoped(Mode: Integer; No: Integer): Text
    begin
        exit(Plain(Mode, No));
    end;
}

enum 92661 "RCE Kind"
{
    value(0; Zero) { }
    value(1; One) { }
}

codeunit 92662 "RCE Fail"
{
    trigger OnRun()
    begin
        Error('Run failure');
    end;
}

codeunit 92663 "RCE Meth"
{
    var
        Setup: Record "RCE Row";
        GText: Text;
        GText20: Text[20];
        GCode: Code[20];
        GLabel: Label 'Global label %1', Comment = '%1 = number';
        GLabel2: Label 'must be set from a label';
        Setup2: Record "RCE Row";

    procedure Plain(Mode: Integer; No: Integer): Text
    var
        Err: ErrorInfo;
        Err2: ErrorInfo;
        Other: Record "RCE Row";
        TmpRec: Record "RCE Row" temporary;
        T: Text;
        I: Integer;
        ZI: Integer;
        D: Decimal;
        ZD: Decimal;
        BI: BigInteger;
        ZBI: BigInteger;
        By: Byte;
        ZBy: Byte;
        Ch: Char;
        ZCh: Char;
        Du: Duration;
        ZDu: Duration;
        Op: Option A,B;
        Gd: Guid;
        Dt: Date;
        Bo: Boolean;
    begin
        case Mode of
            1:
                begin
                    T := 'Local text failure';
                    Error(T);
                end;
            2:
                begin
                    Error('Concat ' + Format(No));
                end;
            3:
                begin
                    Error(StrSubstNo('Subst %1', No));
                end;
            4:
                begin
                    Error('Literal %1 and %2', No, 'x');
                end;
            5:
                begin
                    Error(GLabel, No);
                end;
            6:
                begin
                    GText := 'Global text failure';
                    Error(GText);
                end;
            7:
                begin
                    GText := 'Global text %1';
                    Error(GText, No);
                end;
            8:
                begin
                    GText20 := 'Global text twenty';
                    Error(GText20);
                end;
            9:
                begin
                    GCode := 'GLOBALCODE';
                    Error(GCode);
                end;
            10:
                begin
                    GCode := 'CODE %1';
                    Error(GCode, No);
                end;
            11:
                begin
                    Setup.FieldError("Report Id", GLabel2);
                end;
            12:
                begin
                    GText := 'must be set globally';
                    Setup.FieldError("Report Id", GText);
                end;
            13:
                begin
                    GCode := 'MUSTBESET';
                    Setup.FieldError("Report Id", GCode);
                end;
            14:
                begin
                    T := 'must be set locally';
                    Setup.FieldError("Report Id", T);
                end;
            15:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", Err);
                end;
            16:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", Err);
                end;
            17:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", 5, Err);
                end;
            18:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", 5, Err);
                end;
            19:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.FieldError("Report Id", Err);
                end;
            20:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.FieldError("Report Id", Err);
                end;
            21:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Error(Err);
                end;
            22:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                end;
            23:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Err2.Message := 'Second message';
                    Err2.Collectible := true;
                    Error(Err2);
                end;
            24:
                begin
                    Err.Collectible := true;
                    Error(Err);
                end;
            25:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Error('Plain after collected');
                end;
            26:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            27:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            28:
                begin
                    Error('Plain failure');
                end;
            29:
                begin
                    Setup.TestField("Report Id");
                end;
            30:
                begin
                    Other.Get(999);
                end;
            31:
                begin
                    I := No div ZI;
                end;
            32:
                begin
                    I := No mod ZI;
                end;
            33:
                begin
                    D := 5 / ZD;
                end;
            34:
                begin
                    I := 5.5 div ZD;
                end;
            35:
                begin
                    I := No div ZD;
                end;
            36:
                begin
                    BI := 5 div ZBI;
                end;
            37:
                begin
                    BI := 5 mod ZBI;
                end;
            38:
                begin
                    By := 7;
                    By := By div ZBy;
                end;
            39:
                begin
                    By := 7;
                    By := By mod ZBy;
                end;
            40:
                begin
                    Ch := 'a';
                    I := Ch div ZCh;
                end;
            41:
                begin
                    Op := Op::B;
                    I := Op div ZI;
                end;
            42:
                begin
                    Du := 5000;
                    Du := Du / ZI;
                end;
            43:
                begin
                    Du := 5000;
                    Du := Du div ZI;
                end;
            44:
                begin
                    Du := 5000;
                    Du := Du mod ZI;
                end;
            45:
                begin
                    Du := 5000;
                    ZDu := 0;
                    Du := Du / ZDu;
                end;
            46:
                begin
                    I := 2147483647;
                    I := I + No;
                end;
            47:
                begin
                    I := -2147483647 - 1;
                    I := I div -No;
                end;
            48:
                begin
                    I := -2147483647 - 1;
                    I := I mod -No;
                end;
            49:
                begin
                    D := 1000000000000000000.0;
                    D := D * D * D;
                end;
            50:
                begin
                    BI := 9223372036854775807L;
                    BI := BI + No;
                end;
            51:
                begin
                    Other.Id := 999;
                    Other.Modify();
                end;
            52:
                begin
                    Other.Id := 1;
                    Other.Insert();
                end;
            53:
                begin
                    Other.Id := 999;
                    Other.Delete();
                end;
            54:
                begin
                    Other.Id := 999;
                    Other.Rename(1000);
                end;
            55:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindFirst();
                end;
            56:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindSet();
                end;
            57:
                begin
                    Evaluate(Gd, '{00000000-0000-0000-0000-000000000001}');
                    Other.GetBySystemId(Gd);
                end;
            58:
                begin
                    Setup.Validate(Trig, 1);
                end;
            59:
                begin
                    Codeunit.Run(Codeunit::"RCE Fail");
                end;
            60:
                begin
                    Evaluate(D, 'x');
                end;
            61:
                begin
                    Evaluate(Dt, 'x');
                end;
            62:
                begin
                    Evaluate(Bo, 'x');
                end;
            63:
                begin
                    Evaluate(Op, 'zzz');
                end;
            64:
                begin
                    T := 'abc';
                    T := T.Substring(2, 5);
                end;
            65:
                begin
                    TmpRec.TestField("Report Id");
                end;
            66:
                begin
                    TmpRec.FieldError("Report Id", 'must be set');
                end;
            67:
                begin
                    TmpRec.Get(999);
                end;
            68:
                begin
                    Error('Global Id %1', Setup.Id);
                end;
            69:
                begin
                    Error('Second global Id %1', Setup2.Id);
                end;
            70:
                begin
                    Error('Local Id %1', Other.Id);
                end;
            71:
                begin
                    Other.TestField("Report Id");
                end;
            72:
                begin
                    Setup.RaiseId();
                end;
            73:
                begin
                    Setup2.RaiseId();
                end;
            74:
                begin
                    Setup2.TestField("Report Id");
                end;
        end;
        exit('Value ' + Format(No));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure Scoped(Mode: Integer; No: Integer): Text
    begin
        exit(Plain(Mode, No));
    end;
}
codeunit 92664 "RCE Arg Meth"
{
    procedure TakeInt(N: Integer): Text
    begin
        exit('I' + Format(N));
    end;

    procedure TakeDec(N: Decimal): Text
    begin
        exit('D' + Format(N));
    end;

    procedure TakeBig(N: BigInteger): Text
    begin
        exit('B' + Format(N));
    end;

    procedure TakeDur(N: Duration): Text
    begin
        exit('U' + Format(N));
    end;

    procedure TakeCode3(C: Code[3]): Text
    begin
        exit('C' + C);
    end;
}

report 92670 "RCE Rep Plain"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; Plain(Row.Mode, Row.Id)) { }
        }
    }

    var
        Setup: Record "RCE Row";
        GText: Text;
        GText20: Text[20];
        GCode: Code[20];
        GLabel: Label 'Global label %1', Comment = '%1 = number';
        GLabel2: Label 'must be set from a label';
        Setup2: Record "RCE Row";


    procedure TakeInt(N: Integer): Text
    begin
        exit('I' + Format(N));
    end;

    procedure TakeDec(N: Decimal): Text
    begin
        exit('D' + Format(N));
    end;

    procedure TakeBig(N: BigInteger): Text
    begin
        exit('B' + Format(N));
    end;

    procedure TakeDur(N: Duration): Text
    begin
        exit('U' + Format(N));
    end;

    procedure TakeCode3(C: Code[3]): Text
    begin
        exit('C' + C);
    end;

    procedure Plain(Mode: Integer; No: Integer): Text
    var
        Err: ErrorInfo;
        Err2: ErrorInfo;
        Other: Record "RCE Row";
        TmpRec: Record "RCE Row" temporary;
        T: Text;
        I: Integer;
        ZI: Integer;
        D: Decimal;
        ZD: Decimal;
        BI: BigInteger;
        ZBI: BigInteger;
        By: Byte;
        ZBy: Byte;
        Ch: Char;
        ZCh: Char;
        Du: Duration;
        ZDu: Duration;
        Op: Option A,B;
        Gd: Guid;
        Dt: Date;
        Bo: Boolean;
    begin
        case Mode of
            1:
                begin
                    T := 'Local text failure';
                    Error(T);
                end;
            2:
                begin
                    Error('Concat ' + Format(No));
                end;
            3:
                begin
                    Error(StrSubstNo('Subst %1', No));
                end;
            4:
                begin
                    Error('Literal %1 and %2', No, 'x');
                end;
            5:
                begin
                    Error(GLabel, No);
                end;
            6:
                begin
                    GText := 'Global text failure';
                    Error(GText);
                end;
            7:
                begin
                    GText := 'Global text %1';
                    Error(GText, No);
                end;
            8:
                begin
                    GText20 := 'Global text twenty';
                    Error(GText20);
                end;
            9:
                begin
                    GCode := 'GLOBALCODE';
                    Error(GCode);
                end;
            10:
                begin
                    GCode := 'CODE %1';
                    Error(GCode, No);
                end;
            11:
                begin
                    Setup.FieldError("Report Id", GLabel2);
                end;
            12:
                begin
                    GText := 'must be set globally';
                    Setup.FieldError("Report Id", GText);
                end;
            13:
                begin
                    GCode := 'MUSTBESET';
                    Setup.FieldError("Report Id", GCode);
                end;
            14:
                begin
                    T := 'must be set locally';
                    Setup.FieldError("Report Id", T);
                end;
            15:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", Err);
                end;
            16:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", Err);
                end;
            17:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", 5, Err);
                end;
            18:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", 5, Err);
                end;
            19:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.FieldError("Report Id", Err);
                end;
            20:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.FieldError("Report Id", Err);
                end;
            21:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Error(Err);
                end;
            22:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                end;
            23:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Err2.Message := 'Second message';
                    Err2.Collectible := true;
                    Error(Err2);
                end;
            24:
                begin
                    Err.Collectible := true;
                    Error(Err);
                end;
            25:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Error('Plain after collected');
                end;
            26:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            27:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            28:
                begin
                    Error('Plain failure');
                end;
            29:
                begin
                    Setup.TestField("Report Id");
                end;
            30:
                begin
                    Other.Get(999);
                end;
            31:
                begin
                    I := No div ZI;
                end;
            32:
                begin
                    I := No mod ZI;
                end;
            33:
                begin
                    D := 5 / ZD;
                end;
            34:
                begin
                    I := 5.5 div ZD;
                end;
            35:
                begin
                    I := No div ZD;
                end;
            36:
                begin
                    BI := 5 div ZBI;
                end;
            37:
                begin
                    BI := 5 mod ZBI;
                end;
            38:
                begin
                    By := 7;
                    By := By div ZBy;
                end;
            39:
                begin
                    By := 7;
                    By := By mod ZBy;
                end;
            40:
                begin
                    Ch := 'a';
                    I := Ch div ZCh;
                end;
            41:
                begin
                    Op := Op::B;
                    I := Op div ZI;
                end;
            42:
                begin
                    Du := 5000;
                    Du := Du / ZI;
                end;
            43:
                begin
                    Du := 5000;
                    Du := Du div ZI;
                end;
            44:
                begin
                    Du := 5000;
                    Du := Du mod ZI;
                end;
            45:
                begin
                    Du := 5000;
                    ZDu := 0;
                    Du := Du / ZDu;
                end;
            46:
                begin
                    I := 2147483647;
                    I := I + No;
                end;
            47:
                begin
                    I := -2147483647 - 1;
                    I := I div -No;
                end;
            48:
                begin
                    I := -2147483647 - 1;
                    I := I mod -No;
                end;
            49:
                begin
                    D := 1000000000000000000.0;
                    D := D * D * D;
                end;
            50:
                begin
                    BI := 9223372036854775807L;
                    BI := BI + No;
                end;
            51:
                begin
                    Other.Id := 999;
                    Other.Modify();
                end;
            52:
                begin
                    Other.Id := 1;
                    Other.Insert();
                end;
            53:
                begin
                    Other.Id := 999;
                    Other.Delete();
                end;
            54:
                begin
                    Other.Id := 999;
                    Other.Rename(1000);
                end;
            55:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindFirst();
                end;
            56:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindSet();
                end;
            57:
                begin
                    Evaluate(Gd, '{00000000-0000-0000-0000-000000000001}');
                    Other.GetBySystemId(Gd);
                end;
            58:
                begin
                    Setup.Validate(Trig, 1);
                end;
            59:
                begin
                    Codeunit.Run(Codeunit::"RCE Fail");
                end;
            60:
                begin
                    Evaluate(D, 'x');
                end;
            61:
                begin
                    Evaluate(Dt, 'x');
                end;
            62:
                begin
                    Evaluate(Bo, 'x');
                end;
            63:
                begin
                    Evaluate(Op, 'zzz');
                end;
            64:
                begin
                    T := 'abc';
                    T := T.Substring(2, 5);
                end;
            65:
                begin
                    TmpRec.TestField("Report Id");
                end;
            66:
                begin
                    TmpRec.FieldError("Report Id", 'must be set');
                end;
            67:
                begin
                    TmpRec.Get(999);
                end;
            68:
                begin
                    Error('Global Id %1', Setup.Id);
                end;
            69:
                begin
                    Error('Second global Id %1', Setup2.Id);
                end;
            70:
                begin
                    Error('Local Id %1', Other.Id);
                end;
            71:
                begin
                    Other.TestField("Report Id");
                end;
            72:
                begin
                    Setup.RaiseId();
                end;
            73:
                begin
                    Setup2.RaiseId();
                end;
            74:
                begin
                    Setup2.TestField("Report Id");
                end;
        end;
        exit('Value ' + Format(No));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure Scoped(Mode: Integer; No: Integer): Text
    begin
        exit(Plain(Mode, No));
    end;
}

report 92671 "RCE Rep Scoped"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; Scoped(Row.Mode, Row.Id)) { }
        }
    }

    var
        Setup: Record "RCE Row";
        GText: Text;
        GText20: Text[20];
        GCode: Code[20];
        GLabel: Label 'Global label %1', Comment = '%1 = number';
        GLabel2: Label 'must be set from a label';
        Setup2: Record "RCE Row";


    procedure TakeInt(N: Integer): Text
    begin
        exit('I' + Format(N));
    end;

    procedure TakeDec(N: Decimal): Text
    begin
        exit('D' + Format(N));
    end;

    procedure TakeBig(N: BigInteger): Text
    begin
        exit('B' + Format(N));
    end;

    procedure TakeDur(N: Duration): Text
    begin
        exit('U' + Format(N));
    end;

    procedure TakeCode3(C: Code[3]): Text
    begin
        exit('C' + C);
    end;

    procedure Plain(Mode: Integer; No: Integer): Text
    var
        Err: ErrorInfo;
        Err2: ErrorInfo;
        Other: Record "RCE Row";
        TmpRec: Record "RCE Row" temporary;
        T: Text;
        I: Integer;
        ZI: Integer;
        D: Decimal;
        ZD: Decimal;
        BI: BigInteger;
        ZBI: BigInteger;
        By: Byte;
        ZBy: Byte;
        Ch: Char;
        ZCh: Char;
        Du: Duration;
        ZDu: Duration;
        Op: Option A,B;
        Gd: Guid;
        Dt: Date;
        Bo: Boolean;
    begin
        case Mode of
            1:
                begin
                    T := 'Local text failure';
                    Error(T);
                end;
            2:
                begin
                    Error('Concat ' + Format(No));
                end;
            3:
                begin
                    Error(StrSubstNo('Subst %1', No));
                end;
            4:
                begin
                    Error('Literal %1 and %2', No, 'x');
                end;
            5:
                begin
                    Error(GLabel, No);
                end;
            6:
                begin
                    GText := 'Global text failure';
                    Error(GText);
                end;
            7:
                begin
                    GText := 'Global text %1';
                    Error(GText, No);
                end;
            8:
                begin
                    GText20 := 'Global text twenty';
                    Error(GText20);
                end;
            9:
                begin
                    GCode := 'GLOBALCODE';
                    Error(GCode);
                end;
            10:
                begin
                    GCode := 'CODE %1';
                    Error(GCode, No);
                end;
            11:
                begin
                    Setup.FieldError("Report Id", GLabel2);
                end;
            12:
                begin
                    GText := 'must be set globally';
                    Setup.FieldError("Report Id", GText);
                end;
            13:
                begin
                    GCode := 'MUSTBESET';
                    Setup.FieldError("Report Id", GCode);
                end;
            14:
                begin
                    T := 'must be set locally';
                    Setup.FieldError("Report Id", T);
                end;
            15:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", Err);
                end;
            16:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", Err);
                end;
            17:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.TestField("Report Id", 5, Err);
                end;
            18:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.TestField("Report Id", 5, Err);
                end;
            19:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Setup.FieldError("Report Id", Err);
                end;
            20:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Setup.FieldError("Report Id", Err);
                end;
            21:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Error(Err);
                end;
            22:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                end;
            23:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Err2.Message := 'Second message';
                    Err2.Collectible := true;
                    Error(Err2);
                end;
            24:
                begin
                    Err.Collectible := true;
                    Error(Err);
                end;
            25:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Error(Err);
                    Error('Plain after collected');
                end;
            26:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := false;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            27:
                begin
                    Err.Message := 'Info message';
                    Err.Collectible := true;
                    Err.ErrorType := ErrorType::Internal;
                    Error(Err);
                end;
            28:
                begin
                    Error('Plain failure');
                end;
            29:
                begin
                    Setup.TestField("Report Id");
                end;
            30:
                begin
                    Other.Get(999);
                end;
            31:
                begin
                    I := No div ZI;
                end;
            32:
                begin
                    I := No mod ZI;
                end;
            33:
                begin
                    D := 5 / ZD;
                end;
            34:
                begin
                    I := 5.5 div ZD;
                end;
            35:
                begin
                    I := No div ZD;
                end;
            36:
                begin
                    BI := 5 div ZBI;
                end;
            37:
                begin
                    BI := 5 mod ZBI;
                end;
            38:
                begin
                    By := 7;
                    By := By div ZBy;
                end;
            39:
                begin
                    By := 7;
                    By := By mod ZBy;
                end;
            40:
                begin
                    Ch := 'a';
                    I := Ch div ZCh;
                end;
            41:
                begin
                    Op := Op::B;
                    I := Op div ZI;
                end;
            42:
                begin
                    Du := 5000;
                    Du := Du / ZI;
                end;
            43:
                begin
                    Du := 5000;
                    Du := Du div ZI;
                end;
            44:
                begin
                    Du := 5000;
                    Du := Du mod ZI;
                end;
            45:
                begin
                    Du := 5000;
                    ZDu := 0;
                    Du := Du / ZDu;
                end;
            46:
                begin
                    I := 2147483647;
                    I := I + No;
                end;
            47:
                begin
                    I := -2147483647 - 1;
                    I := I div -No;
                end;
            48:
                begin
                    I := -2147483647 - 1;
                    I := I mod -No;
                end;
            49:
                begin
                    D := 1000000000000000000.0;
                    D := D * D * D;
                end;
            50:
                begin
                    BI := 9223372036854775807L;
                    BI := BI + No;
                end;
            51:
                begin
                    Other.Id := 999;
                    Other.Modify();
                end;
            52:
                begin
                    Other.Id := 1;
                    Other.Insert();
                end;
            53:
                begin
                    Other.Id := 999;
                    Other.Delete();
                end;
            54:
                begin
                    Other.Id := 999;
                    Other.Rename(1000);
                end;
            55:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindFirst();
                end;
            56:
                begin
                    Other.SetRange(Id, 999);
                    Other.FindSet();
                end;
            57:
                begin
                    Evaluate(Gd, '{00000000-0000-0000-0000-000000000001}');
                    Other.GetBySystemId(Gd);
                end;
            58:
                begin
                    Setup.Validate(Trig, 1);
                end;
            59:
                begin
                    Codeunit.Run(Codeunit::"RCE Fail");
                end;
            60:
                begin
                    Evaluate(D, 'x');
                end;
            61:
                begin
                    Evaluate(Dt, 'x');
                end;
            62:
                begin
                    Evaluate(Bo, 'x');
                end;
            63:
                begin
                    Evaluate(Op, 'zzz');
                end;
            64:
                begin
                    T := 'abc';
                    T := T.Substring(2, 5);
                end;
            65:
                begin
                    TmpRec.TestField("Report Id");
                end;
            66:
                begin
                    TmpRec.FieldError("Report Id", 'must be set');
                end;
            67:
                begin
                    TmpRec.Get(999);
                end;
            68:
                begin
                    Error('Global Id %1', Setup.Id);
                end;
            69:
                begin
                    Error('Second global Id %1', Setup2.Id);
                end;
            70:
                begin
                    Error('Local Id %1', Other.Id);
                end;
            71:
                begin
                    Other.TestField("Report Id");
                end;
            72:
                begin
                    Setup.RaiseId();
                end;
            73:
                begin
                    Setup2.RaiseId();
                end;
            74:
                begin
                    Setup2.TestField("Report Id");
                end;
        end;
        exit('Value ' + Format(No));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    procedure Scoped(Mode: Integer; No: Integer): Text
    begin
        exit(Plain(Mode, No));
    end;
}

report 92672 "RCE Rep Args"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(IntDiv; TakeInt(Row.A div Row.ZI1)) { }
            column(IntMod; TakeInt(Row.A mod Row.ZI2)) { }
            column(DecSlash; TakeDec(Row.Dec / Row.ZD1)) { }
            column(DecDiv; TakeInt(Row.Dec div Row.ZD2)) { }
            column(IntDivDecZero; TakeInt(Row.A div Row.ZD3)) { }
            column(BigDiv; TakeBig(Row.Big div Row.ZB1)) { }
            column(BigMod; TakeBig(Row.Big mod Row.ZB2)) { }
            column(DurSlash; TakeDur(Row.Dur / Row.ZU1)) { }
            column(DurDiv; TakeInt(Row.Dur div Row.ZU2)) { }
            column(DurMod; TakeInt(Row.Dur mod Row.ZU3)) { }
            column(IntOverflow; TakeInt(Row.IMax + Row.IP)) { }
            column(IntMinDiv; TakeInt(Row.IMin div Row.IN1)) { }
            column(IntMinMod; TakeInt(Row.IMin mod Row.IN2)) { }
            column(DecOverflow; TakeDec(Row.DMax * Row.DM * Row.DM)) { }
            column(BigOverflow; TakeBig(Row.BMax + Row.BP)) { }
            column(CodeLen; TakeCode3(Row.Cd)) { }
        }
    }

    var
        Setup: Record "RCE Row";
        GText: Text;
        GText20: Text[20];
        GCode: Code[20];
        GLabel: Label 'Global label %1', Comment = '%1 = number';
        GLabel2: Label 'must be set from a label';
        Setup2: Record "RCE Row";


    procedure TakeInt(N: Integer): Text
    begin
        exit('I' + Format(N));
    end;

    procedure TakeDec(N: Decimal): Text
    begin
        exit('D' + Format(N));
    end;

    procedure TakeBig(N: BigInteger): Text
    begin
        exit('B' + Format(N));
    end;

    procedure TakeDur(N: Duration): Text
    begin
        exit('U' + Format(N));
    end;

    procedure TakeCode3(C: Code[3]): Text
    begin
        exit('C' + C);
    end;
}

report 92673 "RCE Tab Plain"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; TabVar.Plain(Row.Mode, Row.Id)) { }
        }
    }

    var
        TabVar: Record "RCE Row";
}

report 92674 "RCE Tab Scoped"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; TabVar.Scoped(Row.Mode, Row.Id)) { }
        }
    }

    var
        TabVar: Record "RCE Row";
}

report 92675 "RCE Tab Args"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(IntDiv; TabVar.TakeInt(Row.A div Row.ZI1)) { }
            column(IntMod; TabVar.TakeInt(Row.A mod Row.ZI2)) { }
            column(DecSlash; TabVar.TakeDec(Row.Dec / Row.ZD1)) { }
            column(DecDiv; TabVar.TakeInt(Row.Dec div Row.ZD2)) { }
            column(IntDivDecZero; TabVar.TakeInt(Row.A div Row.ZD3)) { }
            column(BigDiv; TabVar.TakeBig(Row.Big div Row.ZB1)) { }
            column(BigMod; TabVar.TakeBig(Row.Big mod Row.ZB2)) { }
            column(DurSlash; TabVar.TakeDur(Row.Dur / Row.ZU1)) { }
            column(DurDiv; TabVar.TakeInt(Row.Dur div Row.ZU2)) { }
            column(DurMod; TabVar.TakeInt(Row.Dur mod Row.ZU3)) { }
            column(IntOverflow; TabVar.TakeInt(Row.IMax + Row.IP)) { }
            column(IntMinDiv; TabVar.TakeInt(Row.IMin div Row.IN1)) { }
            column(IntMinMod; TabVar.TakeInt(Row.IMin mod Row.IN2)) { }
            column(DecOverflow; TabVar.TakeDec(Row.DMax * Row.DM * Row.DM)) { }
            column(BigOverflow; TabVar.TakeBig(Row.BMax + Row.BP)) { }
            column(CodeLen; TabVar.TakeCode3(Row.Cd)) { }
        }
    }

    var
        TabVar: Record "RCE Row";
}

report 92676 "RCE Cu Plain"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Plain(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RCE Meth";
        ArgMeth: Codeunit "RCE Arg Meth";
}

report 92677 "RCE Cu Scoped"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(Val; Meth.Scoped(Row.Mode, Row.Id)) { }
        }
    }

    var
        Meth: Codeunit "RCE Meth";
        ArgMeth: Codeunit "RCE Arg Meth";
}

report 92678 "RCE Cu Args"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCE Row")
        {
            column(Id; Row.Id) { }
            column(IntDiv; ArgMeth.TakeInt(Row.A div Row.ZI1)) { }
            column(IntMod; ArgMeth.TakeInt(Row.A mod Row.ZI2)) { }
            column(DecSlash; ArgMeth.TakeDec(Row.Dec / Row.ZD1)) { }
            column(DecDiv; ArgMeth.TakeInt(Row.Dec div Row.ZD2)) { }
            column(IntDivDecZero; ArgMeth.TakeInt(Row.A div Row.ZD3)) { }
            column(BigDiv; ArgMeth.TakeBig(Row.Big div Row.ZB1)) { }
            column(BigMod; ArgMeth.TakeBig(Row.Big mod Row.ZB2)) { }
            column(DurSlash; ArgMeth.TakeDur(Row.Dur / Row.ZU1)) { }
            column(DurDiv; ArgMeth.TakeInt(Row.Dur div Row.ZU2)) { }
            column(DurMod; ArgMeth.TakeInt(Row.Dur mod Row.ZU3)) { }
            column(IntOverflow; ArgMeth.TakeInt(Row.IMax + Row.IP)) { }
            column(IntMinDiv; ArgMeth.TakeInt(Row.IMin div Row.IN1)) { }
            column(IntMinMod; ArgMeth.TakeInt(Row.IMin mod Row.IN2)) { }
            column(DecOverflow; ArgMeth.TakeDec(Row.DMax * Row.DM * Row.DM)) { }
            column(BigOverflow; ArgMeth.TakeBig(Row.BMax + Row.BP)) { }
            column(CodeLen; ArgMeth.TakeCode3(Row.Cd)) { }
        }
    }

    var
        Meth: Codeunit "RCE Meth";
        ArgMeth: Codeunit "RCE Arg Meth";
}

codeunit 92665 "LT ColErrRaise Rep"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Mode: Integer; Args: Boolean; First: Boolean)
    var
        Row: Record "RCE Row";
    begin
        Row.DeleteAll();
        if First then
            Observer.Discard();
        Row.Init();
        Row.Id := 1;
        Row.Mode := Mode;
        Row.A := 7;
        Row.Dec := 5;
        Row.Big := 5;
        Row.Dur := 5000;
        Row.IMax := 2147483647;
        Row.IMin := -2147483647 - 1;
        Row.DMax := 100000000000000.0;
        Row.BMax := 9223372036854775807L;
        Row.ZI1 := 1;
        Row.ZI2 := 1;
        Row.ZD1 := 1;
        Row.ZD2 := 1;
        Row.ZD3 := 1;
        Row.ZB1 := 1;
        Row.ZB2 := 1;
        Row.ZU1 := 1;
        Row.ZU2 := 1;
        Row.ZU3 := 1;
        Row.IP := 0;
        Row.IN1 := 1;
        Row.IN2 := 1;
        Row.DM := 1;
        Row.BP := 0;
        Row.Cd := 'AB';
        if Args then
            case Mode of
                1:
                    Row.ZI1 := 0;
                2:
                    Row.ZI2 := 0;
                3:
                    Row.ZD1 := 0;
                4:
                    Row.ZD2 := 0;
                5:
                    Row.ZD3 := 0;
                6:
                    Row.ZB1 := 0;
                7:
                    Row.ZB2 := 0;
                8:
                    Row.ZU1 := 0;
                9:
                    Row.ZU2 := 0;
                10:
                    Row.ZU3 := 0;
                11:
                    Row.IP := 1;
                12:
                    Row.IN1 := -1;
                13:
                    Row.IN2 := -1;
                14:
                    Row.DM := 100000000000.0;
                15:
                    Row.BP := 1;
                16:
                    Row.Cd := 'ABCDEFGH';
            end;
        Row.Insert();
    end;

    local procedure Columns(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Line := Line.Trim();
            if Line.StartsWith('<Column ') and not Line.StartsWith('<Column name="Id"') then
                Result += '[' + Line + ']';
        end;
        exit(Result);
    end;

    local procedure StackFacts(Stack: Text): Text
    var
        Frame: Text;
        Own: Integer;
        Target: Boolean;
    begin
        foreach Frame in Stack.Split('\') do begin
            if Frame.Contains('"LT ColErrRaise Rep"') then
                Own += 1;
            if Frame.Contains('"RCE ') then
                Target := true;
        end;
        exit(StrSubstNo('own=%1 target=%2', Own, Target));
    end;

    [TryFunction]
    local procedure TrySaveAs(ReportId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    [TryFunction]
    local procedure TrySaveAsOk(ReportId: Integer; var Ok: Boolean; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "RCE Row";
    begin
        exit(Row.Count());
    end;

    local procedure Run(ReportId: Integer; Mode: Integer; Args: Boolean)
    var
        Result: Text;
        Ok: Boolean;
    begin
        Initialize(Mode, Args, true);
        ClearLastError();
        if TrySaveAs(ReportId, Result) then
            Observer.Observe('stmt|columns', Result)
        else begin
            Observer.Observe('stmt|stack', StackFacts(GetLastErrorCallStack()));
            Observer.ObserveError('stmt');
        end;
        Observer.Observe('stmt|rows', Format(RowCount()));
        Initialize(Mode, Args, false);
        ClearLastError();
        if TrySaveAsOk(ReportId, Ok, Result) then begin
            Observer.Observe('ok', Format(Ok));
            Observer.Observe('ok|columns', Result);
            Observer.ObserveError('ok|last');
        end else
            Observer.ObserveError('ok|try');
    end;

    [Test]
    procedure Rep_Control()
    // CLAIM: a column whose source is a call of a procedure of the report and raises nothing writes its value (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the columns, the row count and the last error are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 0, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Args_Control()
    // CLAIM: all arguments of a call of a procedure of the report that is the source of 16 columns evaluate without an error: the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 0, true);
        Observer.Expect('stmt|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrLocalText()
    // CLAIM: Error of a local Text variable, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 1, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrConcat()
    // CLAIM: Error of a concatenation, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 2, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrStrSubstNo()
    // CLAIM: Error of StrSubstNo, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 3, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrLiteralArgs()
    // CLAIM: Error of a literal with two substitution values, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 4, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrLabelGlobal()
    // CLAIM: Error of a global Label with a substitution value, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 5, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrGTextArgs()
    // CLAIM: Error of a global Text with a substitution value, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 7, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrGText20()
    // CLAIM: Error of a global Text[20], raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 8, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ErrGCodeArgs()
    // CLAIM: Error of a global Code with a substitution value, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 10, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeLabel()
    // CLAIM: FieldError(Field, <global Label>), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 11, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeGText()
    // CLAIM: FieldError(Field, <global Text>), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 12, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeGCode()
    // CLAIM: FieldError(Field, <global Code>), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 13, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeLocalText()
    // CLAIM: FieldError(Field, <local Text>), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 14, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_IntMod()
    // CLAIM: Integer mod by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 32, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DecSlash()
    // CLAIM: Decimal / by a zero Decimal, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 33, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DecDiv()
    // CLAIM: Decimal div by a zero Decimal, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 34, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_IntDivDecZero()
    // CLAIM: Integer div by a Decimal zero, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 35, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 36, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 37, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ByteDiv()
    // CLAIM: Byte div by a zero Byte, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 38, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ByteMod()
    // CLAIM: Byte mod by a zero Byte, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 39, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_CharDiv()
    // CLAIM: Char div by a zero Char, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 40, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_OptDiv()
    // CLAIM: Option div by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 41, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DurSlash()
    // CLAIM: Duration / by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 42, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DurDiv()
    // CLAIM: Duration div by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 43, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DurMod()
    // CLAIM: Duration mod by a zero Integer, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 44, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DurDivDur()
    // CLAIM: Duration / by a zero Duration, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 45, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 46, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 47, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 48, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DecOverflow()
    // CLAIM: Decimal overflow (1e18 * 1e18 * 1e18), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 49, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 50, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ModifyMissing()
    // CLAIM: Modify of a missing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 51, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_InsertExisting()
    // CLAIM: Insert of an existing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 52, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('stmt|code', 'DB:RecordExists');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('ok|last|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_DeleteMissing()
    // CLAIM: Delete of a missing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 53, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_RenameMissing()
    // CLAIM: Rename of a missing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 54, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FindFirstEmpty()
    // CLAIM: FindFirst of an empty range, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 55, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_FindSetEmpty()
    // CLAIM: FindSet of an empty range, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 56, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_GetBySystemId()
    // CLAIM: GetBySystemId of a missing row, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 57, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_ValidateTrig()
    // CLAIM: Validate of a field whose OnValidate raises, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 58, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_CodeunitRun()
    // CLAIM: Codeunit.Run of a codeunit whose OnRun raises, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 59, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EvalDecimal()
    // CLAIM: Evaluate of a text into a Decimal, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 60, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EvalDate()
    // CLAIM: Evaluate of a text into a Date, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 61, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EvalBoolean()
    // CLAIM: Evaluate of a text into a Boolean, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 62, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_EvalOption()
    // CLAIM: Evaluate of a text into an Option, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 63, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_SubstringCount()
    // CLAIM: Substring with a count past the end, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 64, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TmpTestField()
    // CLAIM: TestField on a temporary record, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 65, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TmpFieldError()
    // CLAIM: FieldError on a temporary record, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 66, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_TmpGet()
    // CLAIM: Get of a missing row on a temporary record, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 67, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_GlobalIdRead()
    // CLAIM: Error that shows the Id of the first global record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 68, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Global2IdRead()
    // CLAIM: Error that shows the Id of a second global record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 69, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_LocalIdRead()
    // CLAIM: Error that shows the Id of a local record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 70, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_LocalTestField()
    // CLAIM: TestField on a local record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 71, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_GlobalMethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on the first global record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 72, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Global2MethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on a second global record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 73, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Global2TestField()
    // CLAIM: TestField on a second global record variable of the row table, never assigned, raised inside a procedure of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Plain", 74, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=1. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''1''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=1. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Scoped_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Rep Scoped", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntDiv()
    // CLAIM: Integer div by a zero Integer field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 1, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntMod()
    // CLAIM: Integer mod by a zero Integer field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 2, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DecSlash()
    // CLAIM: Decimal / by a zero Decimal field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 3, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DecDiv()
    // CLAIM: Decimal div by a zero Decimal field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 4, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntDivDecZero()
    // CLAIM: Integer div by a Decimal field holding zero, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 5, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 6, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 7, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DurSlash()
    // CLAIM: Duration / by a zero Duration field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 8, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DurDiv()
    // CLAIM: Duration div by a zero Duration field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 9, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DurMod()
    // CLAIM: Duration mod by a zero Duration field, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 10, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 11, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 12, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 13, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_DecOverflow()
    // CLAIM: Decimal overflow, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 14, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 15, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Arg_CodeLen()
    // CLAIM: a Code[20] value longer than the Code[3] parameter, evaluated as an argument of the column source call of a procedure of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Rep Args", 16, true);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;
}

codeunit 92666 "LT ColErrRaise Tab"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Mode: Integer; Args: Boolean; First: Boolean)
    var
        Row: Record "RCE Row";
    begin
        Row.DeleteAll();
        if First then
            Observer.Discard();
        Row.Init();
        Row.Id := 1;
        Row.Mode := Mode;
        Row.A := 7;
        Row.Dec := 5;
        Row.Big := 5;
        Row.Dur := 5000;
        Row.IMax := 2147483647;
        Row.IMin := -2147483647 - 1;
        Row.DMax := 100000000000000.0;
        Row.BMax := 9223372036854775807L;
        Row.ZI1 := 1;
        Row.ZI2 := 1;
        Row.ZD1 := 1;
        Row.ZD2 := 1;
        Row.ZD3 := 1;
        Row.ZB1 := 1;
        Row.ZB2 := 1;
        Row.ZU1 := 1;
        Row.ZU2 := 1;
        Row.ZU3 := 1;
        Row.IP := 0;
        Row.IN1 := 1;
        Row.IN2 := 1;
        Row.DM := 1;
        Row.BP := 0;
        Row.Cd := 'AB';
        if Args then
            case Mode of
                1:
                    Row.ZI1 := 0;
                2:
                    Row.ZI2 := 0;
                3:
                    Row.ZD1 := 0;
                4:
                    Row.ZD2 := 0;
                5:
                    Row.ZD3 := 0;
                6:
                    Row.ZB1 := 0;
                7:
                    Row.ZB2 := 0;
                8:
                    Row.ZU1 := 0;
                9:
                    Row.ZU2 := 0;
                10:
                    Row.ZU3 := 0;
                11:
                    Row.IP := 1;
                12:
                    Row.IN1 := -1;
                13:
                    Row.IN2 := -1;
                14:
                    Row.DM := 100000000000.0;
                15:
                    Row.BP := 1;
                16:
                    Row.Cd := 'ABCDEFGH';
            end;
        Row.Insert();
    end;

    local procedure Columns(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Line := Line.Trim();
            if Line.StartsWith('<Column ') and not Line.StartsWith('<Column name="Id"') then
                Result += '[' + Line + ']';
        end;
        exit(Result);
    end;

    local procedure StackFacts(Stack: Text): Text
    var
        Frame: Text;
        Own: Integer;
        Target: Boolean;
    begin
        foreach Frame in Stack.Split('\') do begin
            if Frame.Contains('"LT ColErrRaise Tab"') then
                Own += 1;
            if Frame.Contains('"RCE ') then
                Target := true;
        end;
        exit(StrSubstNo('own=%1 target=%2', Own, Target));
    end;

    [TryFunction]
    local procedure TrySaveAs(ReportId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    [TryFunction]
    local procedure TrySaveAsOk(ReportId: Integer; var Ok: Boolean; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "RCE Row";
    begin
        exit(Row.Count());
    end;

    local procedure Run(ReportId: Integer; Mode: Integer; Args: Boolean)
    var
        Result: Text;
        Ok: Boolean;
    begin
        Initialize(Mode, Args, true);
        ClearLastError();
        if TrySaveAs(ReportId, Result) then
            Observer.Observe('stmt|columns', Result)
        else begin
            Observer.Observe('stmt|stack', StackFacts(GetLastErrorCallStack()));
            Observer.ObserveError('stmt');
        end;
        Observer.Observe('stmt|rows', Format(RowCount()));
        Initialize(Mode, Args, false);
        ClearLastError();
        if TrySaveAsOk(ReportId, Ok, Result) then begin
            Observer.Observe('ok', Format(Ok));
            Observer.Observe('ok|columns', Result);
            Observer.ObserveError('ok|last');
        end else
            Observer.ObserveError('ok|try');
    end;

    [Test]
    procedure Tab_Control()
    // CLAIM: a column whose source is a call of a procedure of a table (a global Record variable of the report) and raises nothing writes its value (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the columns, the row count and the last error are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 0, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Args_Control()
    // CLAIM: all arguments of a call of a procedure of a table (a global Record variable of the report) that is the source of 16 columns evaluate without an error: the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 0, true);
        Observer.Expect('stmt|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrLocalText()
    // CLAIM: Error of a local Text variable, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 1, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrConcat()
    // CLAIM: Error of a concatenation, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 2, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrStrSubstNo()
    // CLAIM: Error of StrSubstNo, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 3, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrLiteralArgs()
    // CLAIM: Error of a literal with two substitution values, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 4, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrLabelGlobal()
    // CLAIM: Error of a global Label with a substitution value, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 5, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrGTextArgs()
    // CLAIM: Error of a global Text with a substitution value, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 7, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrGText20()
    // CLAIM: Error of a global Text[20], raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 8, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ErrGCodeArgs()
    // CLAIM: Error of a global Code with a substitution value, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 10, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeLabel()
    // CLAIM: FieldError(Field, <global Label>), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 11, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeGText()
    // CLAIM: FieldError(Field, <global Text>), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 12, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeGCode()
    // CLAIM: FieldError(Field, <global Code>), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 13, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeLocalText()
    // CLAIM: FieldError(Field, <local Text>), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 14, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_IntMod()
    // CLAIM: Integer mod by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 32, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DecSlash()
    // CLAIM: Decimal / by a zero Decimal, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 33, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DecDiv()
    // CLAIM: Decimal div by a zero Decimal, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 34, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_IntDivDecZero()
    // CLAIM: Integer div by a Decimal zero, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 35, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 36, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 37, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ByteDiv()
    // CLAIM: Byte div by a zero Byte, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 38, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ByteMod()
    // CLAIM: Byte mod by a zero Byte, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 39, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_CharDiv()
    // CLAIM: Char div by a zero Char, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 40, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_OptDiv()
    // CLAIM: Option div by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 41, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DurSlash()
    // CLAIM: Duration / by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 42, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DurDiv()
    // CLAIM: Duration div by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 43, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DurMod()
    // CLAIM: Duration mod by a zero Integer, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 44, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DurDivDur()
    // CLAIM: Duration / by a zero Duration, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 45, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 46, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 47, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 48, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DecOverflow()
    // CLAIM: Decimal overflow (1e18 * 1e18 * 1e18), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 49, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 50, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ModifyMissing()
    // CLAIM: Modify of a missing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 51, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_InsertExisting()
    // CLAIM: Insert of an existing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 52, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('stmt|code', 'DB:RecordExists');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('ok|last|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_DeleteMissing()
    // CLAIM: Delete of a missing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 53, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_RenameMissing()
    // CLAIM: Rename of a missing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 54, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FindFirstEmpty()
    // CLAIM: FindFirst of an empty range, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 55, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_FindSetEmpty()
    // CLAIM: FindSet of an empty range, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 56, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_GetBySystemId()
    // CLAIM: GetBySystemId of a missing row, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 57, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_ValidateTrig()
    // CLAIM: Validate of a field whose OnValidate raises, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 58, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_CodeunitRun()
    // CLAIM: Codeunit.Run of a codeunit whose OnRun raises, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 59, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EvalDecimal()
    // CLAIM: Evaluate of a text into a Decimal, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 60, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EvalDate()
    // CLAIM: Evaluate of a text into a Date, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 61, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EvalBoolean()
    // CLAIM: Evaluate of a text into a Boolean, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 62, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_EvalOption()
    // CLAIM: Evaluate of a text into an Option, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 63, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_SubstringCount()
    // CLAIM: Substring with a count past the end, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 64, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TmpTestField()
    // CLAIM: TestField on a temporary record, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 65, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TmpFieldError()
    // CLAIM: FieldError on a temporary record, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 66, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_TmpGet()
    // CLAIM: Get of a missing row on a temporary record, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 67, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_GlobalIdRead()
    // CLAIM: Error that shows the Id of the first global record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 68, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Global2IdRead()
    // CLAIM: Error that shows the Id of a second global record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 69, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_LocalIdRead()
    // CLAIM: Error that shows the Id of a local record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 70, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_LocalTestField()
    // CLAIM: TestField on a local record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 71, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_GlobalMethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on the first global record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 72, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Global2MethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on a second global record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 73, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Global2TestField()
    // CLAIM: TestField on a second global record variable of the row table, never assigned, raised inside a procedure of a table (a global Record variable of the report) that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Plain", 74, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Scoped_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a table (a global Record variable of the report) and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Tab Scoped", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntDiv()
    // CLAIM: Integer div by a zero Integer field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 1, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntMod()
    // CLAIM: Integer mod by a zero Integer field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 2, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DecSlash()
    // CLAIM: Decimal / by a zero Decimal field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 3, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DecDiv()
    // CLAIM: Decimal div by a zero Decimal field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 4, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntDivDecZero()
    // CLAIM: Integer div by a Decimal field holding zero, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 5, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 6, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 7, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DurSlash()
    // CLAIM: Duration / by a zero Duration field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 8, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DurDiv()
    // CLAIM: Duration div by a zero Duration field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 9, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DurMod()
    // CLAIM: Duration mod by a zero Duration field, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 10, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 11, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 12, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 13, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_DecOverflow()
    // CLAIM: Decimal overflow, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 14, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 15, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Tab_Arg_CodeLen()
    // CLAIM: a Code[20] value longer than the Code[3] parameter, evaluated as an argument of the column source call of a procedure of a table (a global Record variable of the report) (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Tab Args", 16, true);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;
}

codeunit 92667 "LT ColErrRaise Cu"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Mode: Integer; Args: Boolean; First: Boolean)
    var
        Row: Record "RCE Row";
    begin
        Row.DeleteAll();
        if First then
            Observer.Discard();
        Row.Init();
        Row.Id := 1;
        Row.Mode := Mode;
        Row.A := 7;
        Row.Dec := 5;
        Row.Big := 5;
        Row.Dur := 5000;
        Row.IMax := 2147483647;
        Row.IMin := -2147483647 - 1;
        Row.DMax := 100000000000000.0;
        Row.BMax := 9223372036854775807L;
        Row.ZI1 := 1;
        Row.ZI2 := 1;
        Row.ZD1 := 1;
        Row.ZD2 := 1;
        Row.ZD3 := 1;
        Row.ZB1 := 1;
        Row.ZB2 := 1;
        Row.ZU1 := 1;
        Row.ZU2 := 1;
        Row.ZU3 := 1;
        Row.IP := 0;
        Row.IN1 := 1;
        Row.IN2 := 1;
        Row.DM := 1;
        Row.BP := 0;
        Row.Cd := 'AB';
        if Args then
            case Mode of
                1:
                    Row.ZI1 := 0;
                2:
                    Row.ZI2 := 0;
                3:
                    Row.ZD1 := 0;
                4:
                    Row.ZD2 := 0;
                5:
                    Row.ZD3 := 0;
                6:
                    Row.ZB1 := 0;
                7:
                    Row.ZB2 := 0;
                8:
                    Row.ZU1 := 0;
                9:
                    Row.ZU2 := 0;
                10:
                    Row.ZU3 := 0;
                11:
                    Row.IP := 1;
                12:
                    Row.IN1 := -1;
                13:
                    Row.IN2 := -1;
                14:
                    Row.DM := 100000000000.0;
                15:
                    Row.BP := 1;
                16:
                    Row.Cd := 'ABCDEFGH';
            end;
        Row.Insert();
    end;

    local procedure Columns(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Line := Line.Trim();
            if Line.StartsWith('<Column ') and not Line.StartsWith('<Column name="Id"') then
                Result += '[' + Line + ']';
        end;
        exit(Result);
    end;

    local procedure StackFacts(Stack: Text): Text
    var
        Frame: Text;
        Own: Integer;
        Target: Boolean;
    begin
        foreach Frame in Stack.Split('\') do begin
            if Frame.Contains('"LT ColErrRaise Cu"') then
                Own += 1;
            if Frame.Contains('"RCE ') then
                Target := true;
        end;
        exit(StrSubstNo('own=%1 target=%2', Own, Target));
    end;

    [TryFunction]
    local procedure TrySaveAs(ReportId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    [TryFunction]
    local procedure TrySaveAsOk(ReportId: Integer; var Ok: Boolean; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Ok := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        Result := Columns(TempBlob);
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "RCE Row";
    begin
        exit(Row.Count());
    end;

    local procedure Run(ReportId: Integer; Mode: Integer; Args: Boolean)
    var
        Result: Text;
        Ok: Boolean;
    begin
        Initialize(Mode, Args, true);
        ClearLastError();
        if TrySaveAs(ReportId, Result) then
            Observer.Observe('stmt|columns', Result)
        else begin
            Observer.Observe('stmt|stack', StackFacts(GetLastErrorCallStack()));
            Observer.ObserveError('stmt');
        end;
        Observer.Observe('stmt|rows', Format(RowCount()));
        Initialize(Mode, Args, false);
        ClearLastError();
        if TrySaveAsOk(ReportId, Ok, Result) then begin
            Observer.Observe('ok', Format(Ok));
            Observer.Observe('ok|columns', Result);
            Observer.ObserveError('ok|last');
        end else
            Observer.ObserveError('ok|try');
    end;

    [Test]
    procedure Cu_Control()
    // CLAIM: a column whose source is a call of a procedure of a codeunit variable of the report and raises nothing writes its value (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the columns, the row count and the last error are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 0, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Args_Control()
    // CLAIM: all arguments of a call of a procedure of a codeunit variable of the report that is the source of 16 columns evaluate without an error: the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 0, true);
        Observer.Expect('stmt|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="IntDiv">I7</Column>][<Column name="IntMod">I0</Column>][<Column name="DecSlash">D5</Column>][<Column name="DecDiv">I5</Column>][<Column name="IntDivDecZero">I7</Column>][<Column name="BigDiv">B5</Column>][<Column name="BigMod">B0</Column>][<Column name="DurSlash">U5 seconds</Column>][<Column name="DurDiv">I5000</Column>][<Column name="DurMod">I0</Column>][<Column name="IntOverflow">I2147483647</Column>][<Column name="IntMinDiv">I-2147483648</Column>][<Column name="IntMinMod">I0</Column>][<Column name="DecOverflow">D100,000,000,000,000</Column>][<Column name="BigOverflow">B9223372036854775807</Column>][<Column name="CodeLen">CAB</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrLocalText()
    // CLAIM: Error of a local Text variable, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 1, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrConcat()
    // CLAIM: Error of a concatenation, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 2, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Concat 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrStrSubstNo()
    // CLAIM: Error of StrSubstNo, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 3, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Subst 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrLiteralArgs()
    // CLAIM: Error of a literal with two substitution values, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 4, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Literal 1 and x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrLabelGlobal()
    // CLAIM: Error of a global Label with a substitution value, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 5, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global label 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrGTextArgs()
    // CLAIM: Error of a global Text with a substitution value, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 7, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrGText20()
    // CLAIM: Error of a global Text[20], raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 8, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text twenty');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ErrGCodeArgs()
    // CLAIM: Error of a global Code with a substitution value, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 10, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: CODE 1');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeLabel()
    // CLAIM: FieldError(Field, <global Label>), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 11, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set from a label in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeGText()
    // CLAIM: FieldError(Field, <global Text>), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 12, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set globally in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeGCode()
    // CLAIM: FieldError(Field, <global Code>), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 13, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id MUSTBESET in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeLocalText()
    // CLAIM: FieldError(Field, <local Text>), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 14, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set locally in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IntMod()
    // CLAIM: Integer mod by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 32, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DecSlash()
    // CLAIM: Decimal / by a zero Decimal, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 33, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DecDiv()
    // CLAIM: Decimal div by a zero Decimal, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 34, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IntDivDecZero()
    // CLAIM: Integer div by a Decimal zero, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 35, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 36, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 37, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ByteDiv()
    // CLAIM: Byte div by a zero Byte, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 38, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ByteMod()
    // CLAIM: Byte mod by a zero Byte, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 39, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_CharDiv()
    // CLAIM: Char div by a zero Char, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 40, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_OptDiv()
    // CLAIM: Option div by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 41, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DurSlash()
    // CLAIM: Duration / by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 42, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DurDiv()
    // CLAIM: Duration div by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 43, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DurMod()
    // CLAIM: Duration mod by a zero Integer, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 44, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DurDivDur()
    // CLAIM: Duration / by a zero Duration, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 45, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 46, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 47, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 48, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DecOverflow()
    // CLAIM: Decimal overflow (1e18 * 1e18 * 1e18), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 49, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 50, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ModifyMissing()
    // CLAIM: Modify of a missing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 51, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_InsertExisting()
    // CLAIM: Insert of an existing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 52, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('stmt|code', 'DB:RecordExists');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The record in table RCE Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('ok|last|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_DeleteMissing()
    // CLAIM: Delete of a missing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 53, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_RenameMissing()
    // CLAIM: Rename of a missing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 54, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FindFirstEmpty()
    // CLAIM: FindFirst of an empty range, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 55, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_FindSetEmpty()
    // CLAIM: FindSet of an empty range, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 56, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: There is no RCE Row within the filter.\\Filters: Id: 999');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_GetBySystemId()
    // CLAIM: GetBySystemId of a missing row, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 57, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: {x}');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_ValidateTrig()
    // CLAIM: Validate of a field whose OnValidate raises, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 58, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Validate trigger failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_CodeunitRun()
    // CLAIM: Codeunit.Run of a codeunit whose OnRun raises, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 59, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Run failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EvalDecimal()
    // CLAIM: Evaluate of a text into a Decimal, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 60, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EvalDate()
    // CLAIM: Evaluate of a text into a Date, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 61, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The format of the Date ''x'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EvalBoolean()
    // CLAIM: Evaluate of a text into a Boolean, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 62, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The value "x" can''t be evaluated into type Boolean.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_EvalOption()
    // CLAIM: Evaluate of a text into an Option, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 63, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ''zzz'' is not an option. The existing options are: A,B');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_SubstringCount()
    // CLAIM: Substring with a count past the end, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 64, false);
        Observer.Expect('stmt|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('ok|columns', '[<Column name="Val">Value 1</Column>]');
        Observer.Expect('ok|last|text', '');
        Observer.Expect('ok|last|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TmpTestField()
    // CLAIM: TestField on a temporary record, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 65, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TmpFieldError()
    // CLAIM: FieldError on a temporary record, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 66, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be set in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_TmpGet()
    // CLAIM: Get of a missing row on a temporary record, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 67, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_GlobalIdRead()
    // CLAIM: Error that shows the Id of the first global record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 68, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Global2IdRead()
    // CLAIM: Error that shows the Id of a second global record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 69, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Second global Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_LocalIdRead()
    // CLAIM: Error that shows the Id of a local record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 70, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Local Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_LocalTestField()
    // CLAIM: TestField on a local record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 71, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_GlobalMethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on the first global record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 72, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Global2MethodIdRead()
    // CLAIM: Call of a table procedure that shows its Rec.Id, on a second global record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 73, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Method Id 0');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Global2TestField()
    // CLAIM: TestField on a second global record variable of the row table, never assigned, raised inside a procedure of a codeunit variable of the report that is a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Plain", 74, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_ErrGText()
    // CLAIM: Error of a global Text, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 6, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Global text failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_ErrGCode()
    // CLAIM: Error of a global Code, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 9, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: GLOBALCODE');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_TfInfo()
    // CLAIM: TestField(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 15, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_TfInfoColl()
    // CLAIM: TestField(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 16, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_TfValInfo()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 17, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must be equal to ''5''  in RCE Row: Id=0. Current value is ''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_TfValInfoColl()
    // CLAIM: TestField(Field, Value, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 18, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_FeInfo()
    // CLAIM: FieldError(Field, ErrorInfo) with a not collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 19, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_FeInfoColl()
    // CLAIM: FieldError(Field, ErrorInfo) with a collectible ErrorInfo with a Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 20, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id Info message in RCE Row Id=''0''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiMsg()
    // CLAIM: Error(ErrorInfo) with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 21, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiColl()
    // CLAIM: Error(ErrorInfo) with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 22, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Info message');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiCollTwo()
    // CLAIM: two collectible Error(ErrorInfo) with a Message, one after the other, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 23, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Multiple errors occurred during the operation the first of which is: Info message. All errors can be found under ''Detailed Information''.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiCollEmpty()
    // CLAIM: Error(ErrorInfo) collectible with no Message, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 24, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: ');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiCollThenPlain()
    // CLAIM: a collectible Error(ErrorInfo) with a Message, then a plain Error, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 25, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain after collected');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiInternal()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, not collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 26, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiInternalColl()
    // CLAIM: Error(ErrorInfo) of ErrorType Internal with a Message, collectible, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 27, false);
        Observer.Expect('stmt|stack', 'own=3 target=Yes');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: An error has occurred. If the error persists, please contact your system administrator.\Correlation ID: x');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_EiPlain()
    // CLAIM: a plain Error with a literal, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 28, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Plain failure');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_TfPlain()
    // CLAIM: TestField(Field), raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 29, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Report Id must have a value in RCE Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_GetMissing()
    // CLAIM: Get of a missing row, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 30, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: The RCE Row does not exist. Identification fields and values: Id=''999''');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Scoped_DivZero()
    // CLAIM: Integer div by a zero Integer, raised inside a procedure with ErrorBehavior(Collect) that is a procedure of a codeunit variable of the report and a column's source call (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the row count are the observed ones.
    begin
        Run(Report::"RCE Cu Scoped", 31, false);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''Val'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntDiv()
    // CLAIM: Integer div by a zero Integer field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 1, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntMod()
    // CLAIM: Integer mod by a zero Integer field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 2, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DecSlash()
    // CLAIM: Decimal / by a zero Decimal field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 3, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DecDiv()
    // CLAIM: Decimal div by a zero Decimal field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 4, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntDivDecZero()
    // CLAIM: Integer div by a Decimal field holding zero, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 5, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntDivDecZero'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_BigDiv()
    // CLAIM: BigInteger div by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 6, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_BigMod()
    // CLAIM: BigInteger mod by a zero BigInteger field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 7, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DurSlash()
    // CLAIM: Duration / by a zero Duration field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 8, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurSlash'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DurDiv()
    // CLAIM: Duration div by a zero Duration field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 9, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DurMod()
    // CLAIM: Duration mod by a zero Duration field, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 10, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DurMod'' is not valid. The following error occurred: Attempted to divide by zero.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Attempted to divide by zero.');
        Observer.Expect('stmt|code', 'AL:DivideByZero');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Attempted to divide by zero.');
        Observer.Expect('ok|try|code', 'AL:DivideByZero');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntOverflow()
    // CLAIM: Integer overflow (MaxInt + 1), evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 11, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntMinDiv()
    // CLAIM: Integer overflow (MinInt div -1), evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 12, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinDiv'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_IntMinMod()
    // CLAIM: Integer overflow (MinInt mod -1), evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 13, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''IntMinMod'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_DecOverflow()
    // CLAIM: Decimal overflow, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 14, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''DecOverflow'' is not valid. The following error occurred: Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Value was either too large or too small for a Decimal.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_BigOverflow()
    // CLAIM: BigInteger overflow (MaxBigInt + 1), evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 15, true);
#if BC28PLUS
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''BigOverflow'' is not valid. The following error occurred: Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
#else
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('stmt|code', 'AL:Overflow');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok|try|text', 'Arithmetic operation resulted in an overflow.');
        Observer.Expect('ok|try|code', 'AL:Overflow');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Cu_Arg_CodeLen()
    // CLAIM: a Code[20] value longer than the Code[3] parameter, evaluated as an argument of the column source call of a procedure of a codeunit variable of the report (Report.SaveAs as Xml in a TryFunction, as a statement and as Ok :=): the error text, the error code, the call stack facts and the columns are the observed ones.
    begin
        Run(Report::"RCE Cu Args", 16, true);
        Observer.Expect('stmt|stack', 'own=3 target=No');
        Observer.Expect('stmt|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('stmt|code', 'ReportSourceExpression');
        Observer.Expect('stmt|rows', '1');
        Observer.Expect('ok', 'No');
        Observer.Expect('ok|columns', '');
        Observer.Expect('ok|last|text', 'The SourceExpr for report control ''CodeLen'' is not valid. The following error occurred: The length of the string is 8, but it must be less than or equal to 3 characters. Value: ABCDEFGH');
        Observer.Expect('ok|last|code', 'ReportSourceExpression');
        Observer.Verify();
    end;
}
