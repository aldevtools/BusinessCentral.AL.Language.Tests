// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), PnrNoRowBase.al, ProviderNoRowPartObjects.al
// Probe: the cells of ProviderNoRowPartTests.Codeunit.al on a card of another app (al-language-support) with the linked part added by
//   a page extension of this app, as in al-runner issue 7392.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 70028 "PNR Cross Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure CrossExt_View_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToRecord(Head);
        Observer.Observe('goto', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', '||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'No');
        Observer.Expect('d1', '||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'No');
        Observer.Expect('d2', '||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_View_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, true);
        Head.Get('B');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToRecord(Head);
        Observer.Observe('goto', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', '||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'No');
        Observer.Expect('d1', '||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'No');
        Observer.Expect('d2', '||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_View_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, false);
        Head.Get('C');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToRecord(Head);
        Observer.Observe('goto', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('host', 'C');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', 'CT1|C|T1');
        Observer.Expect('l', 'T1|CT1');
        Observer.Expect('d-first', 'Yes');
        Observer.Expect('d1', 'CT1|C|T1');
        Observer.Expect('l-first', 'Yes');
        Observer.Expect('l1', 'T1|CT1');
        Observer.Expect('d-first2', 'Yes');
        Observer.Expect('d2', 'CT1|C|T1');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_Edit_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Card.GoToRecord(Head);
        Observer.Observe('goto', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('d', '||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'No');
        Observer.Expect('d1', '||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'No');
        Observer.Expect('d2', '||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_Run_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card Base", Head);
        Observer.Observe('open', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('d', '||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'No');
        Observer.Expect('d1', '||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'No');
        Observer.Expect('d2', '||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_FirstView_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(false, false);
        Head.Get('B');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', '||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'No');
        Observer.Expect('d1', '||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'No');
        Observer.Expect('d2', '||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_Edit_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, true);
        Head.Get('B');
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Card.GoToRecord(Head);
        Observer.Observe('goto', Log.Take());
        Observer.Observe('host', Card."No.".Value());
        Observer.Observe('d-vis', Format(Card.Details.Note.Visible()));
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first', Format(Card.Details.First()));
        Observer.Observe('d1', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('l-first', Format(Card.Lines.First()));
        Observer.Observe('l1', Card.Lines."Task No.".Value() + '|' + Card.Lines.Info.Value());
        Observer.Observe('d-first2', Format(Card.Details.First()));
        Observer.Observe('d2', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('reads', Log.Take());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-find(=;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-curr(blank-both) ');
        Observer.Expect('host', 'B');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('d', 'blank-both||');
        Observer.Expect('l', '|');
        Observer.Expect('d-first', 'Yes');
        Observer.Expect('d1', 'blank-both||');
        Observer.Expect('l-first', 'No');
        Observer.Expect('l1', '|');
        Observer.Expect('d-first2', 'Yes');
        Observer.Expect('d2', 'blank-both||');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure CrossExt_Edit_NoneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Base";
    begin
        Seed(true, false);
        Head.Get('B');
        Card.OpenEdit();
        Card.GoToRecord(Head);
        Log.Take();
        Card.Details.New();
        Observer.Observe('new', Log.Take());
        Observer.Observe('d', Card.Details.Note.Value() + '|' + Card.Details."Head No.".Value() + '|' + Card.Details."Task No.".Value());
        Observer.Observe('d-ed', Format(Card.Details.Note.Editable()));
        Card.Details.Note.SetValue('typed');
        Observer.Observe('set', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Detail.SetRange(Note, 'typed');
        Observer.Observe('rows', Format(Detail.Count()));
        if Detail.FindFirst() then
            Observer.Observe('row', Detail."Head No." + '|' + Detail."Task No.");
        Observer.Expect('new', 'd-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('d', '||');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Expect('row', '|');
        Observer.Verify();
    end;

    local procedure Seed(WithFirst: Boolean; BlankRows: Boolean)
    var
        Head: Record "PNR Head";
        Task: Record "PNR Task";
        Detail: Record "PNR Detail";
        DetailNK: Record "PNR Detail NK";
    begin
        Head.DeleteAll();
        Task.DeleteAll();
        Detail.DeleteAll();
        DetailNK.DeleteAll();
        if WithFirst then begin
            AddHead('A');
            AddTask('A', 'T1');
            AddTask('A', 'T2');
        end;
        AddHead('B');
        AddDetail('B', 'T9', 'orphan');
        AddHead('C');
        AddTask('C', 'T1');
        AddHead('D');
        AddTask('D', 'T1');
        AddTask('D', 'T2');
        AddTask('D', 'T3');
        if BlankRows then begin
            AddDetail('B', '', 'blank-task');
            AddDetail('', '', 'blank-both');
        end;
    end;

    local procedure AddHead(No: Code[10])
    var
        Head: Record "PNR Head";
    begin
        Head."No." := No;
        Head.Insert();
    end;

    local procedure AddTask(HeadNo: Code[10]; TaskNo: Code[10])
    var
        Task: Record "PNR Task";
    begin
        Task."Head No." := HeadNo;
        Task."Task No." := TaskNo;
        Task.Info := HeadNo + TaskNo;
        Task.Insert();
        AddDetail(HeadNo, TaskNo, HeadNo + TaskNo);
    end;

    local procedure AddDetail(HeadNo: Code[10]; TaskNo: Code[10]; Note: Text[20])
    var
        Detail: Record "PNR Detail";
    begin
        Detail."Head No." := HeadNo;
        Detail."Task No." := TaskNo;
        Detail.Note := Note;
        Detail.Insert();
    end;
}
