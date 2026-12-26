// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-loadfields-method
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the record is handed by value to a codeunit, an interface, a page and two subscribers)
// Fixtures used: none; table, table extension and page 79070, codeunits 79070 to 79075
// What this measures: a record is handed by value and the callee fetches the row again. Each act runs for a caller that loaded every
// field, one with a SetLoadFields request and no fetch yet, and one that fetched with that request. The answer is the same every time.
// Again*, ChangedAgain: another variable changes the row before LoadFields and once more after it. The callee's copy holds every
// field, so no field is fetched later and no error says that the row has changed in the database.
// Delete_*: xRec of Delete(true) in OnBeforeDelete (b) and OnAfterDelete (a) of a table extension and in OnDelete (t): the values, a value written there and
// the loaded fields.

table 79070 "BVLA Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnDelete()
    var
        Log: Codeunit "BVLA Log";
    begin
        Log.AddXRec('t', xRec);
    end;
}

tableextension 79070 "BVLA Row Ext" extends "BVLA Row"
{
    trigger OnBeforeDelete()
    var
        Log: Codeunit "BVLA Log";
    begin
        Log.AddXRec('b', xRec);
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "BVLA Log";
    begin
        Log.AddXRec('a', xRec);
    end;
}

codeunit 79070 "BVLA Log"
{
    SingleInstance = true;

    var
        Act: Text;
        Answer: Text;
        Mode: Text;
        Trail: Text;
        UsedBy: Integer;
        Turn: Integer;

    procedure Start(NewAct: Text; NewMode: Text; NewUsedBy: Integer)
    begin
        Act := NewAct;
        Mode := NewMode;
        UsedBy := NewUsedBy;
        Turn := 0;
        Trail := '';
        Answer := '';
    end;

    procedure SetAnswer(NewAnswer: Text)
    begin
        Answer := NewAnswer;
    end;

    procedure Result(): Text
    begin
        exit(Answer);
    end;

    /// The subscriber with the number UsedBy uses its copy. One before it reads a field of the record the event was raised with.
    procedure Subscriber(var Given: Record "BVLA Row"; var Got: Record "BVLA Row")
    begin
        Turn += 1;
        if Turn = UsedBy then
            Use(Got)
        else
            if Turn < UsedBy then
                if Given.Qty = 0 then;
    end;

    procedure Use(var Got: Record "BVLA Row")
    var
        Again: Codeunit "BVLA Again";
#if BC29PLUS
        Dirty: Codeunit "BVLA Dirty";
#endif
    begin
        case Mode of
            '':
                Again.Use(Act, Got);
#if BC29PLUS
            'Dirty':
                Dirty.Use(Act, Got);
#endif
            else
                Again.Remove(Act, Got);
        end;
    end;

    procedure AddXRec(Who: Text; var XR: Record "BVLA Row")
    begin
        Trail += Who;
        case Mode of
            'Values':
                Answer += Who + Format(XR.Qty) + '/' + Format(XR.Note) + ' ';
            'Loaded':
                Answer += Who + CopyStr(Format(XR.AreFieldsLoaded(Qty)), 1, 1) + CopyStr(Format(XR.AreFieldsLoaded(Note)), 1, 1) + ' ';
            'Written':
                if Trail = Who then
                    XR.Qty := 77
                else
                    Answer += Who + Format(XR.Qty) + ' ';
        end;
    end;
}

