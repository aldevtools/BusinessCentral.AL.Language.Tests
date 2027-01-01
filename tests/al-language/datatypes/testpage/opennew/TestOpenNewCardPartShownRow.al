// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: tables 59066 and 59067 and pages 59068 and 59069 of TestOpenNewCardPartAssistEdit.al
// BC versions: 27, 28, 29
//
// Every call on a shown row: an AssistEdit on a card part replaces the part's record, so the part shows input LOCAL
// while the stored row still holds DETAIL-A. Each cell runs one step, reads the page and the tables, closes the page
// and reads the tables again.
//
// Cell name: group_H<layout>_<preparation>_<removal>_<step>.
// Layout: 1 = only the header that OpenNew stores; 2 = a header with a later key; 0 = a header with an earlier key;
// E = layout 2 with the first header stored before and opened with OpenEdit. A sibling detail row always exists.
// Preparation: nolog = no subscriber is bound; dirty = the header field Note is set after the replacement;
// dirtyBefore = before it; dirtyDetailCode = the link field is set to the same value after it; filter = a test filter
// on the header Id is set after the replacement; filterBefore = before it.
// Removal: a = after the replacement, b = before it; DeleteAll or Truncate; on the detail, header or an unrelated
// table; Rows = all rows, None = a filter that matches no row.
//
// Observation: a = the step's answer or error; p = shown detail Code,Marker,Input (X = not readable); h = shown header
// Id,Detail Code,Note; s = stored detail rows Code/Input/Marker; t = stored header rows; l = table writes of the step
// (I, M, D = before insert, modify, delete; d = detail, h = header); then after Host.Close(): c = ok or the error,
// s, t and l again.
//
// Not measured: other part types, composite keys, unlinked pages, a second part, host OpenView, a header with an
// earlier key on an OpenEdit page, DeleteAll on a temporary record, DeleteAll together with a dirty or filtered
// preparation, two steps in a row on the shown row.

table 59072 "PAG ON Assist Other"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// Manual: bound by a test after its setup, so the setup runs with no subscriber.
codeunit 59072 "PAG ON Assist Write Log"
{
    EventSubscriberInstance = Manual;

    var
        Entries: Text;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    [EventSubscriber(ObjectType::Table, Database::"PAG ON Assist Detail Row", OnBeforeInsertEvent, '', false, false)]
    local procedure OnInsertDetail(var Rec: Record "PAG ON Assist Detail Row"; RunTrigger: Boolean)
    begin
        if not Rec.IsTemporary() then
            Entries += 'Id(' + Rec.Code + '/' + Rec."Before Assist" + '/' + Format(Rec.Marker) + ')';
    end;

    [EventSubscriber(ObjectType::Table, Database::"PAG ON Assist Detail Row", OnBeforeModifyEvent, '', false, false)]
    local procedure OnModifyDetail(var Rec: Record "PAG ON Assist Detail Row"; var xRec: Record "PAG ON Assist Detail Row"; RunTrigger: Boolean)
    begin
        if not Rec.IsTemporary() then
            Entries += 'Md(' + Rec.Code + '/' + Rec."Before Assist" + '/' + Format(Rec.Marker) + ')';
    end;

    [EventSubscriber(ObjectType::Table, Database::"PAG ON Assist Header", OnBeforeInsertEvent, '', false, false)]
    local procedure OnInsertHeader(var Rec: Record "PAG ON Assist Header"; RunTrigger: Boolean)
    begin
        if not Rec.IsTemporary() then
            Entries += 'Ih(' + Format(Rec.Id) + '/' + Rec."Detail Code" + '/' + Rec.Note + ')';
    end;

    [EventSubscriber(ObjectType::Table, Database::"PAG ON Assist Header", OnBeforeModifyEvent, '', false, false)]
    local procedure OnModifyHeader(var Rec: Record "PAG ON Assist Header"; var xRec: Record "PAG ON Assist Header"; RunTrigger: Boolean)
    begin
        if not Rec.IsTemporary() then
            Entries += 'Mh(' + Format(Rec.Id) + '/' + Rec."Detail Code" + '/' + Rec.Note + ')';
    end;

}

