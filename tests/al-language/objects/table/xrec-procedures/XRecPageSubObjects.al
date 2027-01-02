// al-runner issue 6924: the xRec that a procedure or a Validate reads when the insert, delete or modify comes from a page,
// an XmlPort, a report or an AL statement, in the events before and after it and in the table's trigger.
// Values measured on BC 28.5 only.
codeunit 89590 "LT XPS Mode"
{
    SingleInstance = true;
    var Where: Text; How: Text; Log: Text;
    procedure Start(T: Text; R: Text) begin Where := T; How := R; Log := ''; end;
    procedure Stop() begin Where := ''; end;
    procedure At(T: Text): Boolean begin exit(Where = T); end;
    procedure Reader(): Text begin exit(How); end;
    procedure Note(V: Integer) begin Log += Format(V) + ';'; end;
    procedure Take(): Text begin exit(Log); end;
}
table 89591 "LT XPS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Mirror; Integer) { trigger OnValidate() var Mode: Codeunit "LT XPS Mode"; begin Mode.Note(xRec.Serial); end; }
        field(4; Other; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Proc() var Mode: Codeunit "LT XPS Mode"; begin Mode.Note(xRec.Serial); end;
    trigger OnInsert() var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via"; begin if not Mode.At('TI') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    trigger OnDelete() var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via"; begin if not Mode.At('TD') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    trigger OnModify() var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via"; begin if not Mode.At('TM') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
}
codeunit 89592 "LT XPS Via"
{
    TableNo = "LT XPS Row";
    trigger OnRun() begin Rec.Proc(); end;
    procedure Proc(var R: Record "LT XPS Row") begin R.Proc(); end;
    procedure Validate(var R: Record "LT XPS Row") begin R.Validate(Mirror, 5); end;
    procedure RunProc(var R: Record "LT XPS Row") begin Codeunit.Run(Codeunit::"LT XPS Via", R); end;
}
codeunit 89593 "LT XPS Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnBeforeInsertEvent, '', false, false)]
    local procedure BeforeInsert(var Rec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('BI') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnAfterInsertEvent, '', false, false)]
    local procedure AfterInsert(var Rec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('AI') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnBeforeDeleteEvent, '', false, false)]
    local procedure BeforeDelete(var Rec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('BD') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnAfterDeleteEvent, '', false, false)]
    local procedure AfterDelete(var Rec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('AD') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); end; end;
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnBeforeModifyEvent, '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT XPS Row"; var xRec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('BM') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); 'X': Mode.Note(xRec.Serial); end; end;
    [EventSubscriber(ObjectType::Table, Database::"LT XPS Row", OnAfterModifyEvent, '', false, false)]
    local procedure AfterModify(var Rec: Record "LT XPS Row"; var xRec: Record "LT XPS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XPS Mode"; Via: Codeunit "LT XPS Via";
    begin if not Mode.At('AM') then exit; Rec.Serial += 100; case Mode.Reader() of 'P': Rec.Proc(); 'CP': Via.Proc(Rec); 'V': Rec.Validate(Mirror, 5); 'CV': Via.Validate(Rec); 'RP': Via.RunProc(Rec); 'X': Mode.Note(xRec.Serial); end; end;
}
page 89594 "LT XPS Card"
{
    PageType = Card; SourceTable = "LT XPS Row"; DelayedInsert = true;
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Serial; Rec.Serial) { ApplicationArea = All; } field(Other; Rec.Other) { ApplicationArea = All; } } }
    actions { area(Processing) { action(Remove) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }
}
page 89595 "LT XPS Early"
{
    PageType = Card; SourceTable = "LT XPS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } field(Serial; Rec.Serial) { ApplicationArea = All; } field(Other; Rec.Other) { ApplicationArea = All; } } }
}
xmlport 89596 "LT XPS Port"
{
    Direction = Import; Format = Xml;
    schema { textelement(Root) { tableelement(Row; "LT XPS Row") { fieldelement(Id; Row.Id) { } fieldelement(Serial; Row.Serial) { } } } }
}
report 89597 "LT XPS Report"
{
    ProcessingOnly = true; UseRequestPage = false;
    dataset { dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); trigger OnAfterGetRecord() var R: Record "LT XPS Row"; begin R.Id := 1; R.Serial := 42; R.Insert(true); end; } }
}
codeunit 89598 "LT XPS Do"
{
    procedure Go(Fact: Text; Op: Text)
    var Row: Record "LT XPS Row"; Src: Record "LT XPS Row"; Card: TestPage "LT XPS Card"; Early: TestPage "LT XPS Early"; Mode: Codeunit "LT XPS Mode";
        Blob: Codeunit "LT XPS Blob"; OutS: OutStream; InS: InStream; Rep: Report "LT XPS Report";
    begin
        case Fact of
            'Page': begin if Op = 'I' then begin Card.OpenNew(); Card.Id.SetValue(1); Card.Serial.SetValue(42); end
                    else begin Card.OpenEdit(); Card.GoToKey(1); if Op = 'M' then Card.Other.SetValue(9) else begin Card.Remove.Invoke(); exit; end; end; Card.Close(); exit; end;
            'Early': begin Early.OpenNew(); Early.Id.SetValue(1); Early.Serial.SetValue(42); Early.Close(); exit; end;
            'Port': begin Blob.CreateOutStream(OutS); OutS.WriteText('<Root><Row><Id>1</Id><Serial>42</Serial></Row></Root>'); Blob.CreateInStream(InS);
                    Xmlport.Import(Xmlport::"LT XPS Port", InS); exit; end;
            'Report': begin Rep.Run(); exit; end;
        end;
        case Fact of
            'Load': Row.SetLoadFields(Serial);
            'Comp': Row.ChangeCompany(CompanyName());
        end;
        if Op = 'I' then begin Row.Id := 1; Row.Serial := 42; end else Row.Get(1);
        case Fact of
            'CopyIn': begin Src := Row; Row.Copy(Src); end;
            'Assign': begin Src := Row; Row := Src; end;
            'Trans': begin Src := Row; Row.TransferFields(Src); end;
            'Temp': ;
        end;
        case Op of 'I': Row.Insert(true); 'D': Row.Delete(true); 'M': begin Row.Other := 9; Row.Modify(true); end; end;
    end;
}
table 89599 "LT XPS Blob Row"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } field(2; Data; Blob) { } }
}
codeunit 89599 "LT XPS Blob"
{
    var Row: Record "LT XPS Blob Row";
    procedure CreateOutStream(var S: OutStream) begin Row.Data.CreateOutStream(S); end;
    procedure CreateInStream(var S: InStream) begin Row.Data.CreateInStream(S); end;
}