codeunit 79071 "BVLA Again"
{
    var
        Log: Codeunit "BVLA Log";
        Answer: Text;
        Ok: Boolean;

    procedure Use(Act: Text; var Got: Record "BVLA Row")
    var
        Other: Record "BVLA Row";
        Taker: Codeunit "BVLA Taker";
        Ref: RecordRef;
    begin
        Answer := '';
        case Act of
            'ChangedAgain':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainBack':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 0;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainSame':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 9;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainOther':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Qty := 4;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainTxt':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Txt := 'z';
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainReadTxt':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Txt = '');
                end;
            'AgainReadNote':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Note);
                end;
            'AgainAsk':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Answer := Format(Got.AreFieldsLoaded(Note));
                end;
            'AgainAssign':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Got.Note := 3;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainAssignOld':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Got.Note := 0;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainAssignRow':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Got.Note := 9;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainLoad':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Answer := Format(Got.Qty);
                end;
            'AgainLoadQty':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    if Got.LoadFields(Qty) then;
                    Answer := Format(Got.Qty);
                end;
            'AgainLoadFirst':
                begin
                    Got.Get(1);
                    if Got.LoadFields(Note) then;
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Answer := Format(Got.Qty);
                end;
            'AgainFirst':
                begin
                    Got.Get(1);
                    if Got.LoadFields(Note) then;
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainAll':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note, Qty) then;
                    Other.Note := 11;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainMod':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Got.Txt := 'b';
                    Ok := Got.Modify();
                    Stored(1);
                end;
            'AgainRen':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Ok := Got.Rename(2);
                    Stored(2);
                end;
            'AgainAssigned':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Clear(Other);
                    Other := Got;
                    Answer := Format(Other.Qty);
                end;
            'AgainCopied':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Clear(Other);
                    Other.Copy(Got);
                    Answer := Format(Other.Qty);
                end;
            'AgainRef':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Ref.GetTable(Got);
                    Answer := Format(Ref.Field(3).Value);
                end;
            'AgainTest':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Got.TestField(Qty, 0);
                    Answer := 'tested';
                end;
            'AgainTwice':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 12;
                    Other.Modify();
                    Answer := Format(Got.Qty);
                end;
            'AgainGet':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Got.Get(1);
                    Answer := Format(Got.Qty);
                end;
            'AgainValue':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Taker.QtyOf(Got);
                end;
            'AgainVar':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Other.Note := 11;
                    Other.Modify();
                    Taker.QtyVar(Got);
                end;
            'AgainValueNote':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    if Got.LoadFields(Note) then;
                    Taker.NoteOf(Got);
                end;
        end;
        if Answer <> '' then
            Log.SetAnswer(Answer);
    end;

    procedure Remove(Act: Text; var Got: Record "BVLA Row")
    var
        Other: Record "BVLA Row";
    begin
        case Act of
            'Del':
                begin
                    Got.Get(1);
                    Got.Delete(true);
                end;
            'DelChanged':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Delete(true);
                end;
            'DelStale':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Other.Note := 9;
                    Other.Modify();
                    Got.Delete(true);
                end;
            'DelStaleRead':
                begin
                    Got.Get(1);
                    if Got.Note = 0 then;
                    Other.Get(1);
                    Other.Txt := 'x';
                    Other.Modify();
                    Got.Delete(true);
                end;
            'DelModified':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.Delete(true);
                end;
            'DelRead':
                begin
                    Got.Get(1);
                    if Got.Note = 0 then;
                    Got.Delete(true);
                end;
            'InsDel':
                begin
                    Got.Get(1);
                    Got.Id := 2;
                    Got.Insert();
                    Got.Delete(true);
                end;
        end;
    end;

    local procedure Stored(Nr: Integer)
    var
        Fresh: Record "BVLA Row";
    begin
        Answer := Format(Ok) + ' ';
        if Fresh.Get(Nr) then
            Answer += Format(Fresh.Qty) + '/' + Format(Fresh.Note) + '/' + Fresh.Txt
        else
            Answer += 'gone';
    end;
}

interface "BVLA Take"
{
    procedure Take(Got: Record "BVLA Row");
}

codeunit 79072 "BVLA Taker" implements "BVLA Take"
{
    var
        Log: Codeunit "BVLA Log";

    procedure Take(Got: Record "BVLA Row")
    begin
        Log.Use(Got);
    end;

    procedure QtyOf(Got: Record "BVLA Row")
    begin
        Log.SetAnswer(Format(Got.Qty));
    end;

    procedure QtyVar(var Got: Record "BVLA Row")
    begin
        Log.SetAnswer(Format(Got.Qty));
    end;

    procedure NoteOf(Got: Record "BVLA Row")
    begin
        Log.SetAnswer(Format(Got.Note));
    end;
}