codeunit 59073 "PAG Assist Shown Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Codeunit "PAG Assist Shown Cells";

    [Test]
    procedure A_H1_None()
    begin
        Shown.Cell('1', '', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_None()
    begin
        Shown.Cell('2', '', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_Close()
    begin
        Shown.Cell('1', '', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H2_Close()
    begin
        Shown.Cell('2', '', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_OK()
    begin
        Shown.Cell('1', '', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H2_OK()
    begin
        Shown.Cell('2', '', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_Cancel()
    begin
        Shown.Cell('1', '', '', 'Cancel', 'a=[The built-in action = Cancel is not found on the page.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Cancel()
    begin
        Shown.Cell('2', '', '', 'Cancel', 'a=[The built-in action = Cancel is not found on the page.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_Caption()
    begin
        Shown.Cell('1', '', '', 'Caption', 'a=New - PAG ON Assist Document - 0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Caption()
    begin
        Shown.Cell('2', '', '', 'Caption', 'a=New - PAG ON Assist Document - 0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_Editable()
    begin
        Shown.Cell('1', '', '', 'Editable', 'a=true p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Editable()
    begin
        Shown.Cell('2', '', '', 'Editable', 'a=true p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_ValidationErrorCount()
    begin
        Shown.Cell('1', '', '', 'ValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_ValidationErrorCount()
    begin
        Shown.Cell('2', '', '', 'ValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_GetValidationError()
    begin
        Shown.Cell('1', '', '', 'GetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GetValidationError()
    begin
        Shown.Cell('2', '', '', 'GetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_FieldRead()
    begin
        Shown.Cell('1', '', '', 'FieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_FieldRead()
    begin
        Shown.Cell('2', '', '', 'FieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_SetNote()
    begin
        Shown.Cell('1', '', '', 'SetNote', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_SetNote()
    begin
        Shown.Cell('2', '', '', 'SetNote', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_SetSameDetailCode()
    begin
        Shown.Cell('1', '', '', 'SetSameDetailCode', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_SetSameDetailCode()
    begin
        Shown.Cell('2', '', '', 'SetSameDetailCode', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_SetOtherDetailCode()
    begin
        Shown.Cell('1', '', '', 'SetOtherDetailCode', 'a=- p=DETAIL-B,7,SIB h=1,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-B/) l=Mh(1/DETAIL-B/)');
    end;

    [Test]
    procedure A_H2_SetOtherDetailCode()
    begin
        Shown.Cell('2', '', '', 'SetOtherDetailCode', 'a=- p=DETAIL-B,7,SIB h=1,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-B/)(2/DETAIL-B/) l=Mh(1/DETAIL-B/)');
    end;

    [Test]
    procedure A_H1_First()
    begin
        Shown.Cell('1', '', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_First()
    begin
        Shown.Cell('2', '', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_Last()
    begin
        Shown.Cell('1', '', '', 'Last', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Last()
    begin
        Shown.Cell('2', '', '', 'Last', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_Next()
    begin
        Shown.Cell('1', '', '', 'Next', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Next()
    begin
        Shown.Cell('2', '', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_Previous()
    begin
        Shown.Cell('1', '', '', 'Previous', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_Previous()
    begin
        Shown.Cell('2', '', '', 'Previous', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_New()
    begin
        Shown.Cell('1', '', '', 'New', 'a=- p=DETAIL-A,1,LOCAL h=0,, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_New()
    begin
        Shown.Cell('2', '', '', 'New', 'a=- p=DETAIL-A,1,LOCAL h=0,, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_GoToKeyOwn()
    begin
        Shown.Cell('1', '', '', 'GoToKeyOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GoToKeyOwn()
    begin
        Shown.Cell('2', '', '', 'GoToKeyOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GoToKeyOther()
    begin
        Shown.Cell('2', '', '', 'GoToKeyOther', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_GoToKeyMissing()
    begin
        Shown.Cell('1', '', '', 'GoToKeyMissing', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GoToKeyMissing()
    begin
        Shown.Cell('2', '', '', 'GoToKeyMissing', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_GoToRecordOwn()
    begin
        Shown.Cell('1', '', '', 'GoToRecordOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GoToRecordOwn()
    begin
        Shown.Cell('2', '', '', 'GoToRecordOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_GoToRecordOther()
    begin
        Shown.Cell('2', '', '', 'GoToRecordOther', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_FilterOwn()
    begin
        Shown.Cell('1', '', '', 'FilterOwn', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_FilterOwn()
    begin
        Shown.Cell('2', '', '', 'FilterOwn', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_FilterAll()
    begin
        Shown.Cell('1', '', '', 'FilterAll', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_FilterAll()
    begin
        Shown.Cell('2', '', '', 'FilterAll', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_FilterGet()
    begin
        Shown.Cell('1', '', '', 'FilterGet', 'a= p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_FilterGet()
    begin
        Shown.Cell('2', '', '', 'FilterGet', 'a= p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_ExpandTrue()
    begin
        Shown.Cell('1', '', '', 'ExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_ExpandTrue()
    begin
        Shown.Cell('2', '', '', 'ExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_ExpandFalse()
    begin
        Shown.Cell('1', '', '', 'ExpandFalse', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_ExpandFalse()
    begin
        Shown.Cell('2', '', '', 'ExpandFalse', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_IsExpanded()
    begin
        Shown.Cell('1', '', '', 'IsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_IsExpanded()
    begin
        Shown.Cell('2', '', '', 'IsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_FindFirstField()
    begin
        Shown.Cell('1', '', '', 'FindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_FindFirstField()
    begin
        Shown.Cell('2', '', '', 'FindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_ViewAction()
    begin
        Shown.Cell('1', '', '', 'ViewAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H2_ViewAction()
    begin
        Shown.Cell('2', '', '', 'ViewAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H1_EditAction()
    begin
        Shown.Cell('1', '', '', 'EditAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H2_EditAction()
    begin
        Shown.Cell('2', '', '', 'EditAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H1_HostAction()
    begin
        Shown.Cell('1', '', '', 'HostAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H2_HostAction()
    begin
        Shown.Cell('2', '', '', 'HostAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_H0_First()
    begin
        Shown.Cell('0', '', '', 'First', 'a=Y p=DETAIL-B,7,SIB h=0,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_Last()
    begin
        Shown.Cell('0', '', '', 'Last', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H0_Next()
    begin
        Shown.Cell('0', '', '', 'Next', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H0_Previous()
    begin
        Shown.Cell('0', '', '', 'Previous', 'a=Y p=DETAIL-B,7,SIB h=0,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_GoToKeyOwn()
    begin
        Shown.Cell('0', '', '', 'GoToKeyOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_GoToKeyOther()
    begin
        Shown.Cell('0', '', '', 'GoToKeyOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_GoToRecordOwn()
    begin
        Shown.Cell('0', '', '', 'GoToRecordOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_GoToRecordOther()
    begin
        Shown.Cell('0', '', '', 'GoToRecordOther', 'a=[The PAG ON Assist Header does not exist. Identification fields and values: Id=''2''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_H0_OK()
    begin
        Shown.Cell('0', '', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_H0_Close()
    begin
        Shown.Cell('0', '', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(0/DETAIL-B/)(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure A_HE_None()
    begin
        Shown.Cell('E', '', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_Close()
    begin
        Shown.Cell('E', '', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_OK()
    begin
        Shown.Cell('E', '', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_Cancel()
    begin
        Shown.Cell('E', '', '', 'Cancel', 'a=[The built-in action = Cancel is not found on the page.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_Caption()
    begin
        Shown.Cell('E', '', '', 'Caption', 'a=PAG ON Assist Document - 1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_Next()
    begin
        Shown.Cell('E', '', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_PartFirst()
    begin
        Shown.Cell('E', '', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_SetNote()
    begin
        Shown.Cell('E', '', '', 'SetNote', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_Editable()
    begin
        Shown.Cell('E', '', '', 'Editable', 'a=true p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_ValidationErrorCount()
    begin
        Shown.Cell('E', '', '', 'ValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_GetValidationError()
    begin
        Shown.Cell('E', '', '', 'GetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_FieldRead()
    begin
        Shown.Cell('E', '', '', 'FieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_SetSameDetailCode()
    begin
        Shown.Cell('E', '', '', 'SetSameDetailCode', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_SetOtherDetailCode()
    begin
        Shown.Cell('E', '', '', 'SetOtherDetailCode', 'a=- p=DETAIL-B,7,SIB h=1,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-B/)(2/DETAIL-B/) l=Mh(1/DETAIL-B/)');
    end;

    [Test]
    procedure A_HE_First()
    begin
        Shown.Cell('E', '', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_Last()
    begin
        Shown.Cell('E', '', '', 'Last', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_Previous()
    begin
        Shown.Cell('E', '', '', 'Previous', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_New()
    begin
        Shown.Cell('E', '', '', 'New', 'a=- p=DETAIL-A,1,LOCAL h=0,, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_GoToKeyOwn()
    begin
        Shown.Cell('E', '', '', 'GoToKeyOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_GoToKeyOther()
    begin
        Shown.Cell('E', '', '', 'GoToKeyOther', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_GoToKeyMissing()
    begin
        Shown.Cell('E', '', '', 'GoToKeyMissing', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_GoToRecordOwn()
    begin
        Shown.Cell('E', '', '', 'GoToRecordOwn', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_GoToRecordOther()
    begin
        Shown.Cell('E', '', '', 'GoToRecordOther', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_FilterOwn()
    begin
        Shown.Cell('E', '', '', 'FilterOwn', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_FilterAll()
    begin
        Shown.Cell('E', '', '', 'FilterAll', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_FilterGet()
    begin
        Shown.Cell('E', '', '', 'FilterGet', 'a= p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_ExpandTrue()
    begin
        Shown.Cell('E', '', '', 'ExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_ExpandFalse()
    begin
        Shown.Cell('E', '', '', 'ExpandFalse', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_IsExpanded()
    begin
        Shown.Cell('E', '', '', 'IsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_FindFirstField()
    begin
        Shown.Cell('E', '', '', 'FindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_ViewAction()
    begin
        Shown.Cell('E', '', '', 'ViewAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure A_HE_EditAction()
    begin
        Shown.Cell('E', '', '', 'EditAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure A_HE_HostAction()
    begin
        Shown.Cell('E', '', '', 'HostAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartCaption()
    begin
        Shown.Cell('1', '', '', 'PartCaption', 'a=PAG ON Assist Detail p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartCaption()
    begin
        Shown.Cell('2', '', '', 'PartCaption', 'a=PAG ON Assist Detail p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartCaption()
    begin
        Shown.Cell('E', '', '', 'PartCaption', 'a=PAG ON Assist Detail p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartEditable()
    begin
        Shown.Cell('1', '', '', 'PartEditable', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartEditable()
    begin
        Shown.Cell('2', '', '', 'PartEditable', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartEditable()
    begin
        Shown.Cell('E', '', '', 'PartEditable', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartEnabled()
    begin
        Shown.Cell('1', '', '', 'PartEnabled', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartEnabled()
    begin
        Shown.Cell('2', '', '', 'PartEnabled', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartEnabled()
    begin
        Shown.Cell('E', '', '', 'PartEnabled', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartVisible()
    begin
        Shown.Cell('1', '', '', 'PartVisible', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartVisible()
    begin
        Shown.Cell('2', '', '', 'PartVisible', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartVisible()
    begin
        Shown.Cell('E', '', '', 'PartVisible', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartValidationErrorCount()
    begin
        Shown.Cell('1', '', '', 'PartValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartValidationErrorCount()
    begin
        Shown.Cell('2', '', '', 'PartValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartValidationErrorCount()
    begin
        Shown.Cell('E', '', '', 'PartValidationErrorCount', 'a=0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartGetValidationError()
    begin
        Shown.Cell('1', '', '', 'PartGetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartGetValidationError()
    begin
        Shown.Cell('2', '', '', 'PartGetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartGetValidationError()
    begin
        Shown.Cell('E', '', '', 'PartGetValidationError', 'a=[Index out of bounds.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartFieldRead()
    begin
        Shown.Cell('1', '', '', 'PartFieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartFieldRead()
    begin
        Shown.Cell('2', '', '', 'PartFieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartFieldRead()
    begin
        Shown.Cell('E', '', '', 'PartFieldRead', 'a=1 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartSetInput()
    begin
        Shown.Cell('1', '', '', 'PartSetInput', 'a=- p=DETAIL-A,1,NEW h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/NEW/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/NEW/1)');
    end;

    [Test]
    procedure B_H2_PartSetInput()
    begin
        Shown.Cell('2', '', '', 'PartSetInput', 'a=- p=DETAIL-A,1,NEW h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/NEW/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/NEW/1)');
    end;

    [Test]
    procedure B_HE_PartSetInput()
    begin
        Shown.Cell('E', '', '', 'PartSetInput', 'a=- p=DETAIL-A,1,NEW h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/NEW/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/NEW/1)');
    end;

    [Test]
    procedure B_H1_PartSetSameInput()
    begin
        Shown.Cell('1', '', '', 'PartSetSameInput', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartSetSameInput()
    begin
        Shown.Cell('2', '', '', 'PartSetSameInput', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartSetSameInput()
    begin
        Shown.Cell('E', '', '', 'PartSetSameInput', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartSetMarker()
    begin
        Shown.Cell('1', '', '', 'PartSetMarker', 'a=- p=DETAIL-A,5,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/5)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/5)');
    end;

    [Test]
    procedure B_H2_PartSetMarker()
    begin
        Shown.Cell('2', '', '', 'PartSetMarker', 'a=- p=DETAIL-A,5,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/5)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/5)');
    end;

    [Test]
    procedure B_HE_PartSetMarker()
    begin
        Shown.Cell('E', '', '', 'PartSetMarker', 'a=- p=DETAIL-A,5,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/5)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/5)');
    end;

    [Test]
    procedure B_H1_PartSetSameMarker()
    begin
        Shown.Cell('1', '', '', 'PartSetSameMarker', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartSetSameMarker()
    begin
        Shown.Cell('2', '', '', 'PartSetSameMarker', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartSetSameMarker()
    begin
        Shown.Cell('E', '', '', 'PartSetSameMarker', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartFirst()
    begin
        Shown.Cell('1', '', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFirst()
    begin
        Shown.Cell('2', '', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H1_PartLast()
    begin
        Shown.Cell('1', '', '', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartLast()
    begin
        Shown.Cell('2', '', '', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartLast()
    begin
        Shown.Cell('E', '', '', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartNext()
    begin
        Shown.Cell('1', '', '', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartNext()
    begin
        Shown.Cell('2', '', '', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartNext()
    begin
        Shown.Cell('E', '', '', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartPrevious()
    begin
        Shown.Cell('1', '', '', 'PartPrevious', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartPrevious()
    begin
        Shown.Cell('2', '', '', 'PartPrevious', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartPrevious()
    begin
        Shown.Cell('E', '', '', 'PartPrevious', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartNew()
    begin
        Shown.Cell('1', '', '', 'PartNew', 'a=[New method failed because Insert is not allowed. Page = PAG ON Assist Detail, Id = 59068.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartNew()
    begin
        Shown.Cell('2', '', '', 'PartNew', 'a=[New method failed because Insert is not allowed. Page = PAG ON Assist Detail, Id = 59068.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartNew()
    begin
        Shown.Cell('E', '', '', 'PartNew', 'a=[New method failed because Insert is not allowed. Page = PAG ON Assist Detail, Id = 59068.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartGoToKey()
    begin
        Shown.Cell('1', '', '', 'PartGoToKey', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToKey()
    begin
        Shown.Cell('2', '', '', 'PartGoToKey', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToKey()
    begin
        Shown.Cell('E', '', '', 'PartGoToKey', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartGoToKeyLower()
    begin
        Shown.Cell('1', '', '', 'PartGoToKeyLower', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToKeyLower()
    begin
        Shown.Cell('2', '', '', 'PartGoToKeyLower', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToKeyLower()
    begin
        Shown.Cell('E', '', '', 'PartGoToKeyLower', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartGoToKeyBlanks()
    begin
        Shown.Cell('1', '', '', 'PartGoToKeyBlanks', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToKeyBlanks()
    begin
        Shown.Cell('2', '', '', 'PartGoToKeyBlanks', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToKeyBlanks()
    begin
        Shown.Cell('E', '', '', 'PartGoToKeyBlanks', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartGoToKeyOther()
    begin
        Shown.Cell('1', '', '', 'PartGoToKeyOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToKeyOther()
    begin
        Shown.Cell('2', '', '', 'PartGoToKeyOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToKeyOther()
    begin
        Shown.Cell('E', '', '', 'PartGoToKeyOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartGoToRecord()
    begin
        Shown.Cell('1', '', '', 'PartGoToRecord', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToRecord()
    begin
        Shown.Cell('2', '', '', 'PartGoToRecord', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToRecord()
    begin
        Shown.Cell('E', '', '', 'PartGoToRecord', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartGoToRecordOther()
    begin
        Shown.Cell('1', '', '', 'PartGoToRecordOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartGoToRecordOther()
    begin
        Shown.Cell('2', '', '', 'PartGoToRecordOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartGoToRecordOther()
    begin
        Shown.Cell('E', '', '', 'PartGoToRecordOther', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterSame()
    begin
        Shown.Cell('1', '', '', 'PartFilterSame', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterSame()
    begin
        Shown.Cell('2', '', '', 'PartFilterSame', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterSame()
    begin
        Shown.Cell('E', '', '', 'PartFilterSame', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterLower()
    begin
        Shown.Cell('1', '', '', 'PartFilterLower', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterLower()
    begin
        Shown.Cell('2', '', '', 'PartFilterLower', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterLower()
    begin
        Shown.Cell('E', '', '', 'PartFilterLower', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterNotZ()
    begin
        Shown.Cell('1', '', '', 'PartFilterNotZ', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterNotZ()
    begin
        Shown.Cell('2', '', '', 'PartFilterNotZ', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterNotZ()
    begin
        Shown.Cell('E', '', '', 'PartFilterNotZ', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterOther()
    begin
        Shown.Cell('1', '', '', 'PartFilterOther', 'a=- p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterOther()
    begin
        Shown.Cell('2', '', '', 'PartFilterOther', 'a=- p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterOther()
    begin
        Shown.Cell('E', '', '', 'PartFilterOther', 'a=- p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterBlank()
    begin
        Shown.Cell('1', '', '', 'PartFilterBlank', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterBlank()
    begin
        Shown.Cell('2', '', '', 'PartFilterBlank', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterBlank()
    begin
        Shown.Cell('E', '', '', 'PartFilterBlank', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterOtherField()
    begin
        Shown.Cell('1', '', '', 'PartFilterOtherField', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFilterOtherField()
    begin
        Shown.Cell('2', '', '', 'PartFilterOtherField', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFilterOtherField()
    begin
        Shown.Cell('E', '', '', 'PartFilterOtherField', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartFilterGet()
    begin
        Shown.Cell('1', '', '', 'PartFilterGet', 'a=DETAIL-A p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartFilterGet()
    begin
        Shown.Cell('2', '', '', 'PartFilterGet', 'a=DETAIL-A p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartFilterGet()
    begin
        Shown.Cell('E', '', '', 'PartFilterGet', 'a=DETAIL-A p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartExpandTrue()
    begin
        Shown.Cell('1', '', '', 'PartExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartExpandTrue()
    begin
        Shown.Cell('2', '', '', 'PartExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartExpandTrue()
    begin
        Shown.Cell('E', '', '', 'PartExpandTrue', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartIsExpanded()
    begin
        Shown.Cell('1', '', '', 'PartIsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_PartIsExpanded()
    begin
        Shown.Cell('2', '', '', 'PartIsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_PartIsExpanded()
    begin
        Shown.Cell('E', '', '', 'PartIsExpanded', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_PartFindFirstField()
    begin
        Shown.Cell('1', '', '', 'PartFindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_H2_PartFindFirstField()
    begin
        Shown.Cell('2', '', '', 'PartFindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure B_HE_PartFindFirstField()
    begin
        Shown.Cell('E', '', '', 'PartFindFirstField', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_PartAction()
    begin
        Shown.Cell('1', '', '', 'PartAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure B_H2_PartAction()
    begin
        Shown.Cell('2', '', '', 'PartAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_HE_PartAction()
    begin
        Shown.Cell('E', '', '', 'PartAction', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure B_H1_AssistCode()
    begin
        Shown.Cell('1', '', '', 'AssistCode', 'a=[The record in table PAG ON Assist Detail Row already exists. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//) l=Id(DETAIL-A/DETAIL-A/1) c=[You cannot change the value of the SystemId field.\\Table: PAG ON Assist Detail Row\\Identification fields and values:\Code=''DETAIL-A''] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H2_AssistCode()
    begin
        Shown.Cell('2', '', '', 'AssistCode', 'a=[The record in table PAG ON Assist Detail Row already exists. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Id(DETAIL-A/DETAIL-A/1) c=[You cannot change the value of the SystemId field.\\Table: PAG ON Assist Detail Row\\Identification fields and values:\Code=''DETAIL-A''] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_HE_AssistCode()
    begin
        Shown.Cell('E', '', '', 'AssistCode', 'a=[The record in table PAG ON Assist Detail Row already exists. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Id(DETAIL-A/DETAIL-A/1) c=[You cannot change the value of the SystemId field.\\Table: PAG ON Assist Detail Row\\Identification fields and values:\Code=''DETAIL-A''] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure B_H1_AssistMarker()
    begin
        Shown.Cell('1', '', '', 'AssistMarker', 'a=- p=DETAIL-A,2,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1//) l=Md(DETAIL-A/LOCAL/2) c=ok s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/2)');
    end;

    [Test]
    procedure B_H2_AssistMarker()
    begin
        Shown.Cell('2', '', '', 'AssistMarker', 'a=- p=DETAIL-A,2,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/2) c=ok s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/2)');
    end;

    [Test]
    procedure B_HE_AssistMarker()
    begin
        Shown.Cell('E', '', '', 'AssistMarker', 'a=- p=DETAIL-A,2,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/2) c=ok s=(DETAIL-A/LOCAL/2)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/2)');
    end;

    [Test]
    procedure N_H2_nolog_None()
    begin
        Shown.Cell('2', 'nolog', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_Close()
    begin
        Shown.Cell('2', 'nolog', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_OK()
    begin
        Shown.Cell('2', 'nolog', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_Caption()
    begin
        Shown.Cell('2', 'nolog', '', 'Caption', 'a=New - PAG ON Assist Document - 0 p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_First()
    begin
        Shown.Cell('2', 'nolog', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_Next()
    begin
        Shown.Cell('2', 'nolog', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_PartFirst()
    begin
        Shown.Cell('2', 'nolog', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_PartNext()
    begin
        Shown.Cell('2', 'nolog', '', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_PartGoToKey()
    begin
        Shown.Cell('2', 'nolog', '', 'PartGoToKey', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure N_H2_nolog_SetNote()
    begin
        Shown.Cell('2', 'nolog', '', 'SetNote', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H1_dirty_Close()
    begin
        Shown.Cell('1', 'dirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H1_dirty_OK()
    begin
        Shown.Cell('1', 'dirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H2_dirty_Close()
    begin
        Shown.Cell('2', 'dirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirty_OK()
    begin
        Shown.Cell('2', 'dirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirty_First()
    begin
        Shown.Cell('2', 'dirty', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_dirty_Next()
    begin
        Shown.Cell('2', 'dirty', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirty_PartFirst()
    begin
        Shown.Cell('2', 'dirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_H2_dirty_None()
    begin
        Shown.Cell('2', 'dirty', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H1_dirtyBefore_Close()
    begin
        Shown.Cell('1', 'dirtyBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H1_dirtyBefore_OK()
    begin
        Shown.Cell('1', 'dirtyBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H2_dirtyBefore_Close()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyBefore_OK()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyBefore_First()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_dirtyBefore_Next()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyBefore_PartFirst()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_H2_dirtyBefore_None()
    begin
        Shown.Cell('2', 'dirtyBefore', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H1_dirtyDetailCode_Close()
    begin
        Shown.Cell('1', 'dirtyDetailCode', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H1_dirtyDetailCode_OK()
    begin
        Shown.Cell('1', 'dirtyDetailCode', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_Close()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_OK()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_First()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_Next()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'Next', 'a=Y p=DETAIL-B,7,SIB h=2,DETAIL-B, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_PartFirst()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure C_H2_dirtyDetailCode_None()
    begin
        Shown.Cell('2', 'dirtyDetailCode', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H1_filter_Close()
    begin
        Shown.Cell('1', 'filter', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H1_filter_OK()
    begin
        Shown.Cell('1', 'filter', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H2_filter_Close()
    begin
        Shown.Cell('2', 'filter', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filter_OK()
    begin
        Shown.Cell('2', 'filter', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filter_First()
    begin
        Shown.Cell('2', 'filter', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_filter_Next()
    begin
        Shown.Cell('2', 'filter', '', 'Next', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_filter_PartFirst()
    begin
        Shown.Cell('2', 'filter', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filter_None()
    begin
        Shown.Cell('2', 'filter', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H1_filterBefore_Close()
    begin
        Shown.Cell('1', 'filterBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l= c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H1_filterBefore_OK()
    begin
        Shown.Cell('1', 'filterBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l= c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_Close()
    begin
        Shown.Cell('2', 'filterBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_OK()
    begin
        Shown.Cell('2', 'filterBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_First()
    begin
        Shown.Cell('2', 'filterBefore', '', 'First', 'a=Y p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_Next()
    begin
        Shown.Cell('2', 'filterBefore', '', 'Next', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_PartFirst()
    begin
        Shown.Cell('2', 'filterBefore', '', 'PartFirst', 'a=Y p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBefore_None()
    begin
        Shown.Cell('2', 'filterBefore', '', 'None', 'a=- p=,, h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H1_filterDirty_Close()
    begin
        Shown.Cell('1', 'filterDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H1_filterDirty_OK()
    begin
        Shown.Cell('1', 'filterDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H2_filterDirty_Close()
    begin
        Shown.Cell('2', 'filterDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterDirty_OK()
    begin
        Shown.Cell('2', 'filterDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterDirty_First()
    begin
        Shown.Cell('2', 'filterDirty', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_filterDirty_Next()
    begin
        Shown.Cell('2', 'filterDirty', '', 'Next', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H2_filterDirty_PartFirst()
    begin
        Shown.Cell('2', 'filterDirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_H2_filterDirty_None()
    begin
        Shown.Cell('2', 'filterDirty', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_H1_filterBeforeDirty_Close()
    begin
        Shown.Cell('1', 'filterBeforeDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H1_filterBeforeDirty_OK()
    begin
        Shown.Cell('1', 'filterBeforeDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=Mh(1/DETAIL-A/x) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x) l=');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_Close()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_OK()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_First()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'First', 'a=Y p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_Next()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'Next', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_PartFirst()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_H2_filterBeforeDirty_None()
    begin
        Shown.Cell('2', 'filterBeforeDirty', '', 'None', 'a=- p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_HE_dirty_Close()
    begin
        Shown.Cell('E', 'dirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirty_OK()
    begin
        Shown.Cell('E', 'dirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirty_First()
    begin
        Shown.Cell('E', 'dirty', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_dirty_PartFirst()
    begin
        Shown.Cell('E', 'dirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_HE_dirty_None()
    begin
        Shown.Cell('E', 'dirty', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_dirtyBefore_Close()
    begin
        Shown.Cell('E', 'dirtyBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirtyBefore_OK()
    begin
        Shown.Cell('E', 'dirtyBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirtyBefore_First()
    begin
        Shown.Cell('E', 'dirtyBefore', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_dirtyBefore_PartFirst()
    begin
        Shown.Cell('E', 'dirtyBefore', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_HE_dirtyBefore_None()
    begin
        Shown.Cell('E', 'dirtyBefore', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_dirtyDetailCode_Close()
    begin
        Shown.Cell('E', 'dirtyDetailCode', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirtyDetailCode_OK()
    begin
        Shown.Cell('E', 'dirtyDetailCode', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirtyDetailCode_First()
    begin
        Shown.Cell('E', 'dirtyDetailCode', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_dirtyDetailCode_PartFirst()
    begin
        Shown.Cell('E', 'dirtyDetailCode', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_dirtyDetailCode_None()
    begin
        Shown.Cell('E', 'dirtyDetailCode', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filter_Close()
    begin
        Shown.Cell('E', 'filter', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filter_OK()
    begin
        Shown.Cell('E', 'filter', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filter_First()
    begin
        Shown.Cell('E', 'filter', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filter_PartFirst()
    begin
        Shown.Cell('E', 'filter', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filter_None()
    begin
        Shown.Cell('E', 'filter', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterBefore_Close()
    begin
        Shown.Cell('E', 'filterBefore', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterBefore_OK()
    begin
        Shown.Cell('E', 'filterBefore', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterBefore_First()
    begin
        Shown.Cell('E', 'filterBefore', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterBefore_PartFirst()
    begin
        Shown.Cell('E', 'filterBefore', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterBefore_None()
    begin
        Shown.Cell('E', 'filterBefore', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterDirty_Close()
    begin
        Shown.Cell('E', 'filterDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterDirty_OK()
    begin
        Shown.Cell('E', 'filterDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterDirty_First()
    begin
        Shown.Cell('E', 'filterDirty', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterDirty_PartFirst()
    begin
        Shown.Cell('E', 'filterDirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_HE_filterDirty_None()
    begin
        Shown.Cell('E', 'filterDirty', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterBeforeDirty_Close()
    begin
        Shown.Cell('E', 'filterBeforeDirty', '', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterBeforeDirty_OK()
    begin
        Shown.Cell('E', 'filterBeforeDirty', '', 'OK', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure C_HE_filterBeforeDirty_First()
    begin
        Shown.Cell('E', 'filterBeforeDirty', '', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure C_HE_filterBeforeDirty_PartFirst()
    begin
        Shown.Cell('E', 'filterBeforeDirty', '', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)');
    end;

    [Test]
    procedure C_HE_filterBeforeDirty_None()
    begin
        Shown.Cell('E', 'filterBeforeDirty', '', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A,x s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/x)(2/DETAIL-B/) l=Mh(1/DETAIL-A/x)Md(DETAIL-A/LOCAL/1)');
    end;

}

codeunit 59076 "PAG Assist Shown Removal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Codeunit "PAG Assist Shown Cells";

    [Test]
    procedure D_H2_aDeleteAllDetailRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1//)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailRows_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailRows_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'Close', 'a=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'Close', 'a=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailRows_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1//)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailRows_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllDetailNone_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllDetailNone_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'PartFirst', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'PartFirst', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'PartNext', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'PartNext', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'First', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'First', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'Close', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderRows_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderRows_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllHeaderNone_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllHeaderNone_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherRows_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherRows_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_First()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_First()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_Close()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_Close()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aDeleteAllOtherNone_None()
    begin
        Shown.Cell('2', '', 'a:DeleteAll:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aDeleteAllOtherNone_None()
    begin
        Shown.Cell('E', '', 'a:DeleteAll:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1//)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'Close', 'a=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'Close', 'a=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailRows_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1//)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateDetailRows_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s= t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[The PAG ON Assist Detail Row does not exist. Identification fields and values: Code=''DETAIL-A''] s= t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'Close', 'a=[Sorry, we just updated this page. Reopen it, and try again.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'Close', 'a=[Sorry, we just updated this page. Reopen it, and try again.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateDetailNone_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateDetailNone_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'PartFirst', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'PartFirst', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'PartNext', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'PartNext', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'First', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'First', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'Close', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderRows_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderRows_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'First', 'a=Y p=,, h=1,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'Close', 'a=[Sorry, we just updated this page. Reopen it, and try again.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateHeaderNone_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateHeaderNone_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherRows_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherRows_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_PartFirst()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_PartFirst()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_PartLast()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_PartLast()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_PartNext()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_PartNext()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_First()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_First()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_Close()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_Close()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_aTruncateOtherNone_None()
    begin
        Shown.Cell('2', '', 'a:Truncate:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_aTruncateOtherNone_None()
    begin
        Shown.Cell('E', '', 'a:Truncate:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailRows_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailRows_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllDetailNone_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllDetailNone_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'PartFirst', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'PartFirst', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'PartLast', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'PartLast', 'a=N p=,, h=,, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'PartNext', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'PartNext', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'First', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'First', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'Close', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderRows_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderRows_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllHeaderNone_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllHeaderNone_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherRows_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherRows_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_First()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_First()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_Close()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_Close()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bDeleteAllOtherNone_None()
    begin
        Shown.Cell('2', '', 'b:DeleteAll:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bDeleteAllOtherNone_None()
    begin
        Shown.Cell('E', '', 'b:DeleteAll:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailRows_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailRows_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateDetailNone_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateDetailNone_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:DetailNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'PartFirst', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'PartFirst', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'PartLast', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'PartLast', 'a=N p=,, h=,, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'PartNext', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'PartNext', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'First', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)Mh(1/DETAIL-A/) c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'First', 'a=N p=,, h=,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'Close', 'a=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] p=X h=X s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/) c=[The TestPage is not open.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderRows_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=[Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.] s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderRows_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t= l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t= l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'PartLast', 'a=N p=DETAIL-A,1,DETAIL-A h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'PartNext', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'First', 'a=Y p=,, h=1,, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'Close', 'a=[Sorry, we just updated this page. Reopen it, and try again.] p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateHeaderNone_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=[Sorry, we just updated this page. Reopen it, and try again.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateHeaderNone_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:HeaderNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherRows_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherRows_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherRows', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_PartFirst()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_PartFirst()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'PartFirst', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_PartLast()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_PartLast()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'PartLast', 'a=N p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_PartNext()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_PartNext()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'PartNext', 'a=N p=,, h=1,DETAIL-A, s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_First()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/) c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_First()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'First', 'a=Y p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_Close()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_Close()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'Close', 'a=- p=X h=X s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1) c=[The TestPage is not open.] s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=');
    end;

    [Test]
    procedure D_H2_bTruncateOtherNone_None()
    begin
        Shown.Cell('2', '', 'b:Truncate:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1//)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Mh(1/DETAIL-A/)Md(DETAIL-A/LOCAL/1)');
    end;

    [Test]
    procedure D_HE_bTruncateOtherNone_None()
    begin
        Shown.Cell('E', '', 'b:Truncate:OtherNone', 'None', 'a=- p=DETAIL-A,1,LOCAL h=1,DETAIL-A, s=(DETAIL-A/DETAIL-A/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l= c=ok s=(DETAIL-A/LOCAL/1)(DETAIL-B/SIB/7) t=(1/DETAIL-A/)(2/DETAIL-B/) l=Md(DETAIL-A/LOCAL/1)');
    end;

}

codeunit 59074 "PAG Assist Shown Cells"
{
    procedure Cell(Layout: Text; Preparation: Text; Removal: Text; Step: Text; Expected: Text)
    var
        Host: TestPage "PAG ON Assist Document";
        WriteLog: Codeunit "PAG ON Assist Write Log";
        Result: Text;
        Actual: Text;
    begin
        BuildState(Host, Layout, Preparation, Removal);
        if Preparation <> 'nolog' then
            BindSubscription(WriteLog);
        ClearLastError();
        if TryStep(Host, Step, Result) then
            Actual := 'a=' + Result
        else
            Actual := 'a=[' + GetLastErrorText() + ']';
        Actual += ' p=' + ShownPart(Host) + ' h=' + ShownHeader(Host) + ' s=' + StoredDetail() + ' t=' + StoredHeader() + ' l=' + WriteLog.Take();
        ClearLastError();
        if TryClose(Host) then
            Actual += ' c=ok'
        else
            Actual += ' c=[' + GetLastErrorText() + ']';
        Actual += ' s=' + StoredDetail() + ' t=' + StoredHeader() + ' l=' + WriteLog.Take();
        if Actual <> Expected then
            Error('Observed <%1>', Actual);
    end;

    local procedure BuildState(var Host: TestPage "PAG ON Assist Document"; Layout: Text; Preparation: Text; Removal: Text)
    var
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
        Other: Record "PAG ON Assist Other";
    begin
        Other.DeleteAll();
        Detail.DeleteAll();
        Header.DeleteAll();

        Other.Id := 1;
        Other.Insert();
        case Layout of
            '2', 'E':
                InsertHeader(2, 'DETAIL-B');
            '0':
                InsertHeader(0, 'DETAIL-B');
        end;
        Detail.Code := 'DETAIL-B';
        Detail."Before Assist" := 'SIB';
        Detail.Marker := 7;
        Detail.Insert();

        if Layout = 'E' then begin
            InsertHeader(1, 'DETAIL-A');
            Detail.Code := 'DETAIL-A';
            Detail."Before Assist" := 'DETAIL-A';
            Detail.Marker := 1;
            Detail.Insert();
            Host.OpenEdit();
            Host.GoToKey(1);
        end else begin
            Host.OpenNew();
            Host.Id.SetValue(1);
            Host."Detail Code".SetValue('DETAIL-A');
            Host.Detail.Code.AssistEdit();
        end;
        if not Host.Detail.First() then
            Error('First did not find the linked detail.');
        Detail.Get('DETAIL-A');
        Detail.Delete();

        if Preparation = 'dirtyBefore' then
            Host.Note.SetValue('x');
        if (Preparation = 'filterBefore') or (Preparation = 'filterBeforeDirty') then
            Host.Filter.SetFilter(Id, '1');
        if Removal.StartsWith('b:') then
            Remove(Removal);

        Host.Detail.Code.AssistEdit();

        if (Preparation = 'filter') or (Preparation = 'filterDirty') then
            Host.Filter.SetFilter(Id, '1');
        if Preparation in ['dirty', 'filterDirty', 'filterBeforeDirty'] then
            Host.Note.SetValue('x');
        if Preparation = 'dirtyDetailCode' then
            Host."Detail Code".SetValue('DETAIL-A');
        if Removal.StartsWith('a:') then
            Remove(Removal);
    end;

    local procedure InsertHeader(Id: Integer; DetailCode: Code[20])
    var
        Header: Record "PAG ON Assist Header";
    begin
        Header.Id := Id;
        Header."Detail Code" := DetailCode;
        Header.Insert();
    end;

    local procedure Remove(Removal: Text)
    var
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
        Other: Record "PAG ON Assist Other";
        UseTruncate: Boolean;
    begin
        UseTruncate := Removal.Contains(':Truncate:');
        case Removal.Substring(Removal.LastIndexOf(':') + 1) of
            'DetailRows':
                if UseTruncate then
                    Detail.Truncate()
                else
                    Detail.DeleteAll();
            'DetailNone':
                begin
                    Detail.SetRange(Code, 'ZZZ');
                    if UseTruncate then
                        Detail.Truncate()
                    else
                        Detail.DeleteAll();
                end;
            'HeaderRows':
                if UseTruncate then
                    Header.Truncate()
                else
                    Header.DeleteAll();
            'HeaderNone':
                begin
                    Header.SetRange(Id, 999);
                    if UseTruncate then
                        Header.Truncate()
                    else
                        Header.DeleteAll();
                end;
            'OtherRows':
                if UseTruncate then
                    Other.Truncate()
                else
                    Other.DeleteAll();
            'OtherNone':
                begin
                    Other.SetRange(Id, 999);
                    if UseTruncate then
                        Other.Truncate()
                    else
                        Other.DeleteAll();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "PAG ON Assist Document"; Step: Text; var Result: Text)
    var
        Header: Record "PAG ON Assist Header";
        Detail: Record "PAG ON Assist Detail Row";
    begin
        Result := '-';
        case Step of
            'None':
                ;
            'Close':
                Host.Close();
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'Caption':
                Result := Host.Caption();
            'Editable':
                Result := Format(Host.Editable(), 0, 9);
            'ValidationErrorCount':
                Result := Format(Host.ValidationErrorCount());
            'GetValidationError':
                Result := Host.GetValidationError(1);
            'FieldRead':
                Result := Host.Id.Value();
            'SetNote':
                Host.Note.SetValue('x');
            'SetSameDetailCode':
                Host."Detail Code".SetValue('DETAIL-A');
            'SetOtherDetailCode':
                Host."Detail Code".SetValue('DETAIL-B');
            'First':
                Result := YesNo(Host.First());
            'Last':
                Result := YesNo(Host.Last());
            'Next':
                Result := YesNo(Host.Next());
            'Previous':
                Result := YesNo(Host.Previous());
            'New':
                Host.New();
            'GoToKeyOwn':
                Result := YesNo(Host.GoToKey(1));
            'GoToKeyOther':
                Result := YesNo(Host.GoToKey(2));
            'GoToKeyMissing':
                Result := YesNo(Host.GoToKey(9));
            'GoToRecordOwn':
                begin
                    Header.Get(1);
                    Result := YesNo(Host.GoToRecord(Header));
                end;
            'GoToRecordOther':
                begin
                    Header.Get(2);
                    Result := YesNo(Host.GoToRecord(Header));
                end;
            'FilterOwn':
                Host.Filter.SetFilter(Id, '1');
            'FilterAll':
                Host.Filter.SetFilter(Id, '>=0');
            'FilterGet':
                Result := Host.Filter.GetFilter(Id);
            'ExpandTrue':
                Host.Expand(true);
            'ExpandFalse':
                Host.Expand(false);
            'IsExpanded':
                Result := YesNo(Host.IsExpanded());
            'FindFirstField':
                Result := YesNo(Host.FindFirstField(Host.Id, 1));
            'ViewAction':
                Host.View().Invoke();
            'EditAction':
                Host.Edit().Invoke();
            'HostAction':
                Host.HostNothing.Invoke();
            'PartCaption':
                Result := Host.Detail.Caption();
            'PartEditable':
                Result := YesNo(Host.Detail.Editable());
            'PartEnabled':
                Result := YesNo(Host.Detail.Enabled());
            'PartVisible':
                Result := YesNo(Host.Detail.Visible());
            'PartValidationErrorCount':
                Result := Format(Host.Detail.ValidationErrorCount());
            'PartGetValidationError':
                Result := Host.Detail.GetValidationError(1);
            'PartFieldRead':
                Result := Host.Detail.Marker.Value();
            'PartSetInput':
                Host.Detail.AssistInput.SetValue('NEW');
            'PartSetSameInput':
                Host.Detail.AssistInput.SetValue('LOCAL');
            'PartSetMarker':
                Host.Detail.Marker.SetValue(5);
            'PartSetSameMarker':
                Host.Detail.Marker.SetValue(1);
            'PartFirst':
                Result := YesNo(Host.Detail.First());
            'PartLast':
                Result := YesNo(Host.Detail.Last());
            'PartNext':
                Result := YesNo(Host.Detail.Next());
            'PartPrevious':
                Result := YesNo(Host.Detail.Previous());
            'PartNew':
                Host.Detail.New();
            'PartGoToKey':
                Result := YesNo(Host.Detail.GoToKey('DETAIL-A'));
            'PartGoToKeyLower':
                Result := YesNo(Host.Detail.GoToKey('detail-a'));
            'PartGoToKeyBlanks':
                Result := YesNo(Host.Detail.GoToKey(' DETAIL-A '));
            'PartGoToKeyOther':
                Result := YesNo(Host.Detail.GoToKey('DETAIL-B'));
            'PartGoToRecord':
                begin
                    Detail.Get('DETAIL-A');
                    Result := YesNo(Host.Detail.GoToRecord(Detail));
                end;
            'PartGoToRecordOther':
                begin
                    Detail.Get('DETAIL-B');
                    Result := YesNo(Host.Detail.GoToRecord(Detail));
                end;
            'PartFilterSame':
                Host.Detail.Filter.SetFilter(Code, 'DETAIL-A');
            'PartFilterLower':
                Host.Detail.Filter.SetFilter(Code, 'detail-a');
            'PartFilterNotZ':
                Host.Detail.Filter.SetFilter(Code, '<>ZZZ');
            'PartFilterOther':
                Host.Detail.Filter.SetFilter(Code, 'DETAIL-B');
            'PartFilterBlank':
                Host.Detail.Filter.SetFilter(Code, '');
            'PartFilterOtherField':
                Host.Detail.Filter.SetFilter(Marker, '1');
            'PartFilterGet':
                Result := Host.Detail.Filter.GetFilter(Code);
            'PartExpandTrue':
                Host.Detail.Expand(true);
            'PartIsExpanded':
                Result := YesNo(Host.Detail.IsExpanded());
            'PartFindFirstField':
                Result := YesNo(Host.Detail.FindFirstField(Host.Detail.Marker, 1));
            'PartAction':
                Host.Detail.PartNothing.Invoke();
            'AssistCode':
                Host.Detail.Code.AssistEdit();
            'AssistMarker':
                Host.Detail.Marker.AssistEdit();
            else
                Error('Unknown step %1.', Step);
        end;
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "PAG ON Assist Document")
    begin
        Host.Close();
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure ShownPart(var Host: TestPage "PAG ON Assist Document"): Text
    var
        Value: Text;
    begin
        if TryReadPart(Host, Value) then
            exit(Value);
        exit('X');
    end;

    local procedure ShownHeader(var Host: TestPage "PAG ON Assist Document"): Text
    var
        Value: Text;
    begin
        if TryReadHeader(Host, Value) then
            exit(Value);
        exit('X');
    end;

    [TryFunction]
    local procedure TryReadPart(var Host: TestPage "PAG ON Assist Document"; var Value: Text)
    begin
        Value := Host.Detail.Code.Value() + ',' + Host.Detail.Marker.Value() + ',' + Host.Detail.AssistInput.Value();
    end;

    [TryFunction]
    local procedure TryReadHeader(var Host: TestPage "PAG ON Assist Document"; var Value: Text)
    begin
        Value := Host.Id.Value() + ',' + Host."Detail Code".Value() + ',' + Host.Note.Value();
    end;

    local procedure StoredDetail() Result: Text
    var
        Detail: Record "PAG ON Assist Detail Row";
    begin
        if Detail.FindSet() then
            repeat
                Result += '(' + Detail.Code + '/' + Detail."Before Assist" + '/' + Format(Detail.Marker) + ')';
            until Detail.Next() = 0;
    end;

    local procedure StoredHeader() Result: Text
    var
        Header: Record "PAG ON Assist Header";
    begin
        if Header.FindSet() then
            repeat
                Result += '(' + Format(Header.Id) + '/' + Header."Detail Code" + '/' + Header.Note + ')';
            until Header.Next() = 0;
    end;
}
