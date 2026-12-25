// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), PnrNoRowBase.al, ProviderNoRowPartObjects.al
// Probe: from al-runner issue 7392 (a Card whose Provider part shows no row, linked part added by a page extension). Every literal is
//   what the BC service tier produced. The link has two fields of the Lines row, "Head No." (the card has it) and "Task No.".
// Facts (BC 28.5), header without a line:
//   view mode (OpenView with GoToRecord or GoToKey, or opened on that row): the linked part runs no find, only OnNewRecord and
//   OnAfterGetCurrRecord without filters; First is false and every value is blank, also with rows stored under blank link values.
//   edit mode (OpenEdit, Page.Run): the linked part finds with both link fields filtered to blank and shows a stored row whose two
//   fields are blank; a row with only "Task No." blank is not shown. New on it stores a row with blank link values.
//   New on the linked part copies the link values into the new row when both link fields are in the primary key; when
//   neither is, no value is copied.
//   Declared in the card, extension in Content and extension in FactBoxes read alike, except that a FactBox part is not
//   editable and New on it stores no row.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 70027 "PNR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Ext_View_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_View_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_View_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_View_ThreeRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('D');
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
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('host', 'D');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', 'DT1|D|T1');
        Observer.Expect('l', 'T1|DT1');
        Observer.Expect('d-first', 'Yes');
        Observer.Expect('d1', 'DT1|D|T1');
        Observer.Expect('l-first', 'Yes');
        Observer.Expect('l1', 'T1|DT1');
        Observer.Expect('d-first2', 'Yes');
        Observer.Expect('d2', 'DT1|D|T1');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Edit_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_Edit_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('C');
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
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('host', 'C');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'Yes');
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
    procedure Ext_ViewKey_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('B');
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
    procedure Ext_ViewKey_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('C');
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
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
    procedure Ext_Run_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card Ext", Head);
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
    procedure Ext_Run_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('C');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card Ext", Head);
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
        Observer.Expect('open', 'h-open l-open d-open h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('host', 'C');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'Yes');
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
    procedure Ext_FirstView_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_FirstView_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(false, true);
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
    procedure Ext_FirstEdit_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(false, false);
        Head.Get('B');
        Log.Take();
        Card.OpenEdit();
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
    procedure Ext_View_NoneRow_Only()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(false, false);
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
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('goto', 'h-get(B) h-curr(B) ');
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
    procedure Ext_Edit_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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
    procedure Ext_Run_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, true);
        Head.Get('B');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card Ext", Head);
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
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-find(=;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-curr(blank-both) ');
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
    procedure Ext_FirstEdit_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(false, true);
        Head.Get('B');
        Log.Take();
        Card.OpenEdit();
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
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-find(=;|Head No.: '''', Task No.: '''') d-get(blank-both;|Head No.: '''', Task No.: '''') d-curr(blank-both) ');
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
    procedure Decl_View_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure Decl_View_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure Decl_View_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure Decl_View_ThreeRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
    begin
        Seed(true, false);
        Head.Get('D');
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
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('host', 'D');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', 'DT1|D|T1');
        Observer.Expect('l', 'T1|DT1');
        Observer.Expect('d-first', 'Yes');
        Observer.Expect('d1', 'DT1|D|T1');
        Observer.Expect('l-first', 'Yes');
        Observer.Expect('l1', 'T1|DT1');
        Observer.Expect('d-first2', 'Yes');
        Observer.Expect('d2', 'DT1|D|T1');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure Decl_Edit_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure Decl_Run_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card Decl", Head);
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
    procedure Decl_FirstView_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure Decl_Edit_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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
    procedure FB_View_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
    procedure FB_View_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
    procedure FB_View_OneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
    procedure FB_View_ThreeRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
    begin
        Seed(true, false);
        Head.Get('D');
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
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('host', 'D');
        Observer.Expect('d-vis', 'Yes');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('d', 'DT1|D|T1');
        Observer.Expect('l', 'T1|DT1');
        Observer.Expect('d-first', 'Yes');
        Observer.Expect('d1', 'DT1|D|T1');
        Observer.Expect('l-first', 'Yes');
        Observer.Expect('l1', 'T1|DT1');
        Observer.Expect('d-first2', 'Yes');
        Observer.Expect('d2', 'DT1|D|T1');
        Observer.Expect('reads', '');
        Observer.Verify();
    end;

    [Test]
    procedure FB_Edit_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
        Observer.Expect('goto', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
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
    procedure FB_Run_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
    begin
        Seed(true, false);
        Head.Get('B');
        Log.Take();
        Card.Trap();
        Page.Run(Page::"PNR Card FB", Head);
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
        Observer.Expect('open', 'h-open l-open d-open h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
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
    procedure FB_FirstView_NoneRow()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
    procedure FB_Edit_NoneRow_Blank()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
        Observer.Expect('d-ed', 'No');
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
    procedure Ext_View_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure Ext_Edit_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure Decl_View_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure Decl_Edit_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure FB_View_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() d-new(,;|) d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure FB_Edit_HostMoves()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
    begin
        Seed(true, false);
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Card.GoToKey('C');
        Observer.Observe('m0-C', Log.Take());
        Observer.Observe('m0-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m1-B', Log.Take());
        Observer.Observe('m1-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('D');
        Observer.Observe('m2-D', Log.Take());
        Observer.Observe('m2-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('B');
        Observer.Observe('m3-B', Log.Take());
        Observer.Observe('m3-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.GoToKey('C');
        Observer.Observe('m4-C', Log.Take());
        Observer.Observe('m4-d', Card.Details.Note.Value() + '|' + Card.Details."Task No.".Value());
        Card.Close();
        Observer.Expect('open', 'h-open l-open d-open h-get(A) h-curr(A) l-find(=><;) l-get(T1) l-get(T2) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-find(=;|Head No.: A, Task No.: T1) d-get(AT1;|Head No.: A, Task No.: T1) d-curr(AT1) ');
        Observer.Expect('m0-C', 'h-get(A) h-curr(A) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m0-d', 'CT1|T1');
        Observer.Expect('m1-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m1-d', '|');
        Observer.Expect('m2-D', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) h-get(D) h-curr(D) l-find(=><;) l-get(T1) l-get(T2) l-get(T3) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-find(=;|Head No.: D, Task No.: T1) d-get(DT1;|Head No.: D, Task No.: T1) d-curr(DT1) ');
        Observer.Expect('m2-d', 'DT1|T1');
        Observer.Expect('m3-B', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('m3-d', '|');
        Observer.Expect('m4-C', 'h-get(A) h-curr(A) l-find(=><;) l-get(T2) l-get(T1) l-get(T2) l-find(=;) l-get(T2) l-curr(T2) d-find(=><;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-find(=;|Head No.: A, Task No.: T2) d-get(AT2;|Head No.: A, Task No.: T2) d-curr(AT2) h-get(B) h-curr(B) l-find(=><;) l-new() l-curr() l-new() l-curr() l-new() l-curr() d-find(=><;|Head No.: '''', Task No.: '''') d-new(,;|Head No.: '''', Task No.: '''') d-curr() h-get(C) h-curr(C) l-find(=><;) l-get(T1) l-find(=;) l-get(T1) l-curr(T1) d-find(=><;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-find(=;|Head No.: C, Task No.: T1) d-get(CT1;|Head No.: C, Task No.: T1) d-curr(CT1) ');
        Observer.Expect('m4-d', 'CT1|T1');
        Observer.Verify();
    end;




    [Test]
    procedure Ext_Edit_NoneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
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

    [Test]
    procedure Ext_Edit_OneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('C');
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
        Observer.Expect('new', 'd-new(C,T1;|Head No.: C, Task No.: T1) d-curr() ');
        Observer.Expect('d', '|C|T1');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Expect('row', 'C|T1');
        Observer.Verify();
    end;

    [Test]
    procedure Decl_Edit_NoneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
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

    [Test]
    procedure Decl_Edit_OneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Decl";
    begin
        Seed(true, false);
        Head.Get('C');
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
        Observer.Expect('new', 'd-new(C,T1;|Head No.: C, Task No.: T1) d-curr() ');
        Observer.Expect('d', '|C|T1');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Expect('row', 'C|T1');
        Observer.Verify();
    end;

    [Test]
    procedure FB_Edit_NoneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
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
        Observer.Expect('d-ed', 'No');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure FB_Edit_OneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card FB";
    begin
        Seed(true, false);
        Head.Get('C');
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
        Observer.Expect('new', 'd-new(C,T1;|Head No.: C, Task No.: T1) d-curr() ');
        Observer.Expect('d', '|C|T1');
        Observer.Expect('d-ed', 'No');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure NK_Edit_NoneRow_New()
    var
        Head: Record "PNR Head";
        DetailNK: Record "PNR Detail NK";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card NK";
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
        DetailNK.SetRange(Note, 'typed');
        Observer.Observe('rows', Format(DetailNK.Count()));
        if DetailNK.FindFirst() then
            Observer.Observe('row', DetailNK."Head No." + '|' + DetailNK."Task No.");
        Observer.Expect('new', 'd-new(,;|Head No.: '''', Task No.: '''') d-curr() ');
        Observer.Expect('d', '||');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Expect('row', '|');
        Observer.Verify();
    end;

    [Test]
    procedure NK_Edit_OneRow_New()
    var
        Head: Record "PNR Head";
        DetailNK: Record "PNR Detail NK";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card NK";
    begin
        Seed(true, false);
        Head.Get('C');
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
        DetailNK.SetRange(Note, 'typed');
        Observer.Observe('rows', Format(DetailNK.Count()));
        if DetailNK.FindFirst() then
            Observer.Observe('row', DetailNK."Head No." + '|' + DetailNK."Task No.");
        Observer.Expect('new', 'd-new(,;|Head No.: C, Task No.: T1) d-curr() ');
        Observer.Expect('d', '||');
        Observer.Expect('d-ed', 'Yes');
        Observer.Expect('set', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Expect('row', '|');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_View_NoneRow_New()
    var
        Head: Record "PNR Head";
        Detail: Record "PNR Detail";
        Log: Codeunit "PNR Log";
        Card: TestPage "PNR Card Ext";
    begin
        Seed(true, false);
        Head.Get('B');
        Card.OpenView();
        Card.GoToRecord(Head);
        Log.Take();
        asserterror Card.Details.New();
        Observer.ObserveError('err');
        Observer.Observe('new', Log.Take());
        Card.Close();
        Observer.Expect('err|text', 'New method failed because Insert is not allowed. Page = PNR Detail Part, Id = 70012.');
        Observer.Expect('err|code', 'DB:ClientInsertDenied');
        Observer.Expect('new', '');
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
