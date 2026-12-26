// al-runner issue 6924: the xRec that a procedure or a Validate reads in an insert or delete trigger, for each way the
// Insert or Delete can be called. Each test records xRec.Serial at the reader.
// singleinstance-shared-on-purpose: four test codeunits use LT XIDC Mode, and every test sets all of its variables (Start, SetEarly) first.
// The Try_* and TryAll_* cells do not use the result of the [TryFunction] procedure, so AL runs it as an ordinary call:
// they measure no try scope. The cells with a used result are in al-language-trywrite-allowed (XRecTryScope*).
// Values measured on BC 28.5 only.
codeunit 89564 "LT XIDC Mode"
{
    SingleInstance = true;
    var Where: Text; Reader: Text; Log: Text; Touched: Boolean; EarlyDo: Text;
    procedure Start(T: Text; R: Text; Touch: Boolean) begin Where := T; Reader := R; Touched := Touch; Log := ''; end;
    procedure At(T: Text): Boolean begin exit(Where = T); end;
    procedure How(): Text begin exit(Reader); end;
    procedure SetEarly(F: Text) begin EarlyDo := F; end;
    procedure Early(): Text begin exit(EarlyDo); end;
    procedure Touch(): Boolean begin exit(Touched); end;
    procedure Note(V: Integer) begin Log += Format(V) + ';'; end;
    procedure Take(): Text begin exit(Log); end;
}
table 89565 "LT XIDC Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Mirror; Integer) { trigger OnValidate() var Mode: Codeunit "LT XIDC Mode"; begin Mode.Note(xRec.Serial); end; }
        field(4; Twice; Integer) { trigger OnValidate() begin Rec.Serial += 1000; Rec.Validate(Mirror, 5); end; }
        field(5; Call; Integer) { trigger OnValidate() begin Rec.Serial += 1000; Rec.Proc(); end; }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Proc() var Mode: Codeunit "LT XIDC Mode"; begin Mode.Note(xRec.Serial); end;
    procedure ProcValidate() begin Rec.Validate(Mirror, 5); end;
    procedure OwnValidate() begin Rec.Validate(Mirror, 5); end;
    procedure OwnProc() begin Rec.Proc(); end;
    trigger OnInsert()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnDelete()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
}
tableextension 89566 "LT XIDC Row Ext" extends "LT XIDC Row"
{
    trigger OnBeforeInsert()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnInsert()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnAfterInsert()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnBeforeDelete()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnDelete()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
    trigger OnAfterDelete()
    var Mode: Codeunit "LT XIDC Mode"; Via: Codeunit "LT XIDC Via";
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
    end;
}
codeunit 89567 "LT XIDC Via"
{
    procedure Proc(var R: Record "LT XIDC Row") begin R.Proc(); end;
    procedure Validate(var R: Record "LT XIDC Row") begin R.Validate(Mirror, 5); end;
}
table 89568 "LT XIDC Host"
{
    fields { field(1; Id; Integer) { } }
    trigger OnInsert() var Row: Record "LT XIDC Row"; begin Row.Id := 1; Row.Serial := 42; Row.Insert(true); end;
    trigger OnDelete() var Row: Record "LT XIDC Row"; begin Row.Get(1); Row.Delete(true); end;
}
page 89569 "LT XIDC Card"
{
    PageType = Card; SourceTable = "LT XIDC Row"; DelayedInsert = true;
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Serial; Rec.Serial) { ApplicationArea = All; } } }
}
codeunit 89570 "LT XIDC Do"
{
    [TryFunction] procedure TryInsert(var R: Record "LT XIDC Row") begin R.Insert(true); end;
    [TryFunction] procedure TryDelete(var R: Record "LT XIDC Row") begin R.Delete(true); end;
    [TryFunction] procedure TryDeleteAll(var R: Record "LT XIDC Row") begin R.DeleteAll(true); end;
    [NonDebuggable] procedure Quiet(var R: Record "LT XIDC Row"; Insert: Boolean) begin if Insert then R.Insert(true) else R.Delete(true); end;
    [IntegrationEvent(false, false)] procedure OnDo(var R: Record "LT XIDC Row"; Insert: Boolean) begin end;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XIDC Do", OnDo, '', false, false)] local procedure DoIt(var R: Record "LT XIDC Row"; Insert: Boolean) begin if Insert then R.Insert(true) else R.Delete(true); end;
    procedure Go(Fact: Text; Insert: Boolean)
    var Row: Record "LT XIDC Row"; Temp: Record "LT XIDC Row" temporary; Host: Record "LT XIDC Host"; Ref: RecordRef; Card: TestPage "LT XIDC Card"; Other: Record "LT XIDC Row";
    begin
        Row.Id := 1; Row.Serial := 42;
        if not Insert then begin Row.Insert(); Row.Get(1); end;
        case Fact of
            'Load': Row.SetLoadFields(Serial);
            'Mark': Row.Mark(true);
            'Group': begin Row.FilterGroup(2); Row.SetRange(Serial, 1, 99); Row.FilterGroup(0); end;
            'Key': Row.SetCurrentKey(Serial);
            'Assign': begin Other := Row; Clear(Row); Row := Other; end;
            'Transfer': begin Other := Row; Clear(Row); Row.TransferFields(Other); end;
            'SetTab': begin Ref.GetTable(Row); Clear(Row); Ref.SetTable(Row); end;
            'Copy': begin Other := Row; Clear(Row); Row.Copy(Other); end;
            'Comp': Row.ChangeCompany(CompanyName());
            'Desc': Row.Ascending(false);
            'Only': begin Row.Mark(true); Row.MarkedOnly(true); end;
        end;
        case Fact of
            'Try': if Insert then TryInsert(Row) else TryDelete(Row);
            'TryAll': TryDeleteAll(Row);
            'Ref': begin Ref.GetTable(Row); if Insert then Ref.Insert(true) else Ref.Delete(true); end;
            'Page': begin Card.OpenNew(); Card.Id.SetValue(1); Card.Serial.SetValue(42); Card.Close(); end;
            'Host': begin Host.Id := 1; if Insert then Host.Insert(true) else begin Host.Insert(); Host.Delete(true); end; end;
            'Temp': begin Temp := Row; if Insert then Temp.Insert(true) else begin Temp.Insert(); Temp.Delete(true); end; end;
            'Event': OnDo(Row, Insert);
            'Attr': Quiet(Row, Insert);
            'All': Row.DeleteAll(true);
            'RefAll': begin Ref.GetTable(Row); Ref.DeleteAll(true); end;
            else if Insert then Row.Insert(true) else Row.Delete(true);
        end;
    end;
}
