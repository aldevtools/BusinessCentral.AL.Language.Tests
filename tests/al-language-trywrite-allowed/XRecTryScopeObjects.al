// al-runner issue 6924: the xRec that a procedure reads in an insert or delete trigger, or in a table procedure, inside a
// TryFunction whose result is used (`if TryIt() then`, `Ok := TryIt()`), next to the same operation without one. In this app
// because the triggers write inside the try scope (DisableWriteInsideTryFunctions=false).
// Values measured on BC 28.5 only.
// singleinstance-shared-on-purpose: five test codeunits use LT XTS Mode, and every test sets all of its variables (SetEarly, Start, SetFail) first.
codeunit 81705 "LT XTS Mode"
{
    SingleInstance = true;
    var Where: Text; Reader: Text; Log: Text; Touched: Boolean; Failing: Boolean; EarlyDo: Text;
    procedure Start(T: Text; R: Text; Touch: Boolean) begin Where := T; Reader := R; Touched := Touch; Log := ''; end;
    procedure At(T: Text): Boolean begin exit(Where = T); end;
    procedure How(): Text begin exit(Reader); end;
    procedure SetEarly(F: Text) begin EarlyDo := F; end;
    procedure Early(): Text begin exit(EarlyDo); end;
    procedure Touch(): Boolean begin exit(Touched); end;
    procedure SetFail(F: Boolean) begin Failing := F; end;
    procedure Fail(): Boolean begin exit(Failing); end;
    procedure Note(V: Integer) begin Log += Format(V) + ';'; end;
    procedure Take(): Text begin exit(Log); end;
}
table 81705 "LT XTS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Mirror; Integer) { trigger OnValidate() var Mode: Codeunit "LT XTS Mode"; begin Mode.Note(xRec.Serial); end; }
        field(4; Twice; Integer) { trigger OnValidate() begin Rec.Serial += 1000; Rec.Validate(Mirror, 5); end; }
        field(5; Call; Integer) { trigger OnValidate() begin Rec.Serial += 1000; Rec.Proc(); end; }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Proc() var Mode: Codeunit "LT XTS Mode"; begin Mode.Note(xRec.Serial); end;
    procedure ProcValidate() begin Rec.Validate(Mirror, 5); end;
    procedure OwnValidate() begin Rec.Validate(Mirror, 5); end;
    procedure OwnProc() begin Rec.Proc(); end;
    [TryFunction] procedure TryOwnRead() var Mode: Codeunit "LT XTS Mode"; begin Mode.Note(xRec.Serial); if Mode.Fail() then Error('boom'); end;
    trigger OnInsert()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('OI') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnDelete()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('OD') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
}
tableextension 81705 "LT XTS Row Ext" extends "LT XTS Row"
{
    trigger OnBeforeInsert()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if Mode.Touch() then if Rec.IsEmpty() then; if Mode.Early() = 'View' then Rec.SetRange(Serial, 1, 999); if Mode.Early() = 'XSet' then xRec.Serial := 77;
        if not Mode.At('BI') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnInsert()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('EI') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnAfterInsert()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('AI') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnBeforeDelete()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if Mode.Touch() then if Rec.IsEmpty() then; if Mode.Early() = 'View' then Rec.SetRange(Serial, 1, 999); if Mode.Early() = 'XSet' then xRec.Serial := 77;
        if not Mode.At('BD') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnDelete()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('ED') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
    trigger OnAfterDelete()
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        if not Mode.At('AD') then exit;
        Rec.Serial += 100;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'PV': Rec.ProcValidate();
            'UV': OwnValidate();
            'UP': OwnProc();
            'CP': Via.Proc(Rec);
            'CV': Via.Validate(Rec);
            'VV': Rec.Validate(Twice, 5);
            'VP': Rec.Validate(Call, 5);
        end;
        if Mode.Fail() then Error('boom');
    end;
}
codeunit 81706 "LT XTS Via"
{
    procedure Proc(var R: Record "LT XTS Row") begin R.Proc(); end;
    procedure Validate(var R: Record "LT XTS Row") begin R.Validate(Mirror, 5); end;
}
codeunit 81707 "LT XTS Do"
{
    [TryFunction] procedure TryInsert(var R: Record "LT XTS Row") begin R.Insert(true); end;
    [TryFunction] procedure TryDelete(var R: Record "LT XTS Row") begin R.Delete(true); end;
    [TryFunction] procedure TryDeleteAll(var R: Record "LT XTS Row") begin R.DeleteAll(true); end;
    procedure PlainRead(var R: Record "LT XTS Row"; How: Text)
    var Mode: Codeunit "LT XTS Mode"; Via: Codeunit "LT XTS Via";
    begin
        case How of
            'V': R.Validate(Mirror, 5);
            'P': R.Proc();
            'PV': R.ProcValidate();
            'UV': R.OwnValidate();
            'UP': R.OwnProc();
            'CP': Via.Proc(R);
            'CV': Via.Validate(R);
            'VV': R.Validate(Twice, 5);
            'VP': R.Validate(Call, 5);
            'TF': if R.TryOwnRead() then;
        end;
        if (How <> 'TF') and Mode.Fail() then Error('boom');
    end;
    [TryFunction] procedure TryRead(var R: Record "LT XTS Row"; How: Text) begin PlainRead(R, How); end;

    procedure Op(Kind: Text; Form: Text; var Row: Record "LT XTS Row"; How: Text): Text
    var Ok: Boolean;
    begin
        case Form of
            'Plain': begin
                case Kind of
                    'I': Row.Insert(true);
                    'D': Row.Delete(true);
                    'A': Row.DeleteAll(true);
                    'R': PlainRead(Row, How);
                end;
                exit('done');
            end;
            'If': begin
                case Kind of
                    'I': if TryInsert(Row) then exit('true') else exit('false');
                    'D': if TryDelete(Row) then exit('true') else exit('false');
                    'A': if TryDeleteAll(Row) then exit('true') else exit('false');
                    'R': if TryRead(Row, How) then exit('true') else exit('false');
                end;
            end;
            'Ok': begin
                case Kind of
                    'I': Ok := TryInsert(Row);
                    'D': Ok := TryDelete(Row);
                    'A': Ok := TryDeleteAll(Row);
                    'R': Ok := TryRead(Row, How);
                end;
                exit(Format(Ok, 0, 9));
            end;
        end;
    end;

    procedure Prepare(Kind: Text; State: Text; var Row: Record "LT XTS Row"; Id: Integer)
    begin
        Row.Id := Id; Row.Serial := 42;
        if (Kind = 'D') or (Kind = 'A') or (State = 'Loaded') then begin Row.Insert(); Row.Get(Id); end;
        if State = 'Loaded' then Row.Serial += 100;
    end;
}