page 79070 "BVLA Page"
{
    SourceTable = "BVLA Row";

    var
        Log: Codeunit "BVLA Log";

    procedure Take(Got: Record "BVLA Row")
    begin
        Log.Use(Got);
    end;

    procedure Raise(var Given: Record "BVLA Row")
    begin
        OnRaise(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
    end;
}

codeunit 79073 "BVLA Subscribers"
{
    var
        Log: Codeunit "BVLA Log";

    [EventSubscriber(ObjectType::Page, Page::"BVLA Page", 'OnRaise', '', false, false)]
    local procedure SubOne(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
        Log.Subscriber(Given, Got);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVLA Page", 'OnRaise', '', false, false)]
    local procedure SubTwo(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
        Log.Subscriber(Given, Got);
    end;
}

codeunit 79074 "BVLA Caller"
{
    var
        Log: Codeunit "BVLA Log";

    /// The answers of the three callers (every field loaded, SetLoadFields only, SetLoadFields and Get), with a bar after each.
    procedure Answers(Act: Text; Mode: Text; Callee: Text) All: Text
    begin
        All += One(Act, Mode, Callee, 'None') + '|';
        All += One(Act, Mode, Callee, 'Pending') + '|';
        All += One(Act, Mode, Callee, 'Load') + '|';
    end;

    local procedure One(Act: Text; Mode: Text; Callee: Text; Load: Text): Text
    var
        Row: Record "BVLA Row";
        Taker: Codeunit "BVLA Taker";
        Face: Interface "BVLA Take";
        Pag: Page "BVLA Page";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Clear(Row);
        SelectLatestVersion();
        if Callee = 'EventSecond' then
            Log.Start(Act, Mode, 2)
        else
            Log.Start(Act, Mode, 1);
        if Load <> 'None' then
            Row.SetLoadFields(Txt);
        if Load <> 'Pending' then
            Row.Get(1);
        case Callee of
            'Codeunit':
                Taker.Take(Row);
            'Interface':
                begin
                    Face := Taker;
                    Face.Take(Row);
                end;
            'Page':
                Pag.Take(Row);
            'EventFirst', 'EventSecond':
                Pag.Raise(Row);
        end;
        exit(Log.Result());
    end;
}

codeunit 79075 "BVLA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Caller: Codeunit "BVLA Caller";
        Assert: Codeunit Assert;

    [Test]
    procedure ChangedAgain_Codeunit()
    begin
        Check('ChangedAgain', '', 'Codeunit', '0');
    end;

    [Test]
    procedure ChangedAgain_Interface()
    begin
        Check('ChangedAgain', '', 'Interface', '0');
    end;

    [Test]
    procedure ChangedAgain_Page()
    begin
        Check('ChangedAgain', '', 'Page', '0');
    end;

    [Test]
    procedure ChangedAgain_EventFirst()
    begin
        Check('ChangedAgain', '', 'EventFirst', '0');
    end;

    [Test]
    procedure ChangedAgain_EventSecond()
    begin
        Check('ChangedAgain', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainBack_Codeunit()
    begin
        Check('AgainBack', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainBack_Interface()
    begin
        Check('AgainBack', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainBack_Page()
    begin
        Check('AgainBack', '', 'Page', '0');
    end;

    [Test]
    procedure AgainBack_EventFirst()
    begin
        Check('AgainBack', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainBack_EventSecond()
    begin
        Check('AgainBack', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainSame_Codeunit()
    begin
        Check('AgainSame', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainSame_Interface()
    begin
        Check('AgainSame', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainSame_Page()
    begin
        Check('AgainSame', '', 'Page', '0');
    end;

    [Test]
    procedure AgainSame_EventFirst()
    begin
        Check('AgainSame', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainSame_EventSecond()
    begin
        Check('AgainSame', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainOther_Codeunit()
    begin
        Check('AgainOther', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainOther_Interface()
    begin
        Check('AgainOther', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainOther_Page()
    begin
        Check('AgainOther', '', 'Page', '0');
    end;

    [Test]
    procedure AgainOther_EventFirst()
    begin
        Check('AgainOther', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainOther_EventSecond()
    begin
        Check('AgainOther', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainTxt_Codeunit()
    begin
        Check('AgainTxt', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainTxt_Interface()
    begin
        Check('AgainTxt', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainTxt_Page()
    begin
        Check('AgainTxt', '', 'Page', '0');
    end;

    [Test]
    procedure AgainTxt_EventFirst()
    begin
        Check('AgainTxt', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainTxt_EventSecond()
    begin
        Check('AgainTxt', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainReadTxt_Codeunit()
    begin
        Check('AgainReadTxt', '', 'Codeunit', 'Yes');
    end;

    [Test]
    procedure AgainReadTxt_Interface()
    begin
        Check('AgainReadTxt', '', 'Interface', 'Yes');
    end;

    [Test]
    procedure AgainReadTxt_Page()
    begin
        Check('AgainReadTxt', '', 'Page', 'Yes');
    end;

    [Test]
    procedure AgainReadTxt_EventFirst()
    begin
        Check('AgainReadTxt', '', 'EventFirst', 'Yes');
    end;

    [Test]
    procedure AgainReadTxt_EventSecond()
    begin
        Check('AgainReadTxt', '', 'EventSecond', 'Yes');
    end;

    [Test]
    procedure AgainReadNote_Codeunit()
    begin
        Check('AgainReadNote', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainReadNote_Interface()
    begin
        Check('AgainReadNote', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainReadNote_Page()
    begin
        Check('AgainReadNote', '', 'Page', '0');
    end;

    [Test]
    procedure AgainReadNote_EventFirst()
    begin
        Check('AgainReadNote', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainReadNote_EventSecond()
    begin
        Check('AgainReadNote', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainAsk_Codeunit()
    begin
        Check('AgainAsk', '', 'Codeunit', 'Yes');
    end;

    [Test]
    procedure AgainAsk_Interface()
    begin
        Check('AgainAsk', '', 'Interface', 'Yes');
    end;

    [Test]
    procedure AgainAsk_Page()
    begin
        Check('AgainAsk', '', 'Page', 'Yes');
    end;

    [Test]
    procedure AgainAsk_EventFirst()
    begin
        Check('AgainAsk', '', 'EventFirst', 'Yes');
    end;

    [Test]
    procedure AgainAsk_EventSecond()
    begin
        Check('AgainAsk', '', 'EventSecond', 'Yes');
    end;

    [Test]
    procedure AgainAssign_Codeunit()
    begin
        Check('AgainAssign', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainAssign_Interface()
    begin
        Check('AgainAssign', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainAssign_Page()
    begin
        Check('AgainAssign', '', 'Page', '0');
    end;

    [Test]
    procedure AgainAssign_EventFirst()
    begin
        Check('AgainAssign', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainAssign_EventSecond()
    begin
        Check('AgainAssign', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainAssignOld_Codeunit()
    begin
        Check('AgainAssignOld', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainAssignOld_Interface()
    begin
        Check('AgainAssignOld', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainAssignOld_Page()
    begin
        Check('AgainAssignOld', '', 'Page', '0');
    end;

    [Test]
    procedure AgainAssignOld_EventFirst()
    begin
        Check('AgainAssignOld', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainAssignOld_EventSecond()
    begin
        Check('AgainAssignOld', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainAssignRow_Codeunit()
    begin
        Check('AgainAssignRow', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainAssignRow_Interface()
    begin
        Check('AgainAssignRow', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainAssignRow_Page()
    begin
        Check('AgainAssignRow', '', 'Page', '0');
    end;

    [Test]
    procedure AgainAssignRow_EventFirst()
    begin
        Check('AgainAssignRow', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainAssignRow_EventSecond()
    begin
        Check('AgainAssignRow', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainLoad_Codeunit()
    begin
        Check('AgainLoad', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainLoad_Interface()
    begin
        Check('AgainLoad', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainLoad_Page()
    begin
        Check('AgainLoad', '', 'Page', '0');
    end;

    [Test]
    procedure AgainLoad_EventFirst()
    begin
        Check('AgainLoad', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainLoad_EventSecond()
    begin
        Check('AgainLoad', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainLoadQty_Codeunit()
    begin
        Check('AgainLoadQty', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainLoadQty_Interface()
    begin
        Check('AgainLoadQty', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainLoadQty_Page()
    begin
        Check('AgainLoadQty', '', 'Page', '0');
    end;

    [Test]
    procedure AgainLoadQty_EventFirst()
    begin
        Check('AgainLoadQty', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainLoadQty_EventSecond()
    begin
        Check('AgainLoadQty', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainLoadFirst_Codeunit()
    begin
        Check('AgainLoadFirst', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainLoadFirst_Interface()
    begin
        Check('AgainLoadFirst', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainLoadFirst_Page()
    begin
        Check('AgainLoadFirst', '', 'Page', '0');
    end;

    [Test]
    procedure AgainLoadFirst_EventFirst()
    begin
        Check('AgainLoadFirst', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainLoadFirst_EventSecond()
    begin
        Check('AgainLoadFirst', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainFirst_Codeunit()
    begin
        Check('AgainFirst', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainFirst_Interface()
    begin
        Check('AgainFirst', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainFirst_Page()
    begin
        Check('AgainFirst', '', 'Page', '0');
    end;

    [Test]
    procedure AgainFirst_EventFirst()
    begin
        Check('AgainFirst', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainFirst_EventSecond()
    begin
        Check('AgainFirst', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainAll_Codeunit()
    begin
        Check('AgainAll', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainAll_Interface()
    begin
        Check('AgainAll', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainAll_Page()
    begin
        Check('AgainAll', '', 'Page', '0');
    end;

    [Test]
    procedure AgainAll_EventFirst()
    begin
        Check('AgainAll', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainAll_EventSecond()
    begin
        Check('AgainAll', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainMod_Codeunit()
    begin
        Check('AgainMod', '', 'Codeunit', 'Yes 0/0/b');
    end;

    [Test]
    procedure AgainMod_Interface()
    begin
        Check('AgainMod', '', 'Interface', 'Yes 0/0/b');
    end;

    [Test]
    procedure AgainMod_Page()
    begin
        Check('AgainMod', '', 'Page', 'Yes 0/0/b');
    end;

    [Test]
    procedure AgainMod_EventFirst()
    begin
        Check('AgainMod', '', 'EventFirst', 'Yes 0/0/b');
    end;

    [Test]
    procedure AgainMod_EventSecond()
    begin
        Check('AgainMod', '', 'EventSecond', 'Yes 0/0/b');
    end;

    [Test]
    procedure AgainRen_Codeunit()
    begin
        Check('AgainRen', '', 'Codeunit', 'Yes 0/0/');
    end;

    [Test]
    procedure AgainRen_Interface()
    begin
        Check('AgainRen', '', 'Interface', 'Yes 0/0/');
    end;

    [Test]
    procedure AgainRen_Page()
    begin
        Check('AgainRen', '', 'Page', 'Yes 0/0/');
    end;

    [Test]
    procedure AgainRen_EventFirst()
    begin
        Check('AgainRen', '', 'EventFirst', 'Yes 0/0/');
    end;

    [Test]
    procedure AgainRen_EventSecond()
    begin
        Check('AgainRen', '', 'EventSecond', 'Yes 0/0/');
    end;

    [Test]
    procedure AgainAssigned_Codeunit()
    begin
        Check('AgainAssigned', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainAssigned_Interface()
    begin
        Check('AgainAssigned', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainAssigned_Page()
    begin
        Check('AgainAssigned', '', 'Page', '0');
    end;

    [Test]
    procedure AgainAssigned_EventFirst()
    begin
        Check('AgainAssigned', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainAssigned_EventSecond()
    begin
        Check('AgainAssigned', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainCopied_Codeunit()
    begin
        Check('AgainCopied', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainCopied_Interface()
    begin
        Check('AgainCopied', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainCopied_Page()
    begin
        Check('AgainCopied', '', 'Page', '0');
    end;

    [Test]
    procedure AgainCopied_EventFirst()
    begin
        Check('AgainCopied', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainCopied_EventSecond()
    begin
        Check('AgainCopied', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainRef_Codeunit()
    begin
        Check('AgainRef', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainRef_Interface()
    begin
        Check('AgainRef', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainRef_Page()
    begin
        Check('AgainRef', '', 'Page', '0');
    end;

    [Test]
    procedure AgainRef_EventFirst()
    begin
        Check('AgainRef', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainRef_EventSecond()
    begin
        Check('AgainRef', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainTest_Codeunit()
    begin
        Check('AgainTest', '', 'Codeunit', 'tested');
    end;

    [Test]
    procedure AgainTest_Interface()
    begin
        Check('AgainTest', '', 'Interface', 'tested');
    end;

    [Test]
    procedure AgainTest_Page()
    begin
        Check('AgainTest', '', 'Page', 'tested');
    end;

    [Test]
    procedure AgainTest_EventFirst()
    begin
        Check('AgainTest', '', 'EventFirst', 'tested');
    end;

    [Test]
    procedure AgainTest_EventSecond()
    begin
        Check('AgainTest', '', 'EventSecond', 'tested');
    end;

    [Test]
    procedure AgainTwice_Codeunit()
    begin
        Check('AgainTwice', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainTwice_Interface()
    begin
        Check('AgainTwice', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainTwice_Page()
    begin
        Check('AgainTwice', '', 'Page', '0');
    end;

    [Test]
    procedure AgainTwice_EventFirst()
    begin
        Check('AgainTwice', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainTwice_EventSecond()
    begin
        Check('AgainTwice', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainGet_Codeunit()
    begin
        Check('AgainGet', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainGet_Interface()
    begin
        Check('AgainGet', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainGet_Page()
    begin
        Check('AgainGet', '', 'Page', '0');
    end;

    [Test]
    procedure AgainGet_EventFirst()
    begin
        Check('AgainGet', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainGet_EventSecond()
    begin
        Check('AgainGet', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainValue_Codeunit()
    begin
        Check('AgainValue', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainValue_Interface()
    begin
        Check('AgainValue', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainValue_Page()
    begin
        Check('AgainValue', '', 'Page', '0');
    end;

    [Test]
    procedure AgainValue_EventFirst()
    begin
        Check('AgainValue', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainValue_EventSecond()
    begin
        Check('AgainValue', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainVar_Codeunit()
    begin
        Check('AgainVar', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainVar_Interface()
    begin
        Check('AgainVar', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainVar_Page()
    begin
        Check('AgainVar', '', 'Page', '0');
    end;

    [Test]
    procedure AgainVar_EventFirst()
    begin
        Check('AgainVar', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainVar_EventSecond()
    begin
        Check('AgainVar', '', 'EventSecond', '0');
    end;

    [Test]
    procedure AgainValueNote_Codeunit()
    begin
        Check('AgainValueNote', '', 'Codeunit', '0');
    end;

    [Test]
    procedure AgainValueNote_Interface()
    begin
        Check('AgainValueNote', '', 'Interface', '0');
    end;

    [Test]
    procedure AgainValueNote_Page()
    begin
        Check('AgainValueNote', '', 'Page', '0');
    end;

    [Test]
    procedure AgainValueNote_EventFirst()
    begin
        Check('AgainValueNote', '', 'EventFirst', '0');
    end;

    [Test]
    procedure AgainValueNote_EventSecond()
    begin
        Check('AgainValueNote', '', 'EventSecond', '0');
    end;

    [Test]
    procedure Delete_Del_Values_Codeunit()
    begin
        Check('Del', 'Values', 'Codeunit', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_Del_Values_Interface()
    begin
        Check('Del', 'Values', 'Interface', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_Del_Values_Page()
    begin
        Check('Del', 'Values', 'Page', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_Del_Values_EventFirst()
    begin
        Check('Del', 'Values', 'EventFirst', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_Del_Values_EventSecond()
    begin
        Check('Del', 'Values', 'EventSecond', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_Del_Written_Codeunit()
    begin
        Check('Del', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_Del_Written_Interface()
    begin
        Check('Del', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_Del_Written_Page()
    begin
        Check('Del', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_Del_Written_EventFirst()
    begin
        Check('Del', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_Del_Written_EventSecond()
    begin
        Check('Del', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_Del_Loaded()
    begin
        Check('Del', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('Del', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('Del', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('Del', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('Del', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_DelChanged_Values_Codeunit()
    begin
        Check('DelChanged', 'Values', 'Codeunit', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelChanged_Values_Interface()
    begin
        Check('DelChanged', 'Values', 'Interface', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelChanged_Values_Page()
    begin
        Check('DelChanged', 'Values', 'Page', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelChanged_Values_EventFirst()
    begin
        Check('DelChanged', 'Values', 'EventFirst', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelChanged_Values_EventSecond()
    begin
        Check('DelChanged', 'Values', 'EventSecond', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelChanged_Written_Codeunit()
    begin
        Check('DelChanged', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelChanged_Written_Interface()
    begin
        Check('DelChanged', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelChanged_Written_Page()
    begin
        Check('DelChanged', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelChanged_Written_EventFirst()
    begin
        Check('DelChanged', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelChanged_Written_EventSecond()
    begin
        Check('DelChanged', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelChanged_Loaded()
    begin
        Check('DelChanged', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('DelChanged', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('DelChanged', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('DelChanged', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('DelChanged', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_DelStale_Values_Codeunit()
    begin
        Check('DelStale', 'Values', 'Codeunit', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStale_Values_Interface()
    begin
        Check('DelStale', 'Values', 'Interface', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStale_Values_Page()
    begin
        Check('DelStale', 'Values', 'Page', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStale_Values_EventFirst()
    begin
        Check('DelStale', 'Values', 'EventFirst', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStale_Values_EventSecond()
    begin
        Check('DelStale', 'Values', 'EventSecond', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStale_Written_Codeunit()
    begin
        Check('DelStale', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStale_Written_Interface()
    begin
        Check('DelStale', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStale_Written_Page()
    begin
        Check('DelStale', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStale_Written_EventFirst()
    begin
        Check('DelStale', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStale_Written_EventSecond()
    begin
        Check('DelStale', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStale_Loaded()
    begin
        Check('DelStale', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('DelStale', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('DelStale', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('DelStale', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('DelStale', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Values_Codeunit()
    begin
        Check('DelStaleRead', 'Values', 'Codeunit', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Values_Interface()
    begin
        Check('DelStaleRead', 'Values', 'Interface', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Values_Page()
    begin
        Check('DelStaleRead', 'Values', 'Page', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Values_EventFirst()
    begin
        Check('DelStaleRead', 'Values', 'EventFirst', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Values_EventSecond()
    begin
        Check('DelStaleRead', 'Values', 'EventSecond', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Written_Codeunit()
    begin
        Check('DelStaleRead', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Written_Interface()
    begin
        Check('DelStaleRead', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Written_Page()
    begin
        Check('DelStaleRead', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Written_EventFirst()
    begin
        Check('DelStaleRead', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Written_EventSecond()
    begin
        Check('DelStaleRead', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelStaleRead_Loaded()
    begin
        Check('DelStaleRead', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('DelStaleRead', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('DelStaleRead', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('DelStaleRead', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('DelStaleRead', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_DelModified_Values_Codeunit()
    begin
        Check('DelModified', 'Values', 'Codeunit', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelModified_Values_Interface()
    begin
        Check('DelModified', 'Values', 'Interface', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelModified_Values_Page()
    begin
        Check('DelModified', 'Values', 'Page', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelModified_Values_EventFirst()
    begin
        Check('DelModified', 'Values', 'EventFirst', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelModified_Values_EventSecond()
    begin
        Check('DelModified', 'Values', 'EventSecond', 'b5/0 t5/0 a5/0 ');
    end;

    [Test]
    procedure Delete_DelModified_Written_Codeunit()
    begin
        Check('DelModified', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelModified_Written_Interface()
    begin
        Check('DelModified', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelModified_Written_Page()
    begin
        Check('DelModified', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelModified_Written_EventFirst()
    begin
        Check('DelModified', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelModified_Written_EventSecond()
    begin
        Check('DelModified', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelModified_Loaded()
    begin
        Check('DelModified', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('DelModified', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('DelModified', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('DelModified', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('DelModified', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_DelRead_Values_Codeunit()
    begin
        Check('DelRead', 'Values', 'Codeunit', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelRead_Values_Interface()
    begin
        Check('DelRead', 'Values', 'Interface', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelRead_Values_Page()
    begin
        Check('DelRead', 'Values', 'Page', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelRead_Values_EventFirst()
    begin
        Check('DelRead', 'Values', 'EventFirst', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelRead_Values_EventSecond()
    begin
        Check('DelRead', 'Values', 'EventSecond', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_DelRead_Written_Codeunit()
    begin
        Check('DelRead', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelRead_Written_Interface()
    begin
        Check('DelRead', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelRead_Written_Page()
    begin
        Check('DelRead', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelRead_Written_EventFirst()
    begin
        Check('DelRead', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelRead_Written_EventSecond()
    begin
        Check('DelRead', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_DelRead_Loaded()
    begin
        Check('DelRead', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('DelRead', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('DelRead', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('DelRead', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('DelRead', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    [Test]
    procedure Delete_InsDel_Values_Codeunit()
    begin
        Check('InsDel', 'Values', 'Codeunit', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_InsDel_Values_Interface()
    begin
        Check('InsDel', 'Values', 'Interface', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_InsDel_Values_Page()
    begin
        Check('InsDel', 'Values', 'Page', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_InsDel_Values_EventFirst()
    begin
        Check('InsDel', 'Values', 'EventFirst', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_InsDel_Values_EventSecond()
    begin
        Check('InsDel', 'Values', 'EventSecond', 'b0/0 t0/0 a0/0 ');
    end;

    [Test]
    procedure Delete_InsDel_Written_Codeunit()
    begin
        Check('InsDel', 'Written', 'Codeunit', 't77 a77 ');
    end;

    [Test]
    procedure Delete_InsDel_Written_Interface()
    begin
        Check('InsDel', 'Written', 'Interface', 't77 a77 ');
    end;

    [Test]
    procedure Delete_InsDel_Written_Page()
    begin
        Check('InsDel', 'Written', 'Page', 't77 a77 ');
    end;

    [Test]
    procedure Delete_InsDel_Written_EventFirst()
    begin
        Check('InsDel', 'Written', 'EventFirst', 't77 a77 ');
    end;

    [Test]
    procedure Delete_InsDel_Written_EventSecond()
    begin
        Check('InsDel', 'Written', 'EventSecond', 't77 a77 ');
    end;

    [Test]
    procedure Delete_InsDel_Loaded()
    begin
        Check('InsDel', 'Loaded', 'Codeunit', 'bYY tYY aYY ');
        Check('InsDel', 'Loaded', 'Interface', 'bYY tYY aYY ');
        Check('InsDel', 'Loaded', 'Page', 'bYY tYY aYY ');
        Check('InsDel', 'Loaded', 'EventFirst', 'bYY tYY aYY ');
        Check('InsDel', 'Loaded', 'EventSecond', 'bYY tYY aYY ');
    end;

    local procedure Check(Act: Text; Mode: Text; Callee: Text; Want: Text)
    begin
        Assert.AreEqual(Want + '|' + Want + '|' + Want + '|', Caller.Answers(Act, Mode, Callee), Callee);
    end;
}
